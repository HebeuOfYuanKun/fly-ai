from __future__ import annotations

import asyncio
import datetime
import logging
from typing import Any

import cv2
import numpy as np
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.alert.models import AlertRecord
from app.common.error_codes import ErrorCode
from app.common.exceptions import BusinessException
from app.core.database import async_session_factory
from app.core.minio_client import get_presigned_url, upload_file
from app.detection.model_manager import model_manager
from app.detection.schemas import DetectionStatusResponse
from app.detection.stream_processor import (
    get_processor,
    start_processor,
    stop_processor,
)
from app.detection.yolo_engine import Detection

logger = logging.getLogger(__name__)


async def start_detection(
    db: AsyncSession,
    session_id: str,
    device_id: str | None = None,
    template_id: str | None = None,
    model_id: str | None = None,
) -> DetectionStatusResponse:
    """启动 AI 检测任务：加载模板目标、启动流处理管道。"""
    if get_processor(session_id) is not None:
        raise BusinessException(ErrorCode.DETECTION_IN_PROGRESS)

    alert_targets: set[str] = set()
    if template_id:
        alert_targets = await _load_template_targets(db, int(template_id))

    if model_id and not model_manager.is_ready:
        logger.info("模型 %s 需要加载，跳过自动加载（由模型管理模块负责）", model_id)

    from app.stream.service import _active_sessions
    session_info = _active_sessions.get(session_id)
    if session_info is None:
        raise BusinessException(ErrorCode.STREAM_NOT_FOUND, "视频流会话不存在")

    source_url = session_info.get("source_url", "")

    def on_alert_sync(frame: np.ndarray, detections: list[Detection]) -> None:
        """预警回调：截图上传 + 持久化 + WebSocket 推送（在事件循环中调度）。"""
        try:
            loop = asyncio.get_event_loop()
            if loop.is_running():
                asyncio.ensure_future(
                    _handle_alert(frame, detections, device_id, session_id)
                )
        except RuntimeError:
            logger.warning("无法获取事件循环，跳过预警处理")

    processor = start_processor(
        session_id=session_id,
        source_url=source_url,
        output_url="",
        alert_targets=alert_targets,
        on_alert=on_alert_sync,
    )
    asyncio.ensure_future(processor.start())

    return DetectionStatusResponse(
        session_id=session_id,
        status="running",
        model_id=model_manager.current_model_id,
    )


async def stop_detection(session_id: str) -> None:
    """停止 AI 检测任务。"""
    proc = get_processor(session_id)
    if proc is None:
        raise BusinessException(ErrorCode.DETECTION_TASK_NOT_FOUND)
    stop_processor(session_id)


async def get_detection_status(session_id: str) -> DetectionStatusResponse:
    """获取检测任务运行状态。"""
    proc = get_processor(session_id)
    status = "running" if proc and proc.is_running else "stopped"
    return DetectionStatusResponse(
        session_id=session_id,
        status=status,
        model_id=model_manager.current_model_id,
    )


async def mark_false_alarm(db: AsyncSession, alert_id: str, user_id: int) -> None:
    """标记预警为误报。"""
    stmt = select(AlertRecord).where(AlertRecord.id == int(alert_id))
    result = await db.execute(stmt)
    record = result.scalar_one_or_none()
    if record is None:
        raise BusinessException(ErrorCode.ALERT_NOT_FOUND)

    record.is_false_alarm = 1
    record.false_alarm_by = user_id
    await db.flush()


async def _load_template_targets(db: AsyncSession, template_id: int) -> set[str]:
    """从数据库加载模板的预警目标类别列表。"""
    from sqlalchemy import text

    stmt = text(
        "SELECT target_label FROM template_target "
        "WHERE template_id = :tid AND is_alert_target = 1"
    )
    result = await db.execute(stmt, {"tid": template_id})
    rows = result.fetchall()
    return {row[0] for row in rows}


async def _handle_alert(
    frame: np.ndarray,
    detections: list[Detection],
    device_id: str | None,
    session_id: str,
) -> None:
    """处理预警事件：截图上传 MinIO → 写入数据库 → WebSocket 广播。"""
    from app.detection.router import alert_ws_manager

    timestamp = datetime.datetime.now().strftime("%Y%m%d_%H%M%S_%f")
    object_name = f"alerts/{session_id}_{timestamp}.jpg"

    _, buf = cv2.imencode(".jpg", frame)
    image_bytes = buf.tobytes()
    upload_file(object_name, image_bytes, content_type="image/jpeg")
    snapshot_url = get_presigned_url(object_name, expires=7200)

    async with async_session_factory() as db:
        try:
            for det in detections:
                record = AlertRecord(
                    device_id=int(device_id) if device_id else 0,
                    alert_type=det.class_name,
                    alert_level=1,
                    confidence=det.confidence,
                    snapshot_url=object_name,
                    alert_time=datetime.datetime.now(tz=datetime.timezone.utc),
                )
                db.add(record)
            await db.commit()
        except Exception:
            await db.rollback()
            logger.exception("保存预警记录失败")

    for det in detections:
        await alert_ws_manager.broadcast({
            "type": "alert",
            "session_id": session_id,
            "device_id": device_id,
            "alert_type": det.class_name,
            "confidence": det.confidence,
            "bbox": list(det.bbox),
            "snapshot_url": snapshot_url,
            "alert_time": datetime.datetime.now(tz=datetime.timezone.utc).isoformat(),
        })
