from __future__ import annotations

from snowflake import SnowflakeGenerator

from app.core.config import settings

_generator = SnowflakeGenerator(
    instance=settings.SNOWFLAKE_WORKER_ID,
)


def generate_id() -> int:
    """生成全局唯一的 Snowflake ID（BIGINT）。"""
    return next(_generator)
