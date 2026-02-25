from __future__ import annotations

from typing import Any

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.deps import get_current_user, get_db, require_role
from app.common.pagination import PaginationParams
from app.common.response import Result
from app.template import service as template_service
from app.template.schemas import (
    AlertRuleCreateRequest,
    TargetCreateRequest,
    TemplateCreateRequest,
    TemplateUpdateRequest,
)

router = APIRouter()


@router.post("")
async def create_template(
    body: TemplateCreateRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(require_role("admin")),
) -> Result:
    """创建检测模板。"""
    data = await template_service.create_template(db, current_user["user_id"], body)
    return Result.success(data=data)


@router.get("")
async def list_templates(
    status: int | None = Query(None, ge=0, le=1),
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(get_current_user),
    pagination: PaginationParams = Depends(),
) -> Result:
    """分页查询检测模板列表。"""
    data = await template_service.list_templates(db, pagination, status=status)
    return Result.success(data=data)


@router.get("/{template_id}")
async def get_template(
    template_id: int,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取检测模板详情。"""
    data = await template_service.get_template(db, template_id)
    return Result.success(data=data)


@router.put("/{template_id}")
async def update_template(
    template_id: int,
    body: TemplateUpdateRequest,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(require_role("admin")),
) -> Result:
    """更新检测模板（乐观锁）。"""
    data = await template_service.update_template(db, template_id, body)
    return Result.success(data=data)


@router.delete("/{template_id}")
async def delete_template(
    template_id: int,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(require_role("admin")),
) -> Result:
    """删除检测模板。"""
    await template_service.delete_template(db, template_id)
    return Result.success(message="模板已删除")


@router.post("/{template_id}/targets")
async def add_target(
    template_id: int,
    body: TargetCreateRequest,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(require_role("admin")),
) -> Result:
    """添加识别目标。"""
    data = await template_service.add_target(db, template_id, body)
    return Result.success(data=data)


@router.delete("/{template_id}/targets/{target_id}")
async def remove_target(
    template_id: int,
    target_id: int,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(require_role("admin")),
) -> Result:
    """删除识别目标。"""
    await template_service.remove_target(db, target_id)
    return Result.success(message="目标已删除")


@router.post("/{template_id}/alert-rules")
async def add_alert_rule(
    template_id: int,
    body: AlertRuleCreateRequest,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(require_role("admin")),
) -> Result:
    """添加预警规则。"""
    data = await template_service.add_alert_rule(db, template_id, body)
    return Result.success(data=data)


@router.delete("/{template_id}/alert-rules/{rule_id}")
async def remove_alert_rule(
    template_id: int,
    rule_id: int,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(require_role("admin")),
) -> Result:
    """删除预警规则。"""
    await template_service.remove_alert_rule(db, rule_id)
    return Result.success(message="规则已删除")
