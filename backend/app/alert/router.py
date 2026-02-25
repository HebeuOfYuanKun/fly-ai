from __future__ import annotations

import datetime
import logging
from typing import Any

from fastapi import APIRouter, Depends, Query
from fastapi.responses import StreamingResponse
from sqlalchemy.ext.asyncio import AsyncSession

from app.alert.models import AlertRecord
from app.alert.schemas import (
    AlertExportQuery,
    AlertListQuery,
    AlertSyncRequest,
)
from app.alert import service as alert_service
from app.common.deps import get_current_user, get_db
from app.common.pagination import PaginationParams
from app.common.response import Result

logger = logging.getLogger(__name__)
router = APIRouter()


@router.get("")
async def list_alerts(
    device_id: str | None = Query(None, description="设备 ID"),
    alert_type: str | None = Query(None, description="预警类型"),
    alert_level: int | None = Query(None, ge=1, le=3, description="预警等级"),
    start_time: datetime.datetime | None = Query(None, description="开始时间"),
    end_time: datetime.datetime | None = Query(None, description="结束时间"),
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
    pagination: PaginationParams = Depends(),
) -> Result:
    """分页查询预警列表。"""
    query = AlertListQuery(
        device_id=device_id,
        alert_type=alert_type,
        alert_level=alert_level,
        start_time=start_time,
        end_time=end_time,
    )
    data = await alert_service.list_alerts(
        db, current_user["user_id"], query, pagination
    )
    return Result.success(data=data)


@router.get("/statistics")
async def get_alert_statistics(
    device_id: str | None = Query(None),
    alert_type: str | None = Query(None),
    alert_level: int | None = Query(None, ge=1, le=3),
    start_time: datetime.datetime | None = Query(None),
    end_time: datetime.datetime | None = Query(None),
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取预警统计数据。"""
    query = AlertListQuery(
        device_id=device_id,
        alert_type=alert_type,
        alert_level=alert_level,
        start_time=start_time,
        end_time=end_time,
    )
    data = await alert_service.get_alert_statistics(
        db, current_user["user_id"], query
    )
    return Result.success(data=data)


@router.get("/export")
async def export_alerts(
    device_id: str | None = Query(None),
    alert_type: str | None = Query(None),
    start_time: datetime.datetime | None = Query(None),
    end_time: datetime.datetime | None = Query(None),
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> StreamingResponse:
    """导出预警记录为 CSV。"""
    query = AlertExportQuery(
        device_id=device_id,
        alert_type=alert_type,
        start_time=start_time,
        end_time=end_time,
    )
    records = await alert_service.export_alerts(db, current_user["user_id"], query)
    csv_io = alert_service._alerts_to_csv_stream(records)
    return StreamingResponse(
        iter([csv_io.getvalue()]),
        media_type="text/csv; charset=utf-8",
        headers={
            "Content-Disposition": "attachment; filename=alerts_export.csv"
        },
    )


@router.get("/{alert_id}")
async def get_alert_detail(
    alert_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取预警详情，含预签名媒体 URL。"""
    data = await alert_service.get_alert_detail(
        db, current_user["user_id"], alert_id
    )
    return Result.success(data=data)


@router.post("/sync")
async def sync_alerts(
    body: AlertSyncRequest,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """批量同步客户端本地预警记录至服务端。"""
    synced_count = 0
    for item in body.alerts:
        record = AlertRecord(
            device_id=int(item.device_id),
            mission_id=int(item.mission_id) if item.mission_id else None,
            alert_type=item.alert_type,
            alert_level=item.alert_level,
            confidence=item.confidence,
            latitude=item.latitude,
            longitude=item.longitude,
            altitude=item.altitude,
            snapshot_url=item.snapshot_url,
            video_clip_url=item.video_clip_url,
            alert_time=item.alert_time,
            synced=1,
        )
        db.add(record)
        synced_count += 1
    await db.flush()
    return Result.success(data={"synced_count": synced_count})
