from __future__ import annotations

import logging
import uuid
from datetime import datetime
from typing import Any
from urllib.parse import urlparse

import httpx
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.error_codes import ErrorCode
from app.common.exceptions import BusinessException
from app.core.config import settings
from app.core.minio_client import get_presigned_url, upload_file
from app.device.models import Device
from app.stream.schemas import (
    ActiveStreamResponse,
    PlayUrlResponse,
    StartStreamRequest,
)

logger = logging.getLogger(__name__)

_active_sessions: dict[str, dict[str, Any]] = {}


def _media_host() -> str:
    """提取媒体服务器主机地址（含端口）。"""
    parsed = urlparse(settings.MEDIA_SERVER_URL)
    return parsed.netloc or parsed.path


def _build_play_urls(session_id: str, stream_name: str) -> PlayUrlResponse:
    """根据流名称构建各协议播放地址。"""
    host = _media_host()
    return PlayUrlResponse(
        session_id=session_id,
        webrtc=f"webrtc://{host}/live/{stream_name}",
        flv=f"http://{host}/live/{stream_name}.live.flv",
        hls=f"http://{host}/live/{stream_name}/hls.m3u8",
        rtsp=f"rtsp://{host}/live/{stream_name}",
    )


async def _call_zlm(path: str, params: dict[str, Any] | None = None) -> dict[str, Any]:
    """调用 ZLMediaKit REST API。"""
    url = f"{settings.MEDIA_SERVER_URL}/index/api/{path}"
    payload = {"secret": settings.MEDIA_SERVER_SECRET}
    if params:
        payload.update(params)

    async with httpx.AsyncClient(timeout=10) as client:
        resp = await client.post(url, json=payload)
        resp.raise_for_status()
        return resp.json()


async def start_stream(
    db: AsyncSession,
    data: StartStreamRequest,
) -> PlayUrlResponse:
    """启动视频流拉流代理。

    通过 device_id 查询设备流地址，或直接使用提供的 stream_url。
    调用 ZLMediaKit addStreamProxy 拉流。

    Returns:
        包含各协议播放地址的响应。
    """
    source_url = data.stream_url
    device_id = data.device_id

    if device_id and not source_url:
        stmt = select(Device).where(Device.id == int(device_id), Device.deleted == 0)
        result = await db.execute(stmt)
        device = result.scalar_one_or_none()
        if device is None:
            raise BusinessException(ErrorCode.DEVICE_NOT_FOUND)
        if device.status == 0:
            raise BusinessException(ErrorCode.DEVICE_OFFLINE)
        source_url = device.stream_url

    if not source_url:
        raise BusinessException(ErrorCode.STREAM_START_FAILED, "缺少视频流地址")

    stream_name = data.stream_name or f"dev_{device_id or uuid.uuid4().hex[:8]}"

    try:
        result = await _call_zlm("addStreamProxy", {
            "vhost": "__defaultVhost__",
            "app": "live",
            "stream": stream_name,
            "url": source_url,
        })
    except Exception:
        logger.exception("调用 ZLMediaKit addStreamProxy 失败")
        raise BusinessException(ErrorCode.STREAM_START_FAILED)

    if result.get("code") != 0:
        logger.error("ZLMediaKit addStreamProxy 返回错误: %s", result)
        raise BusinessException(
            ErrorCode.STREAM_START_FAILED,
            result.get("msg", "媒体服务器返回错误"),
        )

    session_id = uuid.uuid4().hex
    _active_sessions[session_id] = {
        "stream_name": stream_name,
        "source_url": source_url,
        "device_id": device_id,
        "key": result.get("data", {}).get("key", ""),
        "started_at": datetime.now().isoformat(),
    }

    return _build_play_urls(session_id, stream_name)


async def stop_stream(session_id: str) -> None:
    """停止视频流。"""
    session = _active_sessions.get(session_id)
    if session is None:
        raise BusinessException(ErrorCode.STREAM_NOT_FOUND)

    stream_name = session["stream_name"]
    try:
        await _call_zlm("close_stream", {
            "schema": "rtsp",
            "vhost": "__defaultVhost__",
            "app": "live",
            "stream": stream_name,
        })
    except Exception:
        logger.exception("调用 ZLMediaKit close_stream 失败")
        raise BusinessException(ErrorCode.STREAM_STOP_FAILED)

    _active_sessions.pop(session_id, None)


async def get_play_urls(session_id: str) -> PlayUrlResponse:
    """获取指定会话的各协议播放地址。"""
    session = _active_sessions.get(session_id)
    if session is None:
        raise BusinessException(ErrorCode.STREAM_NOT_FOUND)

    return _build_play_urls(session_id, session["stream_name"])


async def get_active_streams() -> list[ActiveStreamResponse]:
    """获取所有活跃视频流列表。

    优先从 ZLMediaKit getMediaList 获取实时观看人数，
    并与本地会话合并返回。
    """
    media_readers: dict[str, int] = {}
    try:
        result = await _call_zlm("getMediaList")
        for item in result.get("data", []):
            name = item.get("stream", "")
            media_readers[name] = item.get("readerCount", 0)
    except Exception:
        logger.warning("获取 ZLMediaKit 媒体列表失败，使用本地会话数据")

    streams: list[ActiveStreamResponse] = []
    for sid, session in _active_sessions.items():
        stream_name = session["stream_name"]
        streams.append(ActiveStreamResponse(
            session_id=sid,
            stream_name=stream_name,
            source_url=session.get("source_url"),
            device_id=session.get("device_id"),
            readers=media_readers.get(stream_name, 0),
        ))
    return streams


async def take_screenshot(session_id: str) -> str:
    """对指定视频流截图并上传至 MinIO。

    通过 ZLMediaKit 的 getSnap 接口获取截图帧，
    保存到 MinIO 后返回预签名访问 URL。

    Returns:
        截图预签名访问 URL。
    """
    session = _active_sessions.get(session_id)
    if session is None:
        raise BusinessException(ErrorCode.STREAM_NOT_FOUND)

    stream_name = session["stream_name"]
    snap_url = (
        f"{settings.MEDIA_SERVER_URL}/index/api/getSnap"
        f"?secret={settings.MEDIA_SERVER_SECRET}"
        f"&url=rtsp://127.0.0.1/live/{stream_name}"
        f"&timeout_sec=5&expire_sec=1"
    )

    try:
        async with httpx.AsyncClient(timeout=15) as client:
            resp = await client.get(snap_url)
            resp.raise_for_status()
            image_data = resp.content
    except Exception:
        logger.exception("ZLMediaKit 截图失败")
        raise BusinessException(ErrorCode.STREAM_SCREENSHOT_FAILED)

    if not image_data or len(image_data) < 100:
        raise BusinessException(ErrorCode.STREAM_SCREENSHOT_FAILED, "截图数据为空")

    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    object_name = f"screenshots/{stream_name}_{timestamp}.jpg"
    upload_file(object_name, image_data, content_type="image/jpeg")

    return get_presigned_url(object_name, expires=7200)
