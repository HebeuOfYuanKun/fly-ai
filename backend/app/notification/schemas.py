from __future__ import annotations

from pydantic import BaseModel, Field


class ChannelConfig(BaseModel):
    """单渠道通知配置。"""

    channel: str = Field(..., pattern=r"^(WECHAT|SMS|EMAIL)$")
    enabled: bool = True
    config_json: dict | None = None


class NotificationConfigResponse(BaseModel):
    """通知配置响应。"""

    channels: list[ChannelConfig]


class UpdateConfigRequest(BaseModel):
    """更新通知配置请求。"""

    channels: list[ChannelConfig]


class TestNotificationRequest(BaseModel):
    """测试通知请求。"""

    channel: str = Field(..., pattern=r"^(WECHAT|SMS|EMAIL)$")
