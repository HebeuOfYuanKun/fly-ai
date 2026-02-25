from __future__ import annotations

from typing import Any

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.deps import get_current_user, get_db
from app.common.response import Result
from app.stream import service as stream_service
from app.stream.schemas import ScreenshotRequest, StartStreamRequest, StopStreamRequest

router = APIRouter()


@router.post("/start")
async def start_stream(
    body: StartStreamRequest,
    db: AsyncSession = Depends(get_db),
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """启动视频流。"""
    data = await stream_service.start_stream(db, body)
    return Result.success(data=data)


@router.post("/stop")
async def stop_stream(
    body: StopStreamRequest,
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """停止视频流。"""
    await stream_service.stop_stream(body.session_id)
    return Result.success(message="视频流已停止")


@router.get("/{session_id}/play-url")
async def get_play_urls(
    session_id: str,
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取播放地址。"""
    data = await stream_service.get_play_urls(session_id)
    return Result.success(data=data)


@router.post("/screenshot")
async def take_screenshot(
    body: ScreenshotRequest,
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """视频流截图。"""
    url = await stream_service.take_screenshot(body.session_id)
    return Result.success(data={"url": url})


@router.get("/active")
async def get_active_streams(
    _: dict[str, Any] = Depends(get_current_user),
) -> Result:
    """获取活跃视频流列表。"""
    data = await stream_service.get_active_streams()
    return Result.success(data=data)
