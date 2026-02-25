from __future__ import annotations

import datetime

from pydantic import BaseModel, Field


class ModelUploadResponse(BaseModel):
    """模型上传响应。"""

    id: str
    name: str
    version: str
    status: int
    created_at: datetime.datetime


class ModelDetailResponse(BaseModel):
    """模型详情响应。"""

    id: str
    name: str
    version: str
    description: str | None
    file_size: int
    file_md5: str
    supported_labels: list[str] | None
    format: str
    status: int
    validation_message: str | None
    uploaded_by: str
    created_at: datetime.datetime
    download_url: str | None = None


class ModelListQuery(BaseModel):
    """模型列表查询参数。"""

    status: int | None = Field(None, ge=0, le=3)
    name: str | None = None


class ModelListItem(BaseModel):
    """模型列表项。"""

    id: str
    name: str
    version: str
    format: str
    status: int
    file_size: int
    created_at: datetime.datetime


class ValidationStatusResponse(BaseModel):
    """模型校验状态响应。"""

    model_id: str
    status: int
    validation_message: str | None
