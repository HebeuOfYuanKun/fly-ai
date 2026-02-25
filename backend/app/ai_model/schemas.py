from __future__ import annotations

import datetime

from pydantic import BaseModel, ConfigDict, Field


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


class MarketplaceListItem(BaseModel):
    """模型广场列表项。"""

    id: str
    name: str
    version: str
    description: str | None
    supported_labels: dict | None
    file_size: int
    tflite_file_size: int | None
    download_count: int
    uploaded_by: str
    created_at: datetime.datetime

    model_config = ConfigDict(from_attributes=True)


class ModelReviewRequest(BaseModel):
    """模型审核请求。"""

    review_status: int = Field(..., ge=1, le=2, description="1=通过, 2=拒绝")
    review_message: str | None = Field(None, max_length=500)


class ModelDownloadResponse(BaseModel):
    """模型下载响应。"""

    download_url: str
    file_size: int
    file_md5: str


class MyModelListItem(BaseModel):
    """我的模型列表项。"""

    id: str
    name: str
    version: str
    format: str
    status: int
    visibility: int
    review_status: int
    review_message: str | None
    file_size: int
    download_count: int
    created_at: datetime.datetime
