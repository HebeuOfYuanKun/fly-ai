from __future__ import annotations

from pydantic import BaseModel, Field


class StartStreamRequest(BaseModel):
    """启动视频流请求。"""

    device_id: str | None = Field(None, description="设备 ID，与 stream_url 二选一")
    stream_url: str | None = Field(None, max_length=500, description="视频流源地址")
    stream_name: str | None = Field(None, max_length=100, description="自定义流名称")


class StopStreamRequest(BaseModel):
    """停止视频流请求。"""

    session_id: str = Field(..., description="流会话 ID")


class PlayUrlResponse(BaseModel):
    """播放地址响应。"""

    session_id: str
    webrtc: str
    flv: str
    hls: str
    rtsp: str


class ScreenshotRequest(BaseModel):
    """截图请求。"""

    session_id: str = Field(..., description="流会话 ID")


class ActiveStreamResponse(BaseModel):
    """活跃视频流信息。"""

    session_id: str
    stream_name: str
    source_url: str | None = None
    device_id: str | None = None
    readers: int = 0
