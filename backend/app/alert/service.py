from __future__ import annotations

import csv
import io
import logging
from datetime import datetime, timedelta, timezone
from typing import Any

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.alert.models import AlertRecord
from app.alert.schemas import (
    AlertBatchItem,
    AlertBatchResponse,
    AlertDetailResponse,
    AlertExportQuery,
    AlertListQuery,
    AlertListRecordResponse,
    AlertRecordResponse,
    AlertStatsResponse,
)
from app.common.error_codes import ErrorCode
from app.common.exceptions import BusinessException
from app.common.pagination import PaginationParams, paginate
from app.common.response import PageResult
from app.core.minio_client import get_presigned_url, upload_file
from app.device.models import Device

logger = logging.getLogger(__name__)

LEVEL_LABELS = {1: "普通", 2: "重要", 3: "紧急"}


def _user_device_subq(user_id: int):
    """当前用户设备 ID 子查询。"""
    return select(Device.id).where(
        Device.user_id == user_id,
        Device.deleted == 0,
    )


def _add_query_filters(stmt, query: AlertListQuery | AlertExportQuery):
    """添加可选的查询过滤条件。"""
    if hasattr(query, "device_id") and query.device_id is not None:
        stmt = stmt.where(AlertRecord.device_id == int(query.device_id))
    if hasattr(query, "alert_type") and query.alert_type is not None:
        stmt = stmt.where(AlertRecord.alert_type == query.alert_type)
    if hasattr(query, "alert_level") and query.alert_level is not None:
        stmt = stmt.where(AlertRecord.alert_level == query.alert_level)
    if hasattr(query, "start_time") and query.start_time is not None:
        stmt = stmt.where(AlertRecord.alert_time >= query.start_time)
    if hasattr(query, "end_time") and query.end_time is not None:
        stmt = stmt.where(AlertRecord.alert_time <= query.end_time)
    return stmt


def _record_to_response(
    record: AlertRecord,
    device_name: str | None = None,
) -> AlertListRecordResponse:
    """将 AlertRecord 转为 AlertListRecordResponse。"""
    return AlertListRecordResponse(
        id=str(record.id),
        mission_id=str(record.mission_id) if record.mission_id else None,
        device_id=str(record.device_id),
        device_name=device_name,
        alert_type=record.alert_type,
        alert_level=record.alert_level,
        confidence=float(record.confidence),
        latitude=float(record.latitude) if record.latitude else None,
        longitude=float(record.longitude) if record.longitude else None,
        altitude=float(record.altitude) if record.altitude else None,
        snapshot_url=record.snapshot_url,
        video_clip_url=record.video_clip_url,
        is_false_alarm=bool(record.is_false_alarm),
        synced=bool(record.synced),
        alert_time=record.alert_time,
        created_at=record.created_at,
    )


async def batch_create_alerts(
    alerts: list[AlertBatchItem],
    db: AsyncSession,
) -> AlertBatchResponse:
    """批量创建预警记录。

    Args:
        alerts: 预警数据列表。
        db: 异步数据库会话。

    Returns:
        包含成功/失败计数和已创建 ID 的响应。
    """
    created_ids: list[str] = []
    failed_count = 0
    for item in alerts:
        try:
            record = AlertRecord(
                device_id=item.device_id,
                mission_id=item.mission_id,
                alert_type=item.alert_type,
                alert_level=item.alert_level,
                confidence=item.confidence,
                latitude=item.latitude,
                longitude=item.longitude,
                altitude=item.altitude,
                alert_time=item.alert_time,
                synced=1,
            )
            db.add(record)
            await db.flush()
            created_ids.append(str(record.id))
        except Exception:
            failed_count += 1
            logger.exception("创建预警记录失败: device_id=%s", item.device_id)

    return AlertBatchResponse(
        success_count=len(created_ids),
        failed_count=failed_count,
        created_ids=created_ids,
    )


async def update_alert_media(
    db: AsyncSession,
    alert_id: int,
    field: str,
    object_name: str,
) -> None:
    """更新预警记录的媒体文件路径。

    Args:
        db: 异步数据库会话。
        alert_id: 预警记录 ID。
        field: 更新字段名（snapshot_url 或 video_clip_url）。
        object_name: MinIO 中的对象路径。
    """
    stmt = select(AlertRecord).where(AlertRecord.id == alert_id)
    result = await db.execute(stmt)
    record = result.scalar_one_or_none()
    if record is None:
        raise BusinessException(ErrorCode.ALERT_NOT_FOUND)

    if field == "snapshot_url":
        record.snapshot_url = object_name
    elif field == "video_clip_url":
        record.video_clip_url = object_name
    await db.flush()


async def list_alerts(
    db: AsyncSession,
    user_id: int,
    query: AlertListQuery,
    pagination: PaginationParams,
) -> PageResult:
    """分页查询预警列表，支持设备、类型、等级、时间范围筛选。"""
    device_subq = _user_device_subq(user_id)
    stmt = (
        select(AlertRecord, Device.name)
        .join(Device, AlertRecord.device_id == Device.id, isouter=True)
        .where(AlertRecord.device_id.in_(device_subq))
    )
    stmt = _add_query_filters(stmt, query)
    stmt = stmt.order_by(AlertRecord.alert_time.desc())
    page_result = await paginate(db, stmt, pagination)
    page_result.records = [
        _record_to_response(r, dname)
        for r, dname in page_result.records
    ]
    return page_result


