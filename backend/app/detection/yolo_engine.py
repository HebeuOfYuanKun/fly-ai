from __future__ import annotations

import cv2
import numpy as np
from dataclasses import dataclass


@dataclass
class Detection:
    """单个检测结果。"""

    bbox: tuple[int, int, int, int]
    class_name: str
    confidence: float


class YoloEngine:
    """YOLO 模型推理引擎，支持 ONNX 格式模型加载和帧级推理。"""

    def __init__(self) -> None:
        self._session = None
        self._model_path: str | None = None
        self._class_names: list[str] = []

    def load_model(self, model_path: str, class_names: list[str] | None = None) -> None:
        """加载 ONNX 模型文件。"""
        import onnxruntime as ort

        self._session = ort.InferenceSession(
            model_path, providers=["CPUExecutionProvider"]
        )
        self._model_path = model_path
        if class_names:
            self._class_names = class_names
        else:
            self._class_names = [f"class_{i}" for i in range(80)]

    def predict(self, frame: np.ndarray, conf_threshold: float = 0.5) -> list[Detection]:
        """对单帧图像执行目标检测推理。"""
        if self._session is None:
            return []

        input_meta = self._session.get_inputs()[0]
        input_name = input_meta.name
        h, w = input_meta.shape[2], input_meta.shape[3]

        img = cv2.resize(frame, (w, h))
        img = img.astype(np.float32) / 255.0
        img = np.transpose(img, (2, 0, 1))
        img = np.expand_dims(img, axis=0)

        outputs = self._session.run(None, {input_name: img})
        return self._parse_output(outputs[0], frame.shape[:2], conf_threshold)

    def _parse_output(
        self,
        output: np.ndarray,
        original_size: tuple[int, int],
        conf_threshold: float,
    ) -> list[Detection]:
        """解析 YOLO 模型输出为检测结果列表。"""
        detections: list[Detection] = []
        orig_h, orig_w = original_size

        if len(output.shape) == 3:
            output = output[0].T

        input_w = self._get_input_width()
        input_h = self._get_input_height()

        for row in output:
            scores = row[4:]
            max_score = float(np.max(scores))
            if max_score < conf_threshold:
                continue

            class_id = int(np.argmax(scores))
            cx, cy, bw, bh = row[:4]

            x1 = int((cx - bw / 2) * orig_w / input_w)
            y1 = int((cy - bh / 2) * orig_h / input_h)
            x2 = int((cx + bw / 2) * orig_w / input_w)
            y2 = int((cy + bh / 2) * orig_h / input_h)

            x1, y1 = max(0, x1), max(0, y1)
            x2, y2 = min(orig_w, x2), min(orig_h, y2)

            class_name = (
                self._class_names[class_id]
                if class_id < len(self._class_names)
                else f"class_{class_id}"
            )
            detections.append(
                Detection(bbox=(x1, y1, x2, y2), class_name=class_name, confidence=max_score)
            )

        return detections

    def _get_input_width(self) -> int:
        """获取模型输入宽度。"""
        return self._session.get_inputs()[0].shape[3]

    def _get_input_height(self) -> int:
        """获取模型输入高度。"""
        return self._session.get_inputs()[0].shape[2]

    @property
    def is_loaded(self) -> bool:
        """模型是否已加载。"""
        return self._session is not None
