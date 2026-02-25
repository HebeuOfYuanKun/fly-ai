from __future__ import annotations

from typing import Any, AsyncGenerator, Callable

from fastapi import Depends, Header
from jose import JWTError
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.error_codes import ErrorCode
from app.common.exceptions import BusinessException
from app.core.database import async_session_factory
from app.core.security import is_blacklisted, verify_token


async def get_db() -> AsyncGenerator[AsyncSession, None]:
    """获取异步数据库会话，用于路由级别依赖注入。"""
    async with async_session_factory() as session:
        try:
            yield session
            await session.commit()
        except Exception:
            await session.rollback()
            raise


async def get_current_user(
    authorization: str = Header(..., description="Bearer <token>"),
) -> dict[str, Any]:
    """从请求头中提取并验证 JWT，返回当前用户信息。

    Raises:
        BusinessException: 令牌无效、过期或已注销时抛出。
    """
    if not authorization.startswith("Bearer "):
        raise BusinessException(ErrorCode.AUTH_TOKEN_INVALID)

    token = authorization.removeprefix("Bearer ").strip()

    if await is_blacklisted(token):
        raise BusinessException(ErrorCode.AUTH_TOKEN_INVALID, "令牌已注销")

    try:
        payload = verify_token(token)
    except JWTError:
        raise BusinessException(ErrorCode.AUTH_TOKEN_EXPIRED)

    user_id = payload.get("sub")
    if user_id is None:
        raise BusinessException(ErrorCode.AUTH_TOKEN_INVALID)

    return {
        "user_id": int(user_id),
        "role": payload.get("role", ""),
        "username": payload.get("username", ""),
    }


def require_role(*allowed_roles: str) -> Callable:
    """角色权限校验依赖工厂，检查当前用户角色是否在允许列表中。

    Args:
        *allowed_roles: 允许访问的角色名称列表。

    Returns:
        FastAPI 依赖函数。
    """

    async def _check_role(
        current_user: dict[str, Any] = Depends(get_current_user),
    ) -> dict[str, Any]:
        """校验用户角色权限。"""
        if current_user.get("role") not in allowed_roles:
            raise BusinessException(ErrorCode.AUTH_PERMISSION_DENIED)
        return current_user

    return _check_role
