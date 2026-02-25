from __future__ import annotations

import datetime
import logging
import random

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth.models import User, UserAuth
from app.auth.schemas import TokenResponse, UpdateProfileRequest, UserProfileResponse
from app.common.error_codes import ErrorCode
from app.common.exceptions import BusinessException
from app.core.redis import get_redis
from app.core.security import (
    add_to_blacklist,
    create_access_token,
    verify_password,
)

logger = logging.getLogger(__name__)

SMS_CODE_PREFIX = "sms:code:"
SMS_CODE_TTL = 300

LOCKOUT_COUNT_PREFIX = "auth:lockout:count:"
LOCKOUT_LOCK_PREFIX = "auth:lockout:locked:"
LOCKOUT_MAX_ATTEMPTS = 5
LOCKOUT_DURATION = 900


def _build_token(user: User) -> str:
    """构建 JWT 令牌。"""
    return create_access_token({
        "sub": str(user.id),
        "role": user.role,
        "username": user.nickname,
    })


def _to_profile(user: User) -> UserProfileResponse:
    """将 User ORM 对象转换为 UserProfileResponse。"""
    return UserProfileResponse(
        id=str(user.id),
        nickname=user.nickname,
        avatar_url=user.avatar_url,
        phone=user.phone,
        email=user.email,
        role=user.role,
        status=user.status,
        last_login_time=user.last_login_time,
        created_at=user.created_at,
    )


async def _verify_sms_code(phone: str, code: str) -> None:
    """校验短信验证码。"""
    # TODO: 正式环境取消下面两行注释，恢复 Redis 校验
    logger.warning("开发模式：跳过短信验证码校验 phone=%s code=%s", phone, code)
    return
    # redis = get_redis()
    # key = f"{SMS_CODE_PREFIX}{phone}"
    # stored = await redis.get(key)
    # if not stored or stored != code:
    #     raise BusinessException(ErrorCode.AUTH_SMS_CODE_INVALID)
    # await redis.delete(key)


async def _check_lockout(email: str) -> None:
    """检查邮箱登录是否已被锁定。"""
    redis = get_redis()
    if await redis.exists(f"{LOCKOUT_LOCK_PREFIX}{email}"):
        raise BusinessException(ErrorCode.AUTH_ACCOUNT_LOCKED)


async def _record_login_failure(email: str) -> None:
    """记录登录失败次数，达到阈值后锁定。"""
    redis = get_redis()
    key = f"{LOCKOUT_COUNT_PREFIX}{email}"
    count = await redis.incr(key)
    await redis.expire(key, LOCKOUT_DURATION)
    if count >= LOCKOUT_MAX_ATTEMPTS:
        await redis.setex(f"{LOCKOUT_LOCK_PREFIX}{email}", LOCKOUT_DURATION, "1")
        await redis.delete(key)


async def _clear_lockout(email: str) -> None:
    """清除登录失败记录。"""
    redis = get_redis()
    await redis.delete(f"{LOCKOUT_COUNT_PREFIX}{email}")
    await redis.delete(f"{LOCKOUT_LOCK_PREFIX}{email}")


async def register_by_phone(
    db: AsyncSession,
    phone: str,
    verify_code: str,
    nickname: str | None = None,
) -> TokenResponse:
    """通过手机号注册新用户。"""
    await _verify_sms_code(phone, verify_code)

    stmt = select(User).where(User.phone == phone, User.deleted == 0)
    result = await db.execute(stmt)
    if result.scalar_one_or_none() is not None:
        raise BusinessException(ErrorCode.AUTH_PHONE_EXISTS)

    user = User(
        phone=phone,
        nickname=nickname or f"用户{phone[-4:]}",
        status=1,
        role=0,
    )
    db.add(user)
    await db.flush()

    auth = UserAuth(user_id=user.id, auth_type="PHONE", auth_id=phone)
    db.add(auth)
    await db.flush()

    return TokenResponse(access_token=_build_token(user))


async def login_by_phone(
    db: AsyncSession,
    phone: str,
    verify_code: str,
) -> TokenResponse:
    """通过手机号验证码登录。"""
    await _verify_sms_code(phone, verify_code)

    stmt = select(User).where(User.phone == phone, User.deleted == 0)
    result = await db.execute(stmt)
    user = result.scalar_one_or_none()
    if user is None:
        raise BusinessException(ErrorCode.AUTH_USER_NOT_FOUND)

    if user.status == 0:
        raise BusinessException(ErrorCode.AUTH_USER_DISABLED)

    user.last_login_time = datetime.datetime.now(datetime.UTC)
    await db.flush()

    return TokenResponse(access_token=_build_token(user))


async def login_by_email(
    db: AsyncSession,
    email: str,
    password: str,
) -> TokenResponse:
    """通过邮箱密码登录。"""
    await _check_lockout(email)

    stmt = select(User).where(User.email == email, User.deleted == 0)
    result = await db.execute(stmt)
    user = result.scalar_one_or_none()

    if user is None or not user.password_hash or not verify_password(password, user.password_hash):
        await _record_login_failure(email)
        raise BusinessException(ErrorCode.AUTH_INVALID_CREDENTIALS)

    if user.status == 0:
        raise BusinessException(ErrorCode.AUTH_USER_DISABLED)

    await _clear_lockout(email)
    user.last_login_time = datetime.datetime.now(datetime.UTC)
    await db.flush()

    return TokenResponse(access_token=_build_token(user))


