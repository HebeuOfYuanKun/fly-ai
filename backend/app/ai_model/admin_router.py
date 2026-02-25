from __future__ import annotations

from typing import Any

from fastapi import APIRouter, Depends, Query
from pydantic import BaseModel, Field
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.deps import get_current_user, get_db
from app.common.exceptions import BusinessException
from app.common.error_codes import ErrorCode
from app.common.pagination import PaginationParams
from app.common.response import Result

router = APIRouter()


def _require_admin(current_user: dict[str, Any]) -> None:
    """校验管理员权限。"""
    if current_user.get("role") != 1:
        raise BusinessException(ErrorCode.AUTH_PERMISSION_DENIED)


class ModelReviewRequest(BaseModel):
    """模型审核请求。"""

    action: str = Field(..., pattern=r"^(approve|reject)$")
    reason: str | None = None


@router.get("/models")
async def list_models(
    status: str | None = Query(None),
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
    pagination: PaginationParams = Depends(),
) -> Result:
    """管理后台查询模型列表（占位实现）。

    AI 模型模块尚未完整实现，此处返回空列表作为占位。
    """
    _require_admin(current_user)

    return Result.success(data={
        "records": [],
        "total": 0,
        "page": pagination.page,
        "size": pagination.size,
    })


@router.put("/models/{model_id}/review")
async def review_model(
    model_id: int,
    body: ModelReviewRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """审核模型（通过/驳回），占位实现。"""
    _require_admin(current_user)

    return Result.success(message=f"模型已{('通过' if body.action == 'approve' else '驳回')}")
