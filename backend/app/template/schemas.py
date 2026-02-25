from __future__ import annotations

import datetime
from typing import Any

from pydantic import BaseModel, ConfigDict, Field


class TemplateCreateRequest(BaseModel):
    """创建检测模板请求。"""

    name: str = Field(..., min_length=1, max_length=100)
    description: str | None = Field(None, max_length=500)


class TemplateUpdateRequest(BaseModel):
    """更新检测模板请求，需携带 version 用于乐观锁校验。"""

    name: str | None = Field(None, min_length=1, max_length=100)
    description: str | None = Field(None, max_length=500)
    version: int = Field(..., ge=1)


class TargetCreateRequest(BaseModel):
    """添加识别目标请求。"""

    target_label: str = Field(..., min_length=1, max_length=50)
    confidence_threshold: float = Field(0.50, ge=0, le=1)
    is_alert_target: int = Field(0, ge=0, le=1)


class AlertRuleCreateRequest(BaseModel):
    """添加预警规则请求。"""

    rule_name: str = Field(..., min_length=1, max_length=100)
    rule_condition: dict[str, Any] = Field(...)
    alert_level: int = Field(1, ge=1, le=3)


class TargetResponse(BaseModel):
    """识别目标响应。"""

    id: str
    template_id: str
    target_label: str
    confidence_threshold: float
    is_alert_target: int
    created_at: datetime.datetime

    model_config = ConfigDict(from_attributes=True)


class AlertRuleResponse(BaseModel):
    """预警规则响应。"""

    id: str
    template_id: str
    rule_name: str
    rule_condition: dict[str, Any]
    alert_level: int
    created_at: datetime.datetime

    model_config = ConfigDict(from_attributes=True)


class TemplateListResponse(BaseModel):
    """检测模板列表响应。"""

    id: str
    name: str
    description: str | None
    version: int
    status: int
    created_at: datetime.datetime

    model_config = ConfigDict(from_attributes=True)


class TemplateDetailResponse(BaseModel):
    """检测模板详情响应（含目标和规则）。"""

    id: str
    name: str
    description: str | None
    version: int
    status: int
    targets: list[TargetResponse]
    alert_rules: list[AlertRuleResponse]
    created_at: datetime.datetime

    model_config = ConfigDict(from_attributes=True)