def get_wechat_oauth_url(state: str = "flyai") -> str:
    """生成微信 OAuth 授权 URL（PC 端扫码登录）。"""
    from urllib.parse import quote
    from app.core.config import settings
    redirect = quote(settings.WECHAT_REDIRECT_URI, safe="")
    return (
        f"https://open.weixin.qq.com/connect/qrconnect"
        f"?appid={settings.WECHAT_APP_ID}"
        f"&redirect_uri={redirect}"
        f"&response_type=code"
        f"&scope=snsapi_login"
        f"&state={state}"
        f"#wechat_redirect"
    )


def get_wechat_mobile_oauth_url(state: str = "flyai") -> str:
    """生成微信 OAuth 授权 URL（移动端网页授权）。"""
    from urllib.parse import quote
    from app.core.config import settings
    redirect = quote(settings.WECHAT_REDIRECT_URI, safe="")
    return (
        f"https://open.weixin.qq.com/connect/oauth2/authorize"
        f"?appid={settings.WECHAT_APP_ID}"
        f"&redirect_uri={redirect}"
        f"&response_type=code"
        f"&scope=snsapi_userinfo"
        f"&state={state}"
        f"#wechat_redirect"
    )


async def _exchange_wechat_code(code: str) -> tuple[str, dict]:
    """用微信授权码换取 access_token 和用户信息。

    Returns:
        (openid, user_info) 元组。
    """
    import httpx
    from app.core.config import settings

    token_url = (
        f"https://api.weixin.qq.com/sns/oauth2/access_token"
        f"?appid={settings.WECHAT_APP_ID}"
        f"&secret={settings.WECHAT_APP_SECRET}"
        f"&code={code}"
        f"&grant_type=authorization_code"
    )
    async with httpx.AsyncClient(timeout=10) as client:
        resp = await client.get(token_url)
        token_data = resp.json()

    if "errcode" in token_data and token_data["errcode"] != 0:
        logger.error("微信授权码换取失败: %s", token_data)
        raise BusinessException(ErrorCode.AUTH_WECHAT_FAILED)

    openid = token_data["openid"]
    access_token = token_data["access_token"]

    info_url = (
        f"https://api.weixin.qq.com/sns/userinfo"
        f"?access_token={access_token}"
        f"&openid={openid}"
        f"&lang=zh_CN"
    )
    async with httpx.AsyncClient(timeout=10) as client:
        resp = await client.get(info_url)
        user_info = resp.json()

    return openid, user_info


async def login_by_wechat(db: AsyncSession, code: str) -> TokenResponse:
    """通过微信授权码登录，自动注册新用户。"""
    openid, user_info = await _exchange_wechat_code(code)

    stmt = (
        select(User)
        .join(UserAuth, UserAuth.user_id == User.id)
        .where(
            UserAuth.auth_type == "WECHAT",
            UserAuth.auth_id == openid,
            User.deleted == 0,
        )
    )
    result = await db.execute(stmt)
    user = result.scalar_one_or_none()

    if user is None:
        nickname = user_info.get("nickname", "微信用户")
        avatar = user_info.get("headimgurl", "")
        user = User(nickname=nickname, avatar_url=avatar, status=1, role=0)
        db.add(user)
        await db.flush()

        auth = UserAuth(user_id=user.id, auth_type="WECHAT", auth_id=openid)
        db.add(auth)
        await db.flush()

    user.last_login_time = datetime.datetime.now(datetime.UTC)
    await db.flush()

    return TokenResponse(access_token=_build_token(user))


async def send_sms_code(phone: str) -> None:
    """生成并存储短信验证码。"""
    code = f"{random.randint(0, 999999):06d}"
    redis = get_redis()
    await redis.setex(f"{SMS_CODE_PREFIX}{phone}", SMS_CODE_TTL, code)
    # TODO: 对接阿里云/腾讯云短信 API 发送验证码
    logger.info("短信验证码已生成: phone=%s, code=%s", phone, code)


async def get_profile(db: AsyncSession, user_id: int) -> UserProfileResponse:
    """获取用户资料。"""
    stmt = select(User).where(User.id == user_id, User.deleted == 0)
    result = await db.execute(stmt)
    user = result.scalar_one_or_none()
    if user is None:
        raise BusinessException(ErrorCode.AUTH_USER_NOT_FOUND)
    return _to_profile(user)


async def update_profile(
    db: AsyncSession,
    user_id: int,
    data: UpdateProfileRequest,
) -> UserProfileResponse:
    """更新用户资料。"""
    stmt = select(User).where(User.id == user_id, User.deleted == 0)
    result = await db.execute(stmt)
    user = result.scalar_one_or_none()
    if user is None:
        raise BusinessException(ErrorCode.AUTH_USER_NOT_FOUND)

    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(user, field, value)
    await db.flush()

    return _to_profile(user)


async def logout(token: str) -> None:
    """退出登录，将令牌加入黑名单。"""
    await add_to_blacklist(token)
