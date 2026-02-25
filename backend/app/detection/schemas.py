from __future__ import annotations

from pydantic import BaseModel, Field


class StartDetectionRequest(BaseModel):
    """启动 AI 检测请求。"""

    session_id: str = Field(..., description="视频流会话 ID")
    device_id: str | None = Field(None, description="设备 ID")
    template_id: str | None = Field(None, description="检测模板 ID")
    model_id: str | None = Field(None, description="AI 模型 ID")


class StopDetectionRequest(BaseModel):
    """停止 AI 检测请求。"""

    session_id: str = Field(..., description="视频流会话 ID")


class DetectionStatusResponse(BaseModel):
    """检测状态响应。"""

    session_id: str
    status: str
    model_id: str | None = None


class FeedbackRequest(BaseModel):
    """误报标记请求。"""

    alert_id: str = Field(..., description="预警记录 ID")
    is_false_alarm: bool = Field(..., description="是否为误报")
