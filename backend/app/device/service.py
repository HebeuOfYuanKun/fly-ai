from __future__ import annotations

import logging

import httpx
from sqlalchemy import or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.error_codes import ErrorCode
from app.common.exceptions import BusinessException
from app.common.pagination import PaginationParams, paginate
from app.common.response import PageResult
from app.device.models import Device
from app.device.schemas import (
    DeviceCreateRequest,
    DeviceListQuery,
    DeviceResponse,
    DeviceUpdateRequest,
)

logger = logging.getLogger(__name__)

VALID_TRANSITIONS: dict[int, set[int]] = {
    0: {1},
    1: {0, 2, 3},
    2: {1},
    3: {1},
}


async def validate_camera_stream(stream_url: str) -> bool:
    """尝试 HEAD 请求验证摄像头视频流地址是否可达。"""
    try:
        async with httpx.AsyncClient(timeout=5.0) as client:
            resp = await client.head(stream_url)
            return resp.status_code < 400
    except Exception:
        logger.debug("摄像头流地址验证失败: %s", stream_url)
        return False


def _to_response(device: Device) -> DeviceResponse:
    """将 Device ORM 对象转换为 DeviceResponse。"""
    return DeviceResponse(
        id=str(device.id),
        user_id=str(device.user_id),
        device_type=device.device_type,
        name=device.name,
        serial_number=device.serial_number,
        model=device.model,
        stream_url=device.stream_url,
        stream_protocol=device.stream_protocol,
        status=device.status,
        total_flight_hours=float(device.total_flight_hours),
        purchase_date=device.purchase_date,
        last_online_time=device.last_online_time,
        created_at=device.created_at,
    )


async def create_device(
    db: AsyncSession,
    user_id: int,
    data: DeviceCreateRequest,
) -> DeviceResponse:
    """创建设备记录。"""
    if data.device_type == 2:
        if not data.stream_url or not data.stream_url.strip():
            raise BusinessException(ErrorCode.DEVICE_CAMERA_STREAM_INVALID)

    if data.serial_number:
        stmt = select(Device).where(
            Device.serial_number == data.serial_number,
            Device.deleted == 0,
        )
        result = await db.execute(stmt)
        if result.scalar_one_or_none() is not None:
            raise BusinessException(ErrorCode.DEVICE_ALREADY_EXISTS)

    device = Device(
        user_id=user_id,
        device_type=data.device_type,
        name=data.name,
        serial_number=data.serial_number,
        model=data.model,
        stream_url=data.stream_url,
        stream_protocol=data.stream_protocol,
        purchase_date=data.purchase_date,
        status=0,
    )
    db.add(device)
    await db.flush()
    return _to_response(device)


async def get_device(db: AsyncSession, device_id: int) -> DeviceResponse:
    """获取设备详情，不存在或已删除时抛出异常。"""
    stmt = select(Device).where(Device.id == device_id, Device.deleted == 0)
    result = await db.execute(stmt)
    device = result.scalar_one_or_none()
    if device is None:
        raise BusinessException(ErrorCode.DEVICE_NOT_FOUND)
    return _to_response(device)


async def list_devices(
    db: AsyncSession,
    user_id: int,
    query: DeviceListQuery,
    pagination: PaginationParams,
) -> PageResult:
    """分页查询设备列表，支持类型、状态和关键字筛选。"""
    stmt = select(Device).where(Device.user_id == user_id, Device.deleted == 0)

    if query.device_type is not None:
        stmt = stmt.where(Device.device_type == query.device_type)
    if query.status is not None:
        stmt = stmt.where(Device.status == query.status)
    if query.keyword:
        pattern = f"%{query.keyword}%"
        stmt = stmt.where(
            or_(
                Device.name.like(pattern),
                Device.serial_number.like(pattern),
            )
        )

    stmt = stmt.order_by(Device.created_at.desc())
    page_result = await paginate(db, stmt, pagination)
    page_result.records = [_to_response(d) for d in page_result.records]
    return page_result


async def update_device(
    db: AsyncSession,
    device_id: int,
    data: DeviceUpdateRequest,
) -> DeviceResponse:
    """更新设备信息。"""
    stmt = select(Device).where(Device.id == device_id, Device.deleted == 0)
    result = await db.execute(stmt)
    device = result.scalar_one_or_none()
    if device is None:
        raise BusinessException(ErrorCode.DEVICE_NOT_FOUND)

    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(device, field, value)
    await db.flush()
    return _to_response(device)


async def delete_device(db: AsyncSession, device_id: int) -> None:
    """软删除设备。"""
    stmt = select(Device).where(Device.id == device_id, Device.deleted == 0)
    result = await db.execute(stmt)
    device = result.scalar_one_or_none()
    if device is None:
        raise BusinessException(ErrorCode.DEVICE_NOT_FOUND)

    device.deleted = 1
    await db.flush()


async def update_status(
    db: AsyncSession,
    device_id: int,
    new_status: int,
) -> DeviceResponse:
    """变更设备状态，校验状态机转换规则。"""
    stmt = select(Device).where(Device.id == device_id, Device.deleted == 0)
    result = await db.execute(stmt)
    device = result.scalar_one_or_none()
    if device is None:
        raise BusinessException(ErrorCode.DEVICE_NOT_FOUND)

    allowed = VALID_TRANSITIONS.get(device.status, set())
    if new_status not in allowed:
        raise BusinessException(
            ErrorCode.DEVICE_STATUS_INVALID,
            f"不允许从状态 {device.status} 变更为 {new_status}",
        )

    device.status = new_status
    await db.flush()
    return _to_response(device)
