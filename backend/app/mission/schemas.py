from __future__ import annotations

import datetime

from pydantic import BaseModel, Field


class MissionCreateRequest(BaseModel):
    """创建飞行任务请求。"""

    device_id: str = Field(..., description="设备 ID")
    template_id: str | None = Field(None, description="检测模板 ID")
    model_id: str | None = Field(None, description="AI 模型 ID")


class MissionResponse(BaseModel):
    """飞行任务响应。"""

    id: str
    device_id: str
    device_name: str | None = None
    template_id: str | None
    model_id: str | None
    operator_id: str
    status: int
    start_time: datetime.datetime | None
    end_time: datetime.datetime | None
    flight_duration: int | None
    detection_count: int
    alert_count: int
    created_at: datetime.datetime

    model_config = {"from_attributes": True}


class MissionListQuery(BaseModel):
    """飞行任务列表查询参数。"""

    device_id: str | None = Field(None, description="设备 ID")
    status: int | None = Field(None, ge=0, le=3, description="任务状态")
