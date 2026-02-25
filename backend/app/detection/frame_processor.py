from __future__ import annotations

import datetime

import cv2
import numpy as np

from app.detection.yolo_engine import Detection

GREEN = (0, 255, 0)
RED = (0, 0, 255)
WHITE = (255, 255, 255)
BLACK = (0, 0, 0)


def annotate_frame(
    frame: np.ndarray,
    detections: list[Detection],
    alert_targets: set[str],
) -> np.ndarray:
    """在视频帧上绘制检测标注（识别=绿色，预警=红色）并叠加时间戳。"""
    annotated = frame.copy()

    for det in detections:
        is_alert = det.class_name in alert_targets
        color = RED if is_alert else GREEN
        x1, y1, x2, y2 = det.bbox

        cv2.rectangle(annotated, (x1, y1), (x2, y2), color, 2)

        label = f"{'! ' if is_alert else ''}{det.class_name} {det.confidence:.0%}"
        (tw, th), _ = cv2.getTextSize(label, cv2.FONT_HERSHEY_SIMPLEX, 0.6, 1)
        cv2.rectangle(annotated, (x1, y1 - th - 8), (x1 + tw + 4, y1), color, -1)
        cv2.putText(
            annotated, label, (x1 + 2, y1 - 4),
            cv2.FONT_HERSHEY_SIMPLEX, 0.6, WHITE, 1,
        )

    timestamp = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    (tw, th), _ = cv2.getTextSize(timestamp, cv2.FONT_HERSHEY_SIMPLEX, 0.7, 2)
    cv2.rectangle(annotated, (8, 8), (tw + 16, th + 16), BLACK, -1)
    cv2.putText(
        annotated, timestamp, (12, th + 12),
        cv2.FONT_HERSHEY_SIMPLEX, 0.7, WHITE, 2,
    )

    return annotated
