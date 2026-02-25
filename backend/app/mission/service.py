from __future__ import annotations

import datetime

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.error_codes import ErrorCode
from app.common.exceptions import BusinessException
from app.common.pagination import PaginationParams, paginate
from app.common.response import PageResult
from app.device.models import Device
from app.mission.models import FlightMission
from app.mission.schemas import (
    MissionCreateRequest,
    MissionListQuery,
    MissionResponse,
)


def _user_device_ids_subq(user_id: int):
    """当前用户设备 ID 子查询。"""
    return select(Device.id).where(
        Device.user_id == user_id,
        Device.deleted == 0,
    )


def _to_response(
    mission: FlightMission,
    device_name: str | None = None,
) -> MissionResponse:
    """将 FlightMission ORM 对象转换为 MissionResponse。"""
    return MissionResponse(
        id=str(mission.id),
        device_id=str(mission.device_id),
        device_name=device_name,
        template_id=str(mission.template_id) if mission.template_id else None,
        model_id=str(mission.model_id) if mission.model_id else None,
        operator_id=str(mission.operator_id),
        status=mission.status,
        start_time=mission.start_time,
        end_time=mission.end_time,
        flight_duration=mission.flight_duration,
        detection_count=mission.detection_count,
        alert_count=mission.alert_count,
        created_at=mission.created_at,
    )


async def create_mission(
    db: AsyncSession,
    operator_id: int,
    data: MissionCreateRequest,
) -> MissionResponse:
    """创建飞行任务记录。"""
    device_id = int(data.device_id)
    device_stmt = select(Device).where(
        Device.id == device_id,
        Device.user_id == operator_id,
        Device.deleted == 0,
    )
    result = await db.execute(device_stmt)
    device = result.scalar_one_or_none()
    if device is None:
        raise BusinessException(ErrorCode.DEVICE_NOT_FOUND)

    mission = FlightMission(
        device_id=device_id,
        template_id=int(data.template_id) if data.template_id else None,
        model_id=int(data.model_id) if data.model_id else None,
        operator_id=operator_id,
        status=0,
    )
    db.add(mission)
    await db.flush()
    return _to_response(mission, device_name=device.name)


async def start_mission(db: AsyncSession, mission_id: int, user_id: int) -> MissionResponse:
    """开始飞行任务，设置状态为进行中并记录开始时间。"""
    device_subq = _user_device_ids_subq(user_id)
    stmt = select(FlightMission).where(
        FlightMission.id == mission_id,
        FlightMission.device_id.in_(device_subq),
    )
    result = await db.execute(stmt)
    mission = result.scalar_one_or_none()
    if mission is None:
        raise BusinessException(ErrorCode.MISSION_NOT_FOUND)
    if mission.status != 0:
        raise BusinessException(
            ErrorCode.MISSION_STATUS_INVALID,
            "只有准备中的任务可以开始",
        )

    mission.status = 1
    mission.start_time = datetime.datetime.now(datetime.timezone.utc)
    await db.flush()
    return _to_response(mission)


async def complete_mission(db: AsyncSession, mission_id: int, user_id: int) -> MissionResponse:
    """完成飞行任务，设置状态为已完成并计算飞行时长。"""
    device_subq = _user_device_ids_subq(user_id)
    stmt = select(FlightMission).where(
        FlightMission.id == mission_id,
        FlightMission.device_id.in_(device_subq),
    )
    result = await db.execute(stmt)
    mission = result.scalar_one_or_none()
    if mission is None:
        raise BusinessException(ErrorCode.MISSION_NOT_FOUND)
    if mission.status != 1:
        raise BusinessException(
            ErrorCode.MISSION_STATUS_INVALID,
            "只有进行中的任务可以完成",
        )

    end_time = datetime.datetime.now(datetime.timezone.utc)
    mission.status = 2
    mission.end_time = end_time
    if mission.start_time:
        delta = end_time - mission.start_time
        mission.flight_duration = int(delta.total_seconds())
    await db.flush()
    return _to_response(mission)


async def list_missions(
    db: AsyncSession,
    user_id: int,
    query: MissionListQuery,
    pagination: PaginationParams,
) -> PageResult:
    """分页查询飞行任务列表，仅返回当前用户设备关联的任务。"""
    device_subq = _user_device_ids_subq(user_id)
    stmt = select(FlightMission).where(FlightMission.device_id.in_(device_subq))

    if query.device_id is not None:
        stmt = stmt.where(FlightMission.device_id == int(query.device_id))
    if query.status is not None:
        stmt = stmt.where(FlightMission.status == query.status)

    stmt = stmt.order_by(FlightMission.created_at.desc())
    page_result = await paginate(db, stmt, pagination)
    missions = page_result.records
    device_ids = list({m.device_id for m in missions})
    device_names: dict[int, str] = {}
    if device_ids:
        device_stmt = select(Device.id, Device.name).where(Device.id.in_(device_ids))
        device_result = await db.execute(device_stmt)
        device_names = {row[0]: row[1] for row in device_result.fetchall()}
    page_result.records = [
        _to_response(m, device_name=device_names.get(m.device_id)) for m in missions
    ]
    return page_result


async def get_mission(db: AsyncSession, mission_id: int, user_id: int) -> MissionResponse:
    """获取飞行任务详情，仅限当前用户设备关联的任务。"""
    device_subq = _user_device_ids_subq(user_id)
    stmt = select(FlightMission).where(
        FlightMission.id == mission_id,
        FlightMission.device_id.in_(device_subq),
    )
    result = await db.execute(stmt)
    mission = result.scalar_one_or_none()
    if mission is None:
        raise BusinessException(ErrorCode.MISSION_NOT_FOUND)
    device_stmt = select(Device.name).where(Device.id == mission.device_id)
    device_result = await db.execute(device_stmt)
    device_name = device_result.scalar_one_or_none()
    return _to_response(mission, device_name=device_name)
