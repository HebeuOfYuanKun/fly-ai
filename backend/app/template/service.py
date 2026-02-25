from __future__ import annotations

import logging

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.error_codes import ErrorCode
from app.common.exceptions import BusinessException
from app.common.pagination import PaginationParams, paginate
from app.common.response import PageResult
from app.template.models import DetectionTemplate, TemplateAlertRule, TemplateTarget
from app.template.schemas import (
    AlertRuleCreateRequest,
    AlertRuleResponse,
    TargetCreateRequest,
    TargetResponse,
    TemplateCreateRequest,
    TemplateDetailResponse,
    TemplateListResponse,
    TemplateUpdateRequest,
)

logger = logging.getLogger(__name__)


def _to_target_response(t: TemplateTarget) -> TargetResponse:
    """将 TemplateTarget ORM 对象转换为响应。"""
    return TargetResponse(
        id=str(t.id),
        template_id=str(t.template_id),
        target_label=t.target_label,
        confidence_threshold=float(t.confidence_threshold),
        is_alert_target=t.is_alert_target,
        created_at=t.created_at,
    )


def _to_rule_response(r: TemplateAlertRule) -> AlertRuleResponse:
    """将 TemplateAlertRule ORM 对象转换为响应。"""
    return AlertRuleResponse(
        id=str(r.id),
        template_id=str(r.template_id),
        rule_name=r.rule_name,
        rule_condition=r.rule_condition,
        alert_level=r.alert_level,
        created_at=r.created_at,
    )


def _to_list_response(tpl: DetectionTemplate) -> TemplateListResponse:
    """将 DetectionTemplate ORM 对象转换为列表响应。"""
    return TemplateListResponse(
        id=str(tpl.id),
        name=tpl.name,
        description=tpl.description,
        version=tpl.version,
        status=tpl.status,
        created_at=tpl.created_at,
    )


async def _get_template_or_raise(
    db: AsyncSession, template_id: int
) -> DetectionTemplate:
    """获取模板，不存在或已删除时抛出异常。"""
    stmt = select(DetectionTemplate).where(
        DetectionTemplate.id == template_id,
        DetectionTemplate.deleted == 0,
    )
    result = await db.execute(stmt)
    tpl = result.scalar_one_or_none()
    if tpl is None:
        raise BusinessException(ErrorCode.TEMPLATE_NOT_FOUND)
    return tpl


async def create_template(
    db: AsyncSession,
    user_id: int,
    data: TemplateCreateRequest,
) -> TemplateDetailResponse:
    """创建检测模板。"""
    tpl = DetectionTemplate(
        name=data.name,
        description=data.description,
        created_by=user_id,
    )
    db.add(tpl)
    await db.flush()
    return TemplateDetailResponse(
        id=str(tpl.id),
        name=tpl.name,
        description=tpl.description,
        version=tpl.version,
        status=tpl.status,
        targets=[],
        alert_rules=[],
        created_at=tpl.created_at,
    )


async def get_template(
    db: AsyncSession, template_id: int
) -> TemplateDetailResponse:
    """获取模板详情，含识别目标和预警规则。"""
    tpl = await _get_template_or_raise(db, template_id)

    target_stmt = select(TemplateTarget).where(
        TemplateTarget.template_id == template_id
    )
    targets = (await db.execute(target_stmt)).scalars().all()

    rule_stmt = select(TemplateAlertRule).where(
        TemplateAlertRule.template_id == template_id
    )
    rules = (await db.execute(rule_stmt)).scalars().all()

    return TemplateDetailResponse(
        id=str(tpl.id),
        name=tpl.name,
        description=tpl.description,
        version=tpl.version,
        status=tpl.status,
        targets=[_to_target_response(t) for t in targets],
        alert_rules=[_to_rule_response(r) for r in rules],
        created_at=tpl.created_at,
    )


async def list_templates(
    db: AsyncSession,
    pagination: PaginationParams,
    status: int | None = None,
) -> PageResult:
    """分页查询模板列表。"""
    stmt = select(DetectionTemplate).where(DetectionTemplate.deleted == 0)
    if status is not None:
        stmt = stmt.where(DetectionTemplate.status == status)
    stmt = stmt.order_by(DetectionTemplate.created_at.desc())

    page_result = await paginate(db, stmt, pagination)
    page_result.records = [_to_list_response(t) for t in page_result.records]
    return page_result


async def update_template(
    db: AsyncSession,
    template_id: int,
    data: TemplateUpdateRequest,
) -> TemplateDetailResponse:
    """更新模板，使用乐观锁校验版本号。"""
    tpl = await _get_template_or_raise(db, template_id)

    if tpl.version != data.version:
        raise BusinessException(ErrorCode.TEMPLATE_VERSION_CONFLICT)

    if data.name is not None:
        tpl.name = data.name
    if data.description is not None:
        tpl.description = data.description
    tpl.version += 1

    await db.flush()
    return await get_template(db, template_id)


async def delete_template(db: AsyncSession, template_id: int) -> None:
    """软删除模板。"""
    tpl = await _get_template_or_raise(db, template_id)
    tpl.deleted = 1
    await db.flush()


async def add_target(
    db: AsyncSession,
    template_id: int,
    data: TargetCreateRequest,
) -> TargetResponse:
    """添加识别目标到模板。"""
    await _get_template_or_raise(db, template_id)
    target = TemplateTarget(
        template_id=template_id,
        target_label=data.target_label,
        confidence_threshold=data.confidence_threshold,
        is_alert_target=data.is_alert_target,
    )
    db.add(target)
    await db.flush()
    return _to_target_response(target)


async def remove_target(db: AsyncSession, target_id: int) -> None:
    """删除识别目标。"""
    stmt = select(TemplateTarget).where(TemplateTarget.id == target_id)
    result = await db.execute(stmt)
    target = result.scalar_one_or_none()
    if target is None:
        raise BusinessException(ErrorCode.TEMPLATE_NOT_FOUND)
    await db.delete(target)
    await db.flush()


async def add_alert_rule(
    db: AsyncSession,
    template_id: int,
    data: AlertRuleCreateRequest,
) -> AlertRuleResponse:
    """添加预警规则到模板。"""
    await _get_template_or_raise(db, template_id)
    rule = TemplateAlertRule(
        template_id=template_id,
        rule_name=data.rule_name,
        rule_condition=data.rule_condition,
        alert_level=data.alert_level,
    )
    db.add(rule)
    await db.flush()
    return _to_rule_response(rule)


async def remove_alert_rule(db: AsyncSession, rule_id: int) -> None:
    """删除预警规则。"""
    stmt = select(TemplateAlertRule).where(TemplateAlertRule.id == rule_id)
    result = await db.execute(stmt)
    rule = result.scalar_one_or_none()
    if rule is None:
        raise BusinessException(ErrorCode.TEMPLATE_NOT_FOUND)
    await db.delete(rule)
    await db.flush()
