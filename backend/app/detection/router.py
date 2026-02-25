# 检测推理已迁移至移动端（Flutter + TFLite）
# 此模块仅保留历史兼容和误报标记等辅助功能
from __future__ import annotations

import logging
from typing import Any

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.deps import get_current_user, get_db
from app.common.response import Result
from app.detection import service as detection_service
from app.detection.schemas import FeedbackRequest

logger = logging.getLogger(__name__)
router = APIRouter()


@router.post("/feedback", summary="标记预警误报")
async def mark_false_alarm(
    body: FeedbackRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """标记预警为误报。"""
    await detection_service.mark_false_alarm(
        db, body.alert_id, current_user["user_id"]
    )
    return Result.success(message="误报标记成功")
