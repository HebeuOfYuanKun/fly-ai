# 检测推理已迁移至移动端（Flutter + TFLite）
# 此模块仅保留历史兼容和误报标记等辅助功能
from __future__ import annotations

from pydantic import BaseModel, Field


class FeedbackRequest(BaseModel):
    """误报标记请求。"""

    alert_id: str = Field(..., description="预警记录 ID")
    is_false_alarm: bool = Field(..., description="是否为误报")
