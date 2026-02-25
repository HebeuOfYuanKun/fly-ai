"""基于 Redis 的请求频率限制。"""

from __future__ import annotations

import logging

from app.common.error_codes import ErrorCode
from app.common.exceptions import BusinessException
from app.core.redis import get_redis

logger = logging.getLogger(__name__)


async def check_rate_limit(
    key: str,
    max_requests: int = 10,
    window: int = 60,
) -> None:
    """检查请求频率是否超限。

    Args:
        key: Redis 键，用于标识限流维度（如手机号、邮箱等）。
        max_requests: 时间窗口内允许的最大请求数。
        window: 时间窗口（秒）。

    Raises:
        BusinessException: 超过限流阈值时抛出 AUTH_RATE_LIMITED。
    """
    try:
        redis = get_redis()
        full_key = f"rate:{key}"
        current = await redis.incr(full_key)
        if current == 1:
            await redis.expire(full_key, window)
        if current > max_requests:
            raise BusinessException(ErrorCode.AUTH_RATE_LIMITED)
    except BusinessException:
        raise
    except Exception as e:
        logger.warning("限流检查失败，放行请求: key=%s, err=%s", key, e)
