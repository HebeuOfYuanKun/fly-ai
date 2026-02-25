from __future__ import annotations

import datetime
from decimal import Decimal
from typing import Any

from pydantic import BaseModel, ConfigDict, Field


class AlertSyncItem(BaseModel):
    """单条预警同步数据。"""

    alert_type: str = Field(..., max_length=50, description="预警类型")
    alert_level: int = Field(1, ge=1, le=3, description="1=普通, 2=重要, 3=紧急")
    confidence: Decimal = Field(..., ge=0, le=1, description="检测置信度")
    device_id: str = Field(..., description="设备 ID")
    mission_id: str | None = Field(None, description="关联任务 ID")
    latitude: Decimal | None = Field(None, description="GPS 纬度")
    longitude: Decimal | None = Field(None, description="GPS 经度")
    altitude: Decimal | None = Field(None, description="高度（米）")
    snapshot_url: str | None = Field(None, max_length=500, description="截图 MinIO 路径")
    video_clip_url: str | None = Field(None, max_length=500, description="视频片段路径")
    alert_time: datetime.datetime = Field(..., description="预警时间")


class AlertSyncRequest(BaseModel):
    """预警记录批量同步请求。"""

    alerts: list[AlertSyncItem] = Field(..., min_length=1, description="预警记录列表")


class AlertRecordResponse(BaseModel):
    """预警记录响应。"""

    id: str
    mission_id: str | None
    device_id: str
    alert_type: str
    alert_level: int
    confidence: float
    latitude: float | None
    longitude: float | None
    altitude: float | None
    snapshot_url: str | None
    video_clip_url: str | None
    is_false_alarm: bool
    synced: bool
    alert_time: datetime.datetime
    created_at: datetime.datetime

    model_config = {"from_attributes": True}


class AlertListRecordResponse(AlertRecordResponse):
    """预警列表项响应（含设备名称）。"""

    device_name: str | None = None


class AlertListQuery(BaseModel):
    """预警列表查询参数。"""

    device_id: str | None = None
    alert_type: str | None = None
    alert_level: int | None = None
    start_time: datetime.datetime | None = None
    end_time: datetime.datetime | None = None


class AlertDetailResponse(BaseModel):
    """预警详情响应。"""

    id: str
    mission_id: str | None
    device_id: str
    device_name: str | None = None
    alert_type: str
    alert_level: int
    confidence: float
    latitude: float | None
    longitude: float | None
    altitude: float | None
    snapshot_url: str | None
    video_clip_url: str | None
    is_false_alarm: bool
    false_alarm_by: str | None
    alert_time: datetime.datetime
    created_at: datetime.datetime

    model_config = ConfigDict(from_attributes=True)


class AlertExportQuery(BaseModel):
    """预警导出查询参数。"""

    device_id: str | None = None
    alert_type: str | None = None
    start_time: datetime.datetime | None = None
    end_time: datetime.datetime | None = None


class AlertStatsResponse(BaseModel):
    """预警统计响应。"""

    total: int
    by_type: dict[str, int]
    by_level: dict[str, int]
    by_date: list[dict[str, Any]]


class AlertBatchItem(BaseModel):
    """单条预警上报数据。"""

    device_id: int = Field(..., description="设备 ID")
    alert_type: str = Field(..., max_length=50, description="预警类型")
    alert_level: int = Field(1, ge=1, le=3, description="1=普通, 2=重要, 3=紧急")
    confidence: float = Field(..., ge=0, le=1, description="检测置信度")
    latitude: float | None = Field(None, description="GPS 纬度")
    longitude: float | None = Field(None, description="GPS 经度")
    altitude: float | None = Field(None, description="高度（米）")
    alert_time: datetime.datetime = Field(..., description="预警时间")
    mission_id: int | None = Field(None, description="关联任务 ID")


class AlertBatchRequest(BaseModel):
    """批量预警上报请求。"""

    alerts: list[AlertBatchItem] = Field(
        ..., min_length=1, max_length=100, description="预警记录列表"
    )


class AlertBatchResponse(BaseModel):
    """批量上报响应。"""

    success_count: int
    failed_count: int
    created_ids: list[str]
