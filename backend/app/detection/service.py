# 检测推理已迁移至移动端（Flutter + TFLite）
# 此模块仅保留历史兼容和误报标记等辅助功能
from __future__ import annotations

import logging

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.alert.models import AlertRecord
from app.common.error_codes import ErrorCode
from app.common.exceptions import BusinessException

logger = logging.getLogger(__name__)


async def mark_false_alarm(db: AsyncSession, alert_id: str, user_id: int) -> None:
    """标记预警为误报。

    Args:
        db: 异步数据库会话。
        alert_id: 预警记录 ID。
        user_id: 操作用户 ID。
    """
    stmt = select(AlertRecord).where(AlertRecord.id == int(alert_id))
    result = await db.execute(stmt)
    record = result.scalar_one_or_none()
    if record is None:
        raise BusinessException(ErrorCode.ALERT_NOT_FOUND)

    record.is_false_alarm = 1
    record.false_alarm_by = user_id
    await db.flush()
