from __future__ import annotations

import hashlib
import logging

from fastapi import UploadFile
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.ai_model.models import AiModel
from app.ai_model.schemas import (
    MarketplaceListItem,
    ModelDetailResponse,
    ModelDownloadResponse,
    ModelListItem,
    ModelListQuery,
    ModelUploadResponse,
    MyModelListItem,
    ValidationStatusResponse,
)
from app.ai_model.tasks import validate_model_task
from app.common.error_codes import ErrorCode
from app.common.exceptions import BusinessException
from app.common.pagination import PaginationParams, paginate
from app.common.response import PageResult
from app.core.minio_client import get_presigned_url, upload_file

logger = logging.getLogger(__name__)

ALLOWED_FORMATS = {"ONNX", "PT", "ENGINE"}


async def upload_model(
    db: AsyncSession,
    user_id: int,
    file: UploadFile,
    name: str,
    version: str,
    description: str | None,
    format: str,
) -> ModelUploadResponse:
    """上传模型文件到 MinIO，创建数据库记录，异步触发校验。"""
    format = format.upper()
    if format not in ALLOWED_FORMATS:
        raise BusinessException(ErrorCode.MODEL_FORMAT_UNSUPPORTED)

    content = await file.read()
    file_size = len(content)
    file_md5 = hashlib.md5(content).hexdigest()

    object_name = f"models/{file_md5}_{name}.{format.lower()}"
    upload_file(object_name, content, content_type="application/octet-stream")

    model = AiModel(
        name=name,
        version=version,
        description=description,
        file_path=object_name,
        file_size=file_size,
        file_md5=file_md5,
        format=format,
        status=0,
        uploaded_by=user_id,
    )
    db.add(model)
    await db.flush()

    validate_model_task.delay(model.id)

    return ModelUploadResponse(
        id=str(model.id),
        name=model.name,
        version=model.version,
        status=model.status,
        created_at=model.created_at,
    )


async def list_models(
    db: AsyncSession,
    query: ModelListQuery,
    pagination: PaginationParams,
) -> PageResult:
    """分页查询模型列表，支持状态和名称筛选。"""
    stmt = select(AiModel)

    if query.status is not None:
        stmt = stmt.where(AiModel.status == query.status)
    if query.name:
        stmt = stmt.where(AiModel.name.like(f"%{query.name}%"))

    stmt = stmt.order_by(AiModel.created_at.desc())
    page_result = await paginate(db, stmt, pagination)
    page_result.records = [_to_list_item(m) for m in page_result.records]
    return page_result


async def get_model(db: AsyncSession, model_id: int) -> ModelDetailResponse:
    """获取模型详情，含预签名下载链接。"""
    model = await _get_model_or_raise(db, model_id)
    download_url = get_presigned_url(model.file_path, expires=3600)
    return _to_detail(model, download_url)


async def activate_model(db: AsyncSession, model_id: int) -> ModelDetailResponse:
    """激活模型，设置状态为活跃，并触发热加载。"""
    model = await _get_model_or_raise(db, model_id)
    model.status = 1
    await db.flush()

    try:
        from app.detection.model_manager import model_manager
        presigned = get_presigned_url(model.file_path, expires=600)
        labels = model.supported_labels if isinstance(model.supported_labels, list) else None
        model_manager.load(presigned, str(model.id), labels)
    except Exception:
        logger.warning("模型热加载失败（非阻塞）: model_id=%d", model_id)

    return _to_detail(model)


async def archive_model(db: AsyncSession, model_id: int) -> ModelDetailResponse:
    """归档模型，设置状态为归档。"""
    model = await _get_model_or_raise(db, model_id)
    model.status = 2
    await db.flush()
    return _to_detail(model)


async def get_validation_status(
    db: AsyncSession,
    model_id: int,
) -> ValidationStatusResponse:
    """查询模型当前校验状态。"""
    model = await _get_model_or_raise(db, model_id)
    return ValidationStatusResponse(
        model_id=str(model.id),
        status=model.status,
        validation_message=model.validation_message,
    )


async def _get_model_or_raise(db: AsyncSession, model_id: int) -> AiModel:
    """查询模型记录，不存在则抛出异常。"""
    stmt = select(AiModel).where(AiModel.id == model_id)
    result = await db.execute(stmt)
    model = result.scalar_one_or_none()
    if model is None:
        raise BusinessException(ErrorCode.MODEL_NOT_FOUND)
    return model


