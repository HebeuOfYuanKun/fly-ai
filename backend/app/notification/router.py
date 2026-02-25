from __future__ import annotations

from typing import Any

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.deps import get_current_user, get_db
from app.common.response import Result
from app.notification import service as notification_service
from app.notification.schemas import TestNotificationRequest, UpdateConfigRequest

router = APIRouter()


@router.get("/config")
async def get_notification_config(
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取用户通知配置。"""
    data = await notification_service.get_config(db, current_user["user_id"])
    return Result.success(data=data)


@router.put("/config")
async def update_notification_config(
    body: UpdateConfigRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """更新用户通知配置。"""
    data = await notification_service.update_config(db, current_user["user_id"], body)
    return Result.success(data=data)


@router.post("/test")
async def send_test_notification(
    body: TestNotificationRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """发送测试通知。"""
    success = await notification_service.send_test_notification(
        db, current_user["user_id"], body.channel,
    )
    if success:
        return Result.success(message="测试通知已发送")
    return Result.error(message="测试通知发送失败")
