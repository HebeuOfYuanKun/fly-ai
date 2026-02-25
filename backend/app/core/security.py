from __future__ import annotations

import datetime
from typing import Any

import bcrypt
from jose import JWTError, jwt

from app.core.config import settings
from app.core.redis import get_redis

TOKEN_BLACKLIST_PREFIX = "token:blacklist:"


def create_access_token(data: dict[str, Any], expires_delta: int | None = None) -> str:
    """创建 JWT 访问令牌。

    Args:
        data: 需要编码到令牌中的数据（至少包含 sub）。
        expires_delta: 过期时间（分钟），默认使用配置值。

    Returns:
        编码后的 JWT 字符串。
    """
    to_encode = data.copy()
    minutes = expires_delta or settings.JWT_EXPIRE_MINUTES
    expire = datetime.datetime.now(datetime.UTC) + datetime.timedelta(minutes=minutes)
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, settings.JWT_SECRET_KEY, algorithm=settings.JWT_ALGORITHM)


def verify_token(token: str) -> dict[str, Any]:
    """验证并解码 JWT 令牌。

    Args:
        token: JWT 字符串。

    Returns:
        解码后的 payload 字典。

    Raises:
        JWTError: 令牌无效或已过期时抛出。
    """
    return jwt.decode(token, settings.JWT_SECRET_KEY, algorithms=[settings.JWT_ALGORITHM])


async def add_to_blacklist(token: str, expires_in: int | None = None) -> None:
    """将令牌加入 Redis 黑名单。

    Args:
        token: 需要作废的 JWT 字符串。
        expires_in: 黑名单保留时间（秒），默认与令牌过期时间一致。
    """
    redis = get_redis()
    ttl = expires_in or settings.JWT_EXPIRE_MINUTES * 60
    await redis.setex(f"{TOKEN_BLACKLIST_PREFIX}{token}", ttl, "1")


async def is_blacklisted(token: str) -> bool:
    """检查令牌是否在黑名单中。"""
    redis = get_redis()
    return await redis.exists(f"{TOKEN_BLACKLIST_PREFIX}{token}") > 0


def hash_password(password: str) -> str:
    """使用 bcrypt 对密码进行哈希。"""
    return bcrypt.hashpw(password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")


def verify_password(plain_password: str, hashed_password: str) -> bool:
    """验证明文密码与哈希密码是否匹配。"""
    return bcrypt.checkpw(plain_password.encode("utf-8"), hashed_password.encode("utf-8"))
