from __future__ import annotations

import datetime
from typing import Any

from pydantic import BaseModel, Field


class GenerateReportRequest(BaseModel):
    """生成飞行报告请求。"""

    mission_id: str = Field(..., description="飞行任务 ID")


class ReportResponse(BaseModel):
    """飞行报告响应。"""

    id: str
    mission_id: str
    title: str
    summary_json: dict[str, Any]
    detection_stats_json: dict[str, Any] | None
    report_file_url: str | None
    report_download_url: str | None = Field(None, description="预签名下载 URL")
    generated_by: str
    created_at: datetime.datetime

    model_config = {"from_attributes": True}


class ReportListQuery(BaseModel):
    """飞行报告列表查询参数。"""

    mission_id: str | None = Field(None, description="飞行任务 ID")
