from __future__ import annotations

from typing import Any

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.deps import get_current_user, get_db
from app.common.pagination import PaginationParams
from app.common.response import Result
from app.report import service as report_service
from app.report.schemas import GenerateReportRequest

router = APIRouter()


@router.post("/generate")
async def generate_report(
    body: GenerateReportRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """生成飞行报告。"""
    data = await report_service.generate_report(
        db, int(body.mission_id), current_user["user_id"]
    )
    return Result.success(data=data)


@router.get("")
async def list_reports(
    mission_id: str | None = Query(None),
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
    pagination: PaginationParams = Depends(),
) -> Result:
    """查询飞行报告列表。"""
    data = await report_service.list_reports(
        db, current_user["user_id"], mission_id, pagination
    )
    return Result.success(data=data)


@router.get("/{report_id}")
async def get_report(
    report_id: int,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取飞行报告详情。"""
    data = await report_service.get_report(
        db, report_id, current_user["user_id"]
    )
    return Result.success(data=data)


@router.get("/{report_id}/download")
async def download_report(
    report_id: int,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取报告文件下载 URL。"""
    url = await report_service.download_report(
        db, report_id, current_user["user_id"]
    )
    return Result.success(data={"url": url})
