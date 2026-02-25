from __future__ import annotations

import logging
from typing import Any

from fastapi import APIRouter, Depends, WebSocket, WebSocketDisconnect
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.deps import get_current_user, get_db
from app.common.response import Result
from app.detection import service as detection_service
from app.detection.schemas import (
    FeedbackRequest,
    StartDetectionRequest,
    StopDetectionRequest,
)

logger = logging.getLogger(__name__)
router = APIRouter()


class AlertConnectionManager:
    """WebSocket 连接管理器，管理预警事件广播。"""

    def __init__(self) -> None:
        self._connections: list[WebSocket] = []

    async def connect(self, ws: WebSocket) -> None:
        """接受并注册客户端 WebSocket 连接。"""
        await ws.accept()
        self._connections.append(ws)

    def disconnect(self, ws: WebSocket) -> None:
        """注销客户端 WebSocket 连接。"""
        if ws in self._connections:
            self._connections.remove(ws)

    async def broadcast(self, data: dict) -> None:
        """向所有已连接客户端广播预警数据。"""
        for conn in list(self._connections):
            try:
                await conn.send_json(data)
            except Exception:
                self._connections.remove(conn)


alert_ws_manager = AlertConnectionManager()


@router.post("/start")
async def start_detection(
    body: StartDetectionRequest,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """启动 AI 检测任务。"""
    data = await detection_service.start_detection(
        db,
        session_id=body.session_id,
        device_id=body.device_id,
        template_id=body.template_id,
        model_id=body.model_id,
    )
    return Result.success(data=data)


@router.post("/stop")
async def stop_detection(
    body: StopDetectionRequest,
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """停止 AI 检测任务。"""
    await detection_service.stop_detection(body.session_id)
    return Result.success(message="检测已停止")


@router.get("/status/{session_id}")
async def get_detection_status(
    session_id: str,
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取 AI 检测任务状态。"""
    data = await detection_service.get_detection_status(session_id)
    return Result.success(data=data)


@router.post("/feedback")
async def mark_false_alarm(
    body: FeedbackRequest,
    db: AsyncSession = Depends(get_db),
    current_user: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """标记预警为误报。"""
    await detection_service.mark_false_alarm(
        db, body.alert_id, current_user["user_id"]
    )
    return Result.success(message="误报标记成功")


@router.websocket("/ws/alerts")
async def websocket_alerts(ws: WebSocket) -> None:
    """WebSocket 端点：实时推送预警事件。"""
    await alert_ws_manager.connect(ws)
    try:
        while True:
            await ws.receive_text()
    except WebSocketDisconnect:
        alert_ws_manager.disconnect(ws)
