from __future__ import annotations

from typing import Any

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.deps import get_current_user, get_db
from app.common.pagination import PaginationParams
from app.common.response import Result
from app.mission import service as mission_service
from app.mission.schemas import MissionCreateRequest, MissionListQuery

router = APIRouter()


@router.post("")
async def create_mission(
    body: MissionCreateRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """创建飞行任务。"""
    data = await mission_service.create_mission(db, current_user["user_id"], body)
    return Result.success(data=data)


@router.get("")
async def list_missions(
    device_id: str | None = Query(None),
    status: int | None = Query(None, ge=0, le=3),
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
    pagination: PaginationParams = Depends(),
) -> Result:
    """查询飞行任务列表。"""
    query = MissionListQuery(device_id=device_id, status=status)
    data = await mission_service.list_missions(
        db, current_user["user_id"], query, pagination
    )
    return Result.success(data=data)


@router.get("/{mission_id}")
async def get_mission(
    mission_id: int,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取飞行任务详情。"""
    data = await mission_service.get_mission(db, mission_id, current_user["user_id"])
    return Result.success(data=data)


@router.put("/{mission_id}/start")
async def start_mission(
    mission_id: int,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """开始飞行任务。"""
    data = await mission_service.start_mission(
        db, mission_id, current_user["user_id"]
    )
    return Result.success(data=data)


@router.put("/{mission_id}/complete")
async def complete_mission(
    mission_id: int,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """完成飞行任务。"""
    data = await mission_service.complete_mission(
        db, mission_id, current_user["user_id"]
    )
    return Result.success(data=data)