async def get_alert_detail(
    db: AsyncSession,
    user_id: int,
    alert_id: str,
) -> AlertDetailResponse:
    """获取单条预警详情，为截图和视频生成预签名 URL。"""
    device_subq = _user_device_subq(user_id)
    stmt = select(AlertRecord).where(
        AlertRecord.id == int(alert_id),
        AlertRecord.device_id.in_(device_subq),
    )
    result = await db.execute(stmt)
    record = result.scalar_one_or_none()
    if record is None:
        raise BusinessException(ErrorCode.ALERT_NOT_FOUND)

    device_stmt = select(Device.name).where(Device.id == record.device_id)
    device_result = await db.execute(device_stmt)
    device_name = device_result.scalar_one_or_none()

    snapshot_url = None
    if record.snapshot_url:
        try:
            snapshot_url = get_presigned_url(record.snapshot_url, expires=3600)
        except Exception as e:
            logger.warning("生成截图预签名 URL 失败: %s", e)

    video_clip_url = None
    if record.video_clip_url:
        try:
            video_clip_url = get_presigned_url(record.video_clip_url, expires=3600)
        except Exception as e:
            logger.warning("生成视频预签名 URL 失败: %s", e)

    return AlertDetailResponse(
        id=str(record.id),
        mission_id=str(record.mission_id) if record.mission_id else None,
        device_id=str(record.device_id),
        device_name=device_name,
        alert_type=record.alert_type,
        alert_level=record.alert_level,
        confidence=float(record.confidence),
        latitude=float(record.latitude) if record.latitude else None,
        longitude=float(record.longitude) if record.longitude else None,
        altitude=float(record.altitude) if record.altitude else None,
        snapshot_url=snapshot_url,
        video_clip_url=video_clip_url,
        is_false_alarm=bool(record.is_false_alarm),
        false_alarm_by=str(record.false_alarm_by) if record.false_alarm_by else None,
        alert_time=record.alert_time,
        created_at=record.created_at,
    )


async def export_alerts(
    db: AsyncSession,
    user_id: int,
    query: AlertExportQuery,
) -> list[AlertRecord]:
    """查询符合条件的所有预警记录，用于 CSV 导出。"""
    device_subq = _user_device_subq(user_id)
    stmt = select(AlertRecord).where(AlertRecord.device_id.in_(device_subq))
    stmt = _add_query_filters(stmt, query)
    stmt = stmt.order_by(AlertRecord.alert_time.desc())
    result = await db.execute(stmt)
    return list(result.scalars().all())


def _alerts_to_csv_stream(records: list[AlertRecord]) -> io.BytesIO:
    """将预警记录转为 CSV 字节流（UTF-8 BOM，便于 Excel 识别）。"""
    output = io.StringIO(newline="")
    writer = csv.writer(output)
    writer.writerow([
        "ID", "任务ID", "设备ID", "预警类型", "预警等级", "置信度",
        "纬度", "经度", "高度", "是否误报", "预警时间", "创建时间",
    ])
    for r in records:
        writer.writerow([
            r.id,
            r.mission_id or "",
            r.device_id,
            r.alert_type,
            LEVEL_LABELS.get(r.alert_level, str(r.alert_level)),
            float(r.confidence),
            float(r.latitude) if r.latitude else "",
            float(r.longitude) if r.longitude else "",
            float(r.altitude) if r.altitude else "",
            "是" if r.is_false_alarm else "否",
            r.alert_time.isoformat() if r.alert_time else "",
            r.created_at.isoformat() if r.created_at else "",
        ])
    output.seek(0)
    content = output.getvalue().encode("utf-8-sig")
    return io.BytesIO(content)


async def get_alert_statistics(
    db: AsyncSession,
    user_id: int,
    query: AlertListQuery,
) -> AlertStatsResponse:
    """获取预警统计：总数、按类型、按等级、按日期（近 30 天）。"""
    device_subq = _user_device_subq(user_id)
    base_stmt = select(AlertRecord).where(AlertRecord.device_id.in_(device_subq))
    base_stmt = _add_query_filters(base_stmt, query)

    total_result = await db.execute(
        select(func.count()).select_from(base_stmt.subquery())
    )
    total = total_result.scalar_one() or 0

    type_stmt = (
        select(AlertRecord.alert_type, func.count(AlertRecord.id))
        .where(AlertRecord.device_id.in_(device_subq))
    )
    type_stmt = _add_query_filters(type_stmt, query)
    type_stmt = type_stmt.group_by(AlertRecord.alert_type)
    type_result = await db.execute(type_stmt)
    by_type = {row[0]: row[1] for row in type_result.fetchall()}

    level_stmt = (
        select(AlertRecord.alert_level, func.count(AlertRecord.id))
        .where(AlertRecord.device_id.in_(device_subq))
    )
    level_stmt = _add_query_filters(level_stmt, query)
    level_stmt = level_stmt.group_by(AlertRecord.alert_level)
    level_result = await db.execute(level_stmt)
    by_level = {LEVEL_LABELS.get(row[0], str(row[0])): row[1] for row in level_result.fetchall()}

    cutoff = datetime.now(timezone.utc) - timedelta(days=30)
    date_stmt = (
        select(
            func.date(AlertRecord.alert_time).label("d"),
            func.count(AlertRecord.id).label("c"),
        )
        .where(AlertRecord.device_id.in_(device_subq))
        .where(AlertRecord.alert_time >= cutoff)
    )
    date_stmt = _add_query_filters(date_stmt, query)
    date_stmt = date_stmt.group_by(func.date(AlertRecord.alert_time))
    date_result = await db.execute(date_stmt)
    by_date = [
        {"date": str(row[0]), "count": row[1]}
        for row in date_result.fetchall()
    ]

    return AlertStatsResponse(
        total=total,
        by_type=by_type,
        by_level=by_level,
        by_date=by_date,
    )
