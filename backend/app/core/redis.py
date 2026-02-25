from __future__ import annotations

from redis.asyncio import Redis, from_url

from app.core.config import settings

_redis_client: Redis | None = None


async def init_redis() -> Redis:
    """初始化 Redis 异步连接。"""
    global _redis_client
    _redis_client = from_url(
        settings.REDIS_URL,
        encoding="utf-8",
        decode_responses=True,
    )
    return _redis_client


async def close_redis() -> None:
    """关闭 Redis 连接。"""
    global _redis_client
    if _redis_client is not None:
        await _redis_client.aclose()
        _redis_client = None


def get_redis() -> Redis:
    """获取 Redis 客户端实例，用于 FastAPI 依赖注入。"""
    if _redis_client is None:
        raise RuntimeError("Redis 尚未初始化，请先调用 init_redis()")
    return _redis_client
