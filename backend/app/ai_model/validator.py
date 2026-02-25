from __future__ import annotations

import logging
import os

logger = logging.getLogger(__name__)


def validate_model(
    file_path: str,
    format: str,
) -> tuple[bool, str, list[str] | None]:
    """校验 AI 模型文件有效性，提取支持的标签列表。

    Args:
        file_path: 模型文件本地路径。
        format: 模型格式（ONNX / PT / ENGINE）。

    Returns:
        (是否通过, 消息, 支持的标签列表或 None)
    """
    if not os.path.isfile(file_path):
        return False, "模型文件不存在或不可读", None

    try:
        if format == "ONNX":
            return _validate_onnx(file_path)
        elif format == "PT":
            return _validate_pt(file_path)
        elif format == "ENGINE":
            return True, "TensorRT 引擎文件已确认存在", None
        else:
            return False, f"不支持的模型格式: {format}", None
    except Exception as exc:
        logger.exception("模型校验异常: %s", file_path)
        return False, f"校验异常: {exc}", None


def _validate_onnx(file_path: str) -> tuple[bool, str, list[str] | None]:
    """校验 ONNX 模型文件。"""
    try:
        import onnxruntime as ort

        session = ort.InferenceSession(file_path, providers=["CPUExecutionProvider"])
        inputs = session.get_inputs()
        outputs = session.get_outputs()

        input_shapes = [f"{i.name}: {i.shape}" for i in inputs]
        output_shapes = [f"{o.name}: {o.shape}" for o in outputs]

        labels: list[str] | None = None
        metadata = session.get_modelmeta()
        if metadata.custom_metadata_map:
            names_str = metadata.custom_metadata_map.get("names", "")
            if names_str:
                try:
                    import ast
                    parsed = ast.literal_eval(names_str)
                    if isinstance(parsed, dict):
                        labels = list(parsed.values())
                    elif isinstance(parsed, (list, tuple)):
                        labels = list(parsed)
                except Exception:
                    pass

        message = (
            f"ONNX 校验通过。输入: {input_shapes}, 输出: {output_shapes}"
        )
        return True, message, labels
    except ImportError:
        return False, "缺少 onnxruntime 依赖，无法校验 ONNX 模型", None
    except Exception as exc:
        return False, f"ONNX 模型加载失败: {exc}", None


def _validate_pt(file_path: str) -> tuple[bool, str, list[str] | None]:
    """校验 PyTorch (.pt) 模型文件。"""
    try:
        from ultralytics import YOLO

        model = YOLO(file_path)
        labels = list(model.names.values()) if hasattr(model, "names") and model.names else None
        return True, "PT 模型（YOLO）校验通过", labels
    except ImportError:
        pass

    try:
        import torch

        data = torch.load(file_path, map_location="cpu", weights_only=False)
        labels: list[str] | None = None
        if isinstance(data, dict) and "names" in data:
            names = data["names"]
            if isinstance(names, dict):
                labels = list(names.values())
            elif isinstance(names, (list, tuple)):
                labels = list(names)
        return True, "PT 模型校验通过", labels
    except ImportError:
        return False, "缺少 torch / ultralytics 依赖，无法校验 PT 模型", None
    except Exception as exc:
        return False, f"PT 模型加载失败: {exc}", None
