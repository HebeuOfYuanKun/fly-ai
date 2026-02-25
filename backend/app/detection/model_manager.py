from __future__ import annotations

import threading

from app.detection.yolo_engine import YoloEngine


class ModelManager:
    """AI 模型版本管理器，支持运行时热加载切换模型。"""

    def __init__(self) -> None:
        self._engine = YoloEngine()
        self._lock = threading.Lock()
        self._current_model_id: str | None = None

    def load(self, model_path: str, model_id: str, class_names: list[str] | None = None) -> None:
        """加载指定版本的模型，线程安全。"""
        new_engine = YoloEngine()
        new_engine.load_model(model_path, class_names)
        with self._lock:
            self._engine = new_engine
            self._current_model_id = model_id

    @property
    def engine(self) -> YoloEngine:
        """获取当前推理引擎实例。"""
        return self._engine

    @property
    def current_model_id(self) -> str | None:
        """获取当前加载的模型 ID。"""
        return self._current_model_id

    @property
    def is_ready(self) -> bool:
        """模型是否已加载并就绪。"""
        return self._engine.is_loaded


model_manager = ModelManager()
