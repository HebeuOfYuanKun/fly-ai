from __future__ import annotations

import asyncio
import logging
from concurrent.futures import ThreadPoolExecutor
from typing import Callable

import cv2

from app.detection.frame_processor import annotate_frame
from app.detection.model_manager import model_manager
from app.detection.yolo_engine import Detection

logger = logging.getLogger(__name__)
_executor = ThreadPoolExecutor(max_workers=4)


class StreamProcessor:
    """视频流处理管道：拉帧 → 推理 → 标注 → 回推。"""

    def __init__(
        self,
        source_url: str,
        output_url: str,
        alert_targets: set[str],
        on_alert: Callable | None = None,
    ) -> None:
        self._source_url = source_url
        self._output_url = output_url
        self._alert_targets = alert_targets
        self._on_alert = on_alert
        self._running = False
        self._cap: cv2.VideoCapture | None = None
        self._writer: cv2.VideoWriter | None = None

    async def start(self) -> None:
        """启动视频处理管道。"""
        self._running = True
        loop = asyncio.get_event_loop()
        await loop.run_in_executor(_executor, self._process_loop)

    def stop(self) -> None:
        """停止视频处理管道。"""
        self._running = False

    def _process_loop(self) -> None:
        """视频处理主循环（在线程池中运行）。"""
        self._cap = cv2.VideoCapture(self._source_url)
        if not self._cap.isOpened():
            logger.error("无法打开视频源: %s", self._source_url)
            return

        fps = int(self._cap.get(cv2.CAP_PROP_FPS)) or 25
        width = int(self._cap.get(cv2.CAP_PROP_FRAME_WIDTH))
        height = int(self._cap.get(cv2.CAP_PROP_FRAME_HEIGHT))

        if self._output_url:
            fourcc = cv2.VideoWriter_fourcc(*"XVID")
            self._writer = cv2.VideoWriter(
                self._output_url, fourcc, fps, (width, height)
            )

        while self._running:
            ret, frame = self._cap.read()
            if not ret:
                if self._running:
                    logger.warning("视频源断开，停止处理")
                    self._handle_disconnect()
                break

            detections: list[Detection] = (
                model_manager.engine.predict(frame) if model_manager.is_ready else []
            )
            annotated = annotate_frame(frame, detections, self._alert_targets)

            alert_detections = [
                d for d in detections if d.class_name in self._alert_targets
            ]
            if alert_detections and self._on_alert:
                self._on_alert(frame, alert_detections)

            if self._writer:
                self._writer.write(annotated)

        self._cleanup()

    def _handle_disconnect(self) -> None:
        """处理设备断联：停止生成未完成的预警视频。"""
        self._running = False
        logger.info("设备断联，已停止预警视频生成")

    def _cleanup(self) -> None:
        """释放视频采集与写入资源。"""
        if self._cap:
            self._cap.release()
        if self._writer:
            self._writer.release()

    @property
    def is_running(self) -> bool:
        """处理管道是否正在运行。"""
        return self._running


_active_processors: dict[str, StreamProcessor] = {}


def start_processor(
    session_id: str,
    source_url: str,
    output_url: str,
    alert_targets: set[str],
    on_alert: Callable | None = None,
) -> StreamProcessor:
    """创建并注册一个视频处理管道实例。"""
    processor = StreamProcessor(source_url, output_url, alert_targets, on_alert)
    _active_processors[session_id] = processor
    return processor


def stop_processor(session_id: str) -> None:
    """停止并移除指定的视频处理管道。"""
    proc = _active_processors.pop(session_id, None)
    if proc:
        proc.stop()


def get_processor(session_id: str) -> StreamProcessor | None:
    """获取指定会话的处理管道实例。"""
    return _active_processors.get(session_id)
