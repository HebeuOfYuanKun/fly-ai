from __future__ import annotations

import datetime

from pydantic import BaseModel, Field


class DeviceCreateRequest(BaseModel):
    """创建设备请求。"""

    device_type: int = Field(..., ge=1, le=2, description="1=无人机, 2=摄像头")
    name: str = Field(..., min_length=1, max_length=100)
    serial_number: str | None = Field(None, max_length=100)
    model: str | None = Field(None, max_length=100)
    stream_url: str | None = Field(None, max_length=500)
    stream_protocol: str | None = Field(None, pattern=r"^(RTSP|RTMP|GB28181|ONVIF)$")
    purchase_date: datetime.date | None = None


class DeviceUpdateRequest(BaseModel):
    """更新设备请求。"""

    name: str | None = Field(None, min_length=1, max_length=100)
    model: str | None = Field(None, max_length=100)
    stream_url: str | None = Field(None, max_length=500)
    stream_protocol: str | None = Field(None, pattern=r"^(RTSP|RTMP|GB28181|ONVIF)$")


class DeviceStatusRequest(BaseModel):
    """变更设备状态请求。"""

    status: int = Field(..., ge=0, le=3)


class DeviceListQuery(BaseModel):
    """设备列表查询参数。"""

    device_type: int | None = Field(None, ge=1, le=2)
    status: int | None = Field(None, ge=0, le=3)
    keyword: str | None = None


class DeviceResponse(BaseModel):
    """设备响应。"""

    id: str
    user_id: str
    device_type: int
    name: str
    serial_number: str | None
    model: str | None
    stream_url: str | None
    stream_protocol: str | None
    status: int
    total_flight_hours: float
    purchase_date: datetime.date | None
    last_online_time: datetime.datetime | None
    created_at: datetime.datetime

    model_config = {"from_attributes": True}
