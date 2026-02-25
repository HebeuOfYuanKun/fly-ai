from __future__ import annotations

import datetime
import html
import json
import logging
from collections import defaultdict
from typing import Any

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.alert.models import AlertRecord
from app.common.error_codes import ErrorCode
from app.common.exceptions import BusinessException
from app.common.pagination import PaginationParams, paginate
from app.common.response import PageResult
from app.core.minio_client import get_presigned_url, upload_file
from app.device.models import Device
from app.mission.models import FlightMission
from app.report.models import FlightReport
from app.report.schemas import ReportResponse

logger = logging.getLogger(__name__)

LEVEL_LABELS = {1: "普通", 2: "重要", 3: "紧急"}


def _user_device_ids_subq(user_id: int):
    """当前用户设备 ID 子查询。"""
    return select(Device.id).where(
        Device.user_id == user_id,
        Device.deleted == 0,
    )


def _build_html_report(
    device_name: str,
    summary: dict[str, Any],
    stats: dict[str, Any],
) -> str:
    """根据汇总和统计信息生成 HTML 报告内容。"""
    start_time = summary.get("start_time", "-")
    end_time = summary.get("end_time", "-")
    flight_duration = summary.get("flight_duration")
    duration_str = f"{flight_duration} 秒" if flight_duration is not None else "-"
    route_data = summary.get("route_data")
    route_str = json.dumps(route_data, ensure_ascii=False, indent=2) if route_data else "-"

    total_detections = stats.get("total_detections", 0)
    total_alerts = stats.get("total_alerts", 0)
    alert_by_type = stats.get("alert_by_type", {})
    alert_by_level = stats.get("alert_by_level", {})

    by_type_rows = "".join(
        f"<tr><td>{html.escape(k)}</td><td>{v}</td></tr>"
        for k, v in alert_by_type.items()
    )
    by_level_rows = "".join(
        f"<tr><td>{html.escape(LEVEL_LABELS.get(int(k), k))}</td><td>{v}</td></tr>"
        for k, v in alert_by_level.items()
    )

    html_content = f"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <title>飞行报告 - {html.escape(device_name)}</title>
  <style>
    body {{ font-family: "Microsoft YaHei", sans-serif; margin: 24px; }}
    h1 {{ color: #333; border-bottom: 2px solid #409eff; padding-bottom: 8px; }}
    table {{ border-collapse: collapse; width: 100%; margin: 16px 0; }}
    th, td {{ border: 1px solid #ddd; padding: 8px 12px; text-align: left; }}
    th {{ background: #f5f7fa; }}
    .section {{ margin: 24px 0; }}
    .label {{ font-weight: bold; color: #606266; }}
  </style>
</head>
<body>
  <h1>飞行报告</h1>
  <div class="section">
    <h2>任务概要</h2>
    <p><span class="label">设备名称：</span>{html.escape(device_name)}</p>
    <p><span class="label">开始时间：</span>{start_time}</p>
    <p><span class="label">结束时间：</span>{end_time}</p>
    <p><span class="label">飞行时长：</span>{duration_str}</p>
    <p><span class="label">航线数据：</span></p>
    <pre>{html.escape(route_str)}</pre>
  </div>
  <div class="section">
    <h2>检测统计</h2>
    <p><span class="label">总检测数：</span>{total_detections}</p>
    <p><span class="label">总预警数：</span>{total_alerts}</p>
    <h3>按类型分布</h3>
    <table>
      <tr><th>预警类型</th><th>数量</th></tr>
      {by_type_rows or "<tr><td colspan='2'>无</td></tr>"}
    </table>
    <h3>按等级分布</h3>
    <table>
      <tr><th>预警等级</th><th>数量</th></tr>
      {by_level_rows or "<tr><td colspan='2'>无</td></tr>"}
    </table>
  </div>
  <p style="color:#909399;font-size:12px;margin-top:32px;">
    报告生成时间：{datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S")} UTC
  </p>
</body>
</html>"""
    return html_content


def _to_response(
    report: FlightReport,
    report_download_url: str | None = None,
) -> ReportResponse:
    """将 FlightReport ORM 对象转换为 ReportResponse。"""
    return ReportResponse(
        id=str(report.id),
        mission_id=str(report.mission_id),
        title=report.title,
        summary_json=report.summary_json,
        detection_stats_json=report.detection_stats_json,
        report_file_url=report.report_file_url,
        report_download_url=report_download_url,
        generated_by=str(report.generated_by),
        created_at=report.created_at,
    )


async def generate_report(
    db: AsyncSession,
    mission_id: int,
    user_id: int,
) -> ReportResponse:
    """根据飞行任务生成飞行报告，聚合任务与预警数据，生成 HTML 并上传至 MinIO。"""
    device_subq = _user_device_ids_subq(user_id)
    mission_stmt = select(FlightMission, Device.name).join(
        Device, FlightMission.device_id == Device.id
    ).where(
        FlightMission.id == mission_id,
        FlightMission.device_id.in_(device_subq),
    )
    mission_result = await db.execute(mission_stmt)
    row = mission_result.one_or_none()
    if row is None:
        raise BusinessException(ErrorCode.MISSION_NOT_FOUND)

    mission, device_name = row
    device_name = device_name or "未知设备"

    alert_stmt = select(AlertRecord).where(
        AlertRecord.mission_id == mission_id,
    )
    alert_result = await db.execute(alert_stmt)
    alerts = list(alert_result.scalars().all())

    summary_json: dict[str, Any] = {
        "device_name": device_name,
        "flight_duration": mission.flight_duration,
        "start_time": mission.start_time.isoformat() if mission.start_time else None,
        "end_time": mission.end_time.isoformat() if mission.end_time else None,
        "route_data": mission.route_data,
    }

    alert_by_type: dict[str, int] = defaultdict(int)
    alert_by_level: dict[str, int] = defaultdict(int)
    for a in alerts:
        alert_by_type[a.alert_type] += 1
        alert_by_level[str(a.alert_level)] += 1

    detection_stats_json: dict[str, Any] = {
        "total_detections": mission.detection_count,
        "total_alerts": mission.alert_count,
        "alert_by_type": dict(alert_by_type),
        "alert_by_level": dict(alert_by_level),
    }

    html_content = _build_html_report(
        device_name,
        {
            **summary_json,
            "start_time": summary_json.get("start_time", "-"),
            "end_time": summary_json.get("end_time", "-"),
        },
        detection_stats_json,
    )

    object_name = f"reports/{mission_id}_{datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%d%H%M%S')}.html"
    try:
        upload_file(
            object_name=object_name,
            data=html_content.encode("utf-8"),
            content_type="text/html; charset=utf-8",
        )
    except Exception as e:
        logger.exception("上传报告文件到 MinIO 失败: %s", e)
        raise BusinessException(ErrorCode.REPORT_GENERATE_FAILED, "报告文件上传失败")

    title = f"飞行报告 - {device_name} - {mission.start_time.strftime('%Y-%m-%d %H:%M') if mission.start_time else 'N/A'}"
    existing_stmt = select(FlightReport).where(FlightReport.mission_id == mission_id)
    existing_result = await db.execute(existing_stmt)
    existing = existing_result.scalar_one_or_none()
    if existing:
        existing.title = title
        existing.summary_json = summary_json
        existing.detection_stats_json = detection_stats_json
        existing.report_file_url = object_name
        existing.generated_by = user_id
        report = existing
    else:
        report = FlightReport(
            mission_id=mission_id,
            title=title,
            summary_json=summary_json,
            detection_stats_json=detection_stats_json,
            report_file_url=object_name,
            generated_by=user_id,
        )
        db.add(report)
    await db.flush()

    try:
        download_url = get_presigned_url(object_name, expires=3600)
    except Exception as e:
        logger.warning("生成报告预签名 URL 失败: %s", e)
        download_url = None

    return _to_response(report, report_download_url=download_url)


async def get_report(db: AsyncSession, report_id: int, user_id: int) -> ReportResponse:
    """获取飞行报告详情，包含 PDF/HTML 预签名下载 URL。"""
    stmt = select(FlightReport).where(FlightReport.id == report_id)
    result = await db.execute(stmt)
    report = result.scalar_one_or_none()
    if report is None:
        raise BusinessException(ErrorCode.REPORT_NOT_FOUND)

    device_subq = _user_device_ids_subq(user_id)
    mission_stmt = select(FlightMission.device_id).where(
        FlightMission.id == report.mission_id,
        FlightMission.device_id.in_(device_subq),
    )
    mission_result = await db.execute(mission_stmt)
    if mission_result.scalar_one_or_none() is None:
        raise BusinessException(ErrorCode.REPORT_NOT_FOUND)

    download_url = None
    if report.report_file_url:
        try:
            download_url = get_presigned_url(report.report_file_url, expires=3600)
        except Exception as e:
            logger.warning("生成报告预签名 URL 失败: %s", e)

    return _to_response(report, report_download_url=download_url)


async def list_reports(
    db: AsyncSession,
    user_id: int,
    mission_id: str | None,
    pagination: PaginationParams,
) -> PageResult:
    """分页查询飞行报告列表，仅返回当前用户任务关联的报告。"""
    device_subq = _user_device_ids_subq(user_id)
    mission_ids_subq = select(FlightMission.id).where(
        FlightMission.device_id.in_(device_subq),
    )
    stmt = select(FlightReport).where(
        FlightReport.mission_id.in_(mission_ids_subq),
    )
    if mission_id is not None:
        stmt = stmt.where(FlightReport.mission_id == int(mission_id))

    stmt = stmt.order_by(FlightReport.created_at.desc())
    page_result = await paginate(db, stmt, pagination)
    records = []
    for r in page_result.records:
        download_url = None
        if r.report_file_url:
            try:
                download_url = get_presigned_url(r.report_file_url, expires=3600)
            except Exception:
                pass
        records.append(_to_response(r, report_download_url=download_url))
    page_result.records = records
    return page_result


async def download_report(db: AsyncSession, report_id: int, user_id: int) -> str:
    """获取报告文件预签名下载 URL。"""
    stmt = select(FlightReport).where(FlightReport.id == report_id)
    result = await db.execute(stmt)
    report = result.scalar_one_or_none()
    if report is None:
        raise BusinessException(ErrorCode.REPORT_NOT_FOUND)

    device_subq = _user_device_ids_subq(user_id)
    mission_stmt = select(FlightMission.device_id).where(
        FlightMission.id == report.mission_id,
        FlightMission.device_id.in_(device_subq),
    )
    mission_result = await db.execute(mission_stmt)
    if mission_result.scalar_one_or_none() is None:
        raise BusinessException(ErrorCode.REPORT_NOT_FOUND)

    if not report.report_file_url:
        raise BusinessException(ErrorCode.REPORT_GENERATE_FAILED, "报告文件不存在")

    return get_presigned_url(report.report_file_url, expires=3600)
