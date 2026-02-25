from __future__ import annotations

import datetime
from typing import Any

from fastapi import APIRouter, Depends, Query
from pydantic import BaseModel, Field
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth.models import User
from app.common.deps import get_current_user, get_db
from app.common.exceptions import BusinessException
from app.common.error_codes import ErrorCode
from app.common.pagination import PaginationParams, paginate
from app.common.response import Result
from app.device.models import Device
from app.alert.models import AlertRecord

router = APIRouter()


def _require_admin(current_user: dict[str, Any]) -> None:
    """校验管理员权限。"""
    if current_user.get("role") != 1:
        raise BusinessException(ErrorCode.AUTH_PERMISSION_DENIED)


class UserStatusRequest(BaseModel):
    """修改用户状态请求。"""

    status: int = Field(..., ge=0, le=1)


class UserAdminResponse(BaseModel):
    """管理后台用户列表项。"""

    id: str
    nickname: str
    phone: str | None
    email: str | None
    role: int
    status: int
    last_login_time: datetime.datetime | None
    created_at: datetime.datetime

    model_config = {"from_attributes": True}


class DashboardStats(BaseModel):
    """仪表盘统计数据。"""

    userCount: int = 0
    deviceCount: int = 0
    todayAlertCount: int = 0
    pendingModelCount: int = 0


@router.get("/users")
async def list_users(
    role: int | None = Query(None, ge=0, le=1),
    status: int | None = Query(None, ge=0, le=1),
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
    pagination: PaginationParams = Depends(),
) -> Result:
    """管理后台查询用户列表。"""
    _require_admin(current_user)

    stmt = select(User).where(User.deleted == 0)
    if role is not None:
        stmt = stmt.where(User.role == role)
    if status is not None:
        stmt = stmt.where(User.status == status)
    stmt = stmt.order_by(User.created_at.desc())

    page = await paginate(db, stmt, pagination)

    records = [
        UserAdminResponse(
            id=str(u.id),
            nickname=u.nickname,
            phone=u.phone,
            email=u.email,
            role=u.role,
            status=u.status,
            last_login_time=u.last_login_time,
            created_at=u.created_at,
        ).model_dump()
        for u in page.records
    ]
    return Result.success(data={
        "records": records,
        "total": page.total,
        "page": page.page,
        "size": page.size,
    })


@router.put("/users/{user_id}/status")
async def update_user_status(
    user_id: int,
    body: UserStatusRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """管理后台启用/禁用用户。"""
    _require_admin(current_user)

    stmt = select(User).where(User.id == user_id, User.deleted == 0)
    result = await db.execute(stmt)
    user = result.scalar_one_or_none()
    if user is None:
        raise BusinessException(ErrorCode.AUTH_USER_NOT_FOUND)

    user.status = body.status
    await db.flush()
    return Result.success(message="状态已更新")


@router.get("/dashboard/stats")
async def dashboard_stats(
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """管理后台仪表盘统计。"""
    _require_admin(current_user)

    user_count = (
        await db.execute(select(func.count()).select_from(User).where(User.deleted == 0))
    ).scalar_one()

    device_count = (
        await db.execute(select(func.count()).select_from(Device).where(Device.deleted == 0))
    ).scalar_one()

    today_start = datetime.datetime.combine(
        datetime.date.today(), datetime.time.min, tzinfo=datetime.UTC
    )
    today_alert_count = (
        await db.execute(
            select(func.count())
            .select_from(AlertRecord)
            .where(AlertRecord.alert_time >= today_start)
        )
    ).scalar_one()

    return Result.success(data=DashboardStats(
        userCount=user_count,
        deviceCount=device_count,
        todayAlertCount=today_alert_count,
        pendingModelCount=0,
    ).model_dump())


@router.get("/dashboard/recent-alerts")
async def recent_alerts(
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """管理后台最近 10 条预警。"""
    _require_admin(current_user)

    stmt = (
        select(AlertRecord)
        .order_by(AlertRecord.alert_time.desc())
        .limit(10)
    )
    result = await db.execute(stmt)
    records = result.scalars().all()

    data = []
    for r in records:
        data.append({
            "id": str(r.id),
            "alert_type": r.alert_type,
            "alert_level": r.alert_level,
            "confidence": str(r.confidence),
            "device_id": str(r.device_id),
            "device_name": str(r.device_id),
            "alert_time": r.alert_time.isoformat() if r.alert_time else None,
        })
    return Result.success(data=data)


@router.get("/devices")
async def list_admin_devices(
    device_type: int | None = Query(None, ge=1, le=2),
    status: int | None = Query(None, ge=0, le=3),
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
    pagination: PaginationParams = Depends(),
) -> Result:
    """管理后台查询所有设备（跨用户）。"""
    _require_admin(current_user)

    stmt = select(Device, User.nickname).outerjoin(User, Device.user_id == User.id).where(
        Device.deleted == 0
    )
    if device_type is not None:
        stmt = stmt.where(Device.device_type == device_type)
    if status is not None:
        stmt = stmt.where(Device.status == status)
    stmt = stmt.order_by(Device.created_at.desc())

    count_stmt = select(func.count()).select_from(Device).where(Device.deleted == 0)
    if device_type is not None:
        count_stmt = count_stmt.where(Device.device_type == device_type)
    if status is not None:
        count_stmt = count_stmt.where(Device.status == status)
    total = (await db.execute(count_stmt)).scalar_one()

    paged = stmt.offset(pagination.offset).limit(pagination.size)
    result = await db.execute(paged)
    rows = result.all()

    records = []
    for device, nickname in rows:
        records.append({
            "id": str(device.id),
            "name": device.name,
            "user_id": str(device.user_id),
            "user_nickname": nickname or "-",
            "device_type": device.device_type,
            "status": device.status,
            "serial_number": device.serial_number,
            "last_online_time": device.last_online_time.isoformat() if device.last_online_time else None,
            "created_at": device.created_at.isoformat(),
        })

    return Result.success(data={
        "records": records,
        "total": total,
        "page": pagination.page,
        "size": pagination.size,
    })


@router.get("/settings")
async def get_settings(
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取系统设置（内存占位）。"""
    _require_admin(current_user)
    return Result.success(data={
        "max_storage_gb": 100,
        "auto_cleanup_enabled": False,
        "notification_channels": ["wechat"],
    })


@router.put("/settings")
async def save_settings(
    body: dict[str, Any],
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """保存系统设置（占位实现）。"""
    _require_admin(current_user)
    return Result.success(message="设置已保存")
