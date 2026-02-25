from __future__ import annotations

from typing import Any

from fastapi import APIRouter, Depends, File, Form, Query, UploadFile
from sqlalchemy.ext.asyncio import AsyncSession

from app.ai_model import service as model_service
from app.ai_model.schemas import ModelListQuery, ModelReviewRequest
from app.common.deps import get_current_user, get_db, require_role
from app.common.pagination import PaginationParams
from app.common.response import Result

router = APIRouter()


@router.get("/marketplace")
async def marketplace_models(
    db: AsyncSession = Depends(get_db),
    pagination: PaginationParams = Depends(),
) -> Result:
    """查询模型广场列表（公开且审核通过），无需登录。"""
    data = await model_service.get_marketplace_models(db, pagination)
    return Result.success(data=data)


@router.get("/my")
async def my_models(
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
    pagination: PaginationParams = Depends(),
) -> Result:
    """查询当前用户上传的模型列表。"""
    data = await model_service.get_my_models(
        db, current_user["user_id"], pagination,
    )
    return Result.success(data=data)


@router.post("/upload")
async def upload_model(
    file: UploadFile = File(...),
    name: str = Form(..., max_length=100),
    version: str = Form(..., max_length=50),
    description: str | None = Form(None, max_length=500),
    format: str = Form(..., pattern=r"^(ONNX|PT|ENGINE)$"),
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(require_role("admin")),
) -> Result:
    """上传 AI 模型文件。"""
    data = await model_service.upload_model(
        db, current_user["user_id"], file, name, version, description, format,
    )
    return Result.success(data=data)


@router.get("")
async def list_models(
    status: int | None = Query(None, ge=0, le=3),
    name: str | None = Query(None),
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(get_current_user),
    pagination: PaginationParams = Depends(),
) -> Result:
    """查询模型列表。"""
    query = ModelListQuery(status=status, name=name)
    data = await model_service.list_models(db, query, pagination)
    return Result.success(data=data)


@router.get("/{model_id}")
async def get_model(
    model_id: int,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取模型详情。"""
    data = await model_service.get_model(db, model_id)
    return Result.success(data=data)


@router.put("/{model_id}/activate")
async def activate_model(
    model_id: int,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(require_role("admin")),
) -> Result:
    """激活模型。"""
    data = await model_service.activate_model(db, model_id)
    return Result.success(data=data, message="模型已激活")


@router.put("/{model_id}/archive")
async def archive_model(
    model_id: int,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(require_role("admin")),
) -> Result:
    """归档模型。"""
    data = await model_service.archive_model(db, model_id)
    return Result.success(data=data, message="模型已归档")


@router.get("/{model_id}/validation-status")
async def get_validation_status(
    model_id: int,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """查询模型校验状态。"""
    data = await model_service.get_validation_status(db, model_id)
    return Result.success(data=data)


@router.post("/{model_id}/review")
async def review_model(
    model_id: int,
    body: ModelReviewRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(require_role("admin")),
) -> Result:
    """管理员审核模型。"""
    data = await model_service.review_model(
        db, model_id, current_user["user_id"],
        body.review_status, body.review_message,
    )
    return Result.success(data=data, message="审核完成")


@router.get("/{model_id}/download")
async def download_model(
    model_id: int,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取模型下载链接并增加下载计数。"""
    data = await model_service.get_download_info(db, model_id)
    await model_service.increment_download_count(db, model_id)
    return Result.success(data=data)
