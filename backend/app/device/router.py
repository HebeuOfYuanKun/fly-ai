from __future__ import annotations

from typing import Any

from fastapi import APIRouter, Depends, Query
from pydantic import BaseModel
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.deps import get_current_user, get_db
from app.common.pagination import PaginationParams
from app.common.response import Result
from app.device import service as device_service
from app.device.schemas import (
    DeviceCreateRequest,
    DeviceListQuery,
    DeviceStatusRequest,
    DeviceUpdateRequest,
)

router = APIRouter()


class StreamTestRequest(BaseModel):
    """测试视频流地址请求。"""

    stream_url: str


@router.post("")
async def create_device(
    body: DeviceCreateRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """创建设备。"""
    data = await device_service.create_device(db, current_user["user_id"], body)
    return Result.success(data=data)


@router.get("")
async def list_devices(
    device_type: int | None = Query(None, ge=1, le=2),
    status: int | None = Query(None, ge=0, le=3),
    keyword: str | None = Query(None),
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
    pagination: PaginationParams = Depends(),
) -> Result:
    """查询设备列表。"""
    query = DeviceListQuery(device_type=device_type, status=status, keyword=keyword)
    data = await device_service.list_devices(db, current_user["user_id"], query, pagination)
    return Result.success(data=data)


@router.get("/{device_id}")
async def get_device(
    device_id: int,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取设备详情。"""
    data = await device_service.get_device(db, device_id)
    return Result.success(data=data)


@router.put("/{device_id}")
async def update_device(
    device_id: int,
    body: DeviceUpdateRequest,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """更新设备信息。"""
    data = await device_service.update_device(db, device_id, body)
    return Result.success(data=data)


@router.delete("/{device_id}")
async def delete_device(
    device_id: int,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """删除设备。"""
    await device_service.delete_device(db, device_id)
    return Result.success(message="设备已删除")


@router.post("/test-stream")
async def test_stream(
    body: StreamTestRequest,
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """测试摄像头视频流地址连通性。"""
    reachable = await device_service.validate_camera_stream(body.stream_url)
    return Result.success(data={"reachable": reachable})


@router.put("/{device_id}/status")
async def update_device_status(
    device_id: int,
    body: DeviceStatusRequest,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """变更设备状态。"""
    data = await device_service.update_status(db, device_id, body.status)
    return Result.success(data=data)