def _to_list_item(model: AiModel) -> ModelListItem:
    """将 AiModel 转换为列表项。"""
    return ModelListItem(
        id=str(model.id),
        name=model.name,
        version=model.version,
        format=model.format,
        status=model.status,
        file_size=model.file_size,
        created_at=model.created_at,
    )


async def get_marketplace_models(
    db: AsyncSession,
    pagination: PaginationParams,
) -> PageResult:
    """查询模型广场列表：公开且审核通过的模型，按下载量倒序。"""
    stmt = (
        select(AiModel)
        .where(AiModel.visibility == 1, AiModel.review_status == 1)
        .order_by(AiModel.download_count.desc())
    )
    page_result = await paginate(db, stmt, pagination)
    page_result.records = [_to_marketplace_item(m) for m in page_result.records]
    return page_result


async def get_my_models(
    db: AsyncSession,
    user_id: int,
    pagination: PaginationParams,
) -> PageResult:
    """查询当前用户上传的模型列表。"""
    stmt = (
        select(AiModel)
        .where(AiModel.uploaded_by == user_id)
        .order_by(AiModel.created_at.desc())
    )
    page_result = await paginate(db, stmt, pagination)
    page_result.records = [_to_my_model_item(m) for m in page_result.records]
    return page_result


async def review_model(
    db: AsyncSession,
    model_id: int,
    reviewer_id: int,
    review_status: int,
    review_message: str | None,
) -> ModelDetailResponse:
    """审核模型，更新审核状态及意见。"""
    model = await _get_model_or_raise(db, model_id)
    if model.review_status != 0:
        raise BusinessException(ErrorCode.MODEL_REVIEW_STATUS_INVALID)

    model.review_status = review_status
    model.reviewed_by = reviewer_id
    model.review_message = review_message
    await db.flush()
    return _to_detail(model)


async def get_download_info(
    db: AsyncSession,
    model_id: int,
) -> ModelDownloadResponse:
    """获取模型 TFLite 文件下载信息，包含预签名 URL。"""
    model = await _get_model_or_raise(db, model_id)
    if not model.tflite_file_path:
        raise BusinessException(ErrorCode.MODEL_TFLITE_NOT_AVAILABLE)

    download_url = get_presigned_url(model.tflite_file_path, expires=3600)
    return ModelDownloadResponse(
        download_url=download_url,
        file_size=model.tflite_file_size or model.file_size,
        file_md5=model.file_md5,
    )


async def increment_download_count(
    db: AsyncSession,
    model_id: int,
) -> None:
    """下载计数 +1。"""
    model = await _get_model_or_raise(db, model_id)
    model.download_count = model.download_count + 1
    await db.flush()


def _to_detail(
    model: AiModel,
    download_url: str | None = None,
) -> ModelDetailResponse:
    """将 AiModel 转换为详情响应。"""
    labels = None
    if isinstance(model.supported_labels, list):
        labels = model.supported_labels
    return ModelDetailResponse(
        id=str(model.id),
        name=model.name,
        version=model.version,
        description=model.description,
        file_size=model.file_size,
        file_md5=model.file_md5,
        supported_labels=labels,
        format=model.format,
        status=model.status,
        validation_message=model.validation_message,
        uploaded_by=str(model.uploaded_by),
        created_at=model.created_at,
        download_url=download_url,
    )


def _to_marketplace_item(model: AiModel) -> MarketplaceListItem:
    """将 AiModel 转换为模型广场列表项。"""
    labels = None
    if isinstance(model.supported_labels, dict):
        labels = model.supported_labels
    return MarketplaceListItem(
        id=str(model.id),
        name=model.name,
        version=model.version,
        description=model.description,
        supported_labels=labels,
        file_size=model.file_size,
        tflite_file_size=model.tflite_file_size,
        download_count=model.download_count,
        uploaded_by=str(model.uploaded_by),
        created_at=model.created_at,
    )


def _to_my_model_item(model: AiModel) -> MyModelListItem:
    """将 AiModel 转换为我的模型列表项。"""
    return MyModelListItem(
        id=str(model.id),
        name=model.name,
        version=model.version,
        format=model.format,
        status=model.status,
        visibility=model.visibility,
        review_status=model.review_status,
        review_message=model.review_message,
        file_size=model.file_size,
        download_count=model.download_count,
        created_at=model.created_at,
    )
