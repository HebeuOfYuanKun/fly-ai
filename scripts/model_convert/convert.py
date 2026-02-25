"""YOLO 模型转 TFLite 工具。

支持从 .pt 或 .onnx 格式转换为 TFLite (FP16 / INT8)。
用法:
    python convert.py --source best.pt --format fp16 --imgsz 320
    python convert.py --source best.pt --format int8 --imgsz 320 --data dataset.yaml
"""

import argparse
import sys
from pathlib import Path

from ultralytics import YOLO


def convert_model(source: str, fmt: str, imgsz: int, data: str | None) -> Path:
    """将 YOLO 模型转换为 TFLite 格式。

    Args:
        source: 源模型路径 (.pt 或 .onnx)
        fmt: 量化格式 fp16 或 int8
        imgsz: 输入图像尺寸
        data: INT8 量化校准数据集路径 (仅 int8 需要)

    Returns:
        转换后的 TFLite 文件路径

    Raises:
        FileNotFoundError: 源模型或校准数据集配置不存在
        ValueError: INT8 量化缺少 --data 参数
    """
    source_path = Path(source)
    if not source_path.exists():
        raise FileNotFoundError(f"源模型文件不存在: {source}")

    model = YOLO(source)
    export_args = {"format": "tflite", "imgsz": imgsz}

    if fmt == "fp16":
        export_args["half"] = True
    elif fmt == "int8":
        if not data:
            raise ValueError("INT8 量化需要 --data 参数指定校准数据集")
        if not Path(data).exists():
            raise FileNotFoundError(f"校准数据集配置不存在: {data}")
        export_args["int8"] = True
        export_args["data"] = data

    result = model.export(**export_args)
    return Path(result)


def main():
    parser = argparse.ArgumentParser(description="YOLO → TFLite 模型转换工具")
    parser.add_argument("--source", required=True, help="源模型路径 (.pt / .onnx)")
    parser.add_argument("--format", choices=["fp16", "int8"], default="fp16", help="量化格式")
    parser.add_argument("--imgsz", type=int, default=320, help="输入图像尺寸")
    parser.add_argument("--data", help="INT8 校准数据集路径 (dataset.yaml)")

    args = parser.parse_args()
    try:
        result = convert_model(args.source, args.format, args.imgsz, args.data)
        print(f"转换完成: {result}")
    except (ValueError, FileNotFoundError) as e:
        print(f"ERROR: {e}", file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f"ERROR: 转换失败 - {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
