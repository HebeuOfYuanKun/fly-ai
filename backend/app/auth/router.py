from __future__ import annotations

from typing import Any
from urllib.parse import urlencode

from fastapi import APIRouter, Depends, Header, Query
from fastapi.responses import RedirectResponse
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import service as auth_service
from app.auth.schemas import (
    LoginEmailRequest,
    LoginPhoneRequest,
    LoginWechatRequest,
    RegisterPhoneRequest,
    SendSmsRequest,
    UpdateProfileRequest,
)
from app.common.deps import get_current_user, get_db
from app.common.response import Result
from app.core.config import settings
from app.core.rate_limit import check_rate_limit

router = APIRouter()


@router.post("/register/phone")
async def register_phone(
    body: RegisterPhoneRequest,
    db: AsyncSession = Depends(get_db),
) -> Result:
    """手机号注册。"""
    await check_rate_limit(f"register:phone:{body.phone}")
    data = await auth_service.register_by_phone(
        db, body.phone, body.verify_code, body.nickname
    )
    return Result.success(data=data)


@router.post("/login/phone")
async def login_phone(
    body: LoginPhoneRequest,
    db: AsyncSession = Depends(get_db),
) -> Result:
    """手机号验证码登录。"""
    await check_rate_limit(f"login:phone:{body.phone}")
    data = await auth_service.login_by_phone(db, body.phone, body.verify_code)
    return Result.success(data=data)


@router.post("/login/email")
async def login_email(
    body: LoginEmailRequest,
    db: AsyncSession = Depends(get_db),
) -> Result:
    """邮箱密码登录。"""
    await check_rate_limit(f"login:email:{body.email}")
    data = await auth_service.login_by_email(db, body.email, body.password)
    return Result.success(data=data)


@router.get("/wechat/url")
async def get_wechat_url(
    platform: str = Query("pc", description="平台类型: pc 或 mobile"),
) -> Result:
    """获取微信 OAuth 授权跳转地址。"""
    if platform == "mobile":
        url = auth_service.get_wechat_mobile_oauth_url()
    else:
        url = auth_service.get_wechat_oauth_url()
    return Result.success(data={"url": url})


@router.get("/wechat/callback")
async def wechat_callback(
    code: str = Query(..., description="微信授权码"),
    state: str = Query("flyai"),
    db: AsyncSession = Depends(get_db),
) -> RedirectResponse:
    """微信 OAuth 回调，完成登录后重定向到客户端。"""
    data = await auth_service.login_by_wechat(db, code)
    params = urlencode({"token": data.access_token})
    return RedirectResponse(url=f"{settings.CLIENT_BASE_URL}/login/wechat-callback?{params}")


@router.post("/login/wechat")
async def login_wechat(
    body: LoginWechatRequest,
    db: AsyncSession = Depends(get_db),
) -> Result:
    """微信授权码登录（客户端直接传 code 方式）。"""
    await check_rate_limit(f"login:wechat:{body.code}")
    data = await auth_service.login_by_wechat(db, body.code)
    return Result.success(data=data)


@router.post("/sms/send")
async def sms_send(body: SendSmsRequest) -> Result:
    """发送短信验证码。"""
    await check_rate_limit(f"sms:send:{body.phone}")
    await auth_service.send_sms_code(body.phone)
    return Result.success(message="验证码已发送")


@router.post("/logout")
async def api_logout(
    authorization: str = Header(..., description="Bearer <token>"),
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """退出登录。"""
    token = authorization.removeprefix("Bearer ").strip()
    await auth_service.logout(token)
    return Result.success(message="已退出登录")


@router.get("/profile")
async def get_profile(
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取当前用户资料。"""
    data = await auth_service.get_profile(db, current_user["user_id"])
    return Result.success(data=data)


@router.put("/profile")
async def update_profile(
    body: UpdateProfileRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """更新当前用户资料。"""
    data = await auth_service.update_profile(
        db, current_user["user_id"], body
    )
    return Result.success(data=data)
