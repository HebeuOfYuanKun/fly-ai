"""对比 ONNX 与 TFLite 模型的检测精度。

在相同测试集上分别用 ONNX 和 TFLite 模型推理，对比 mAP 指标。
用法:
    python benchmark_accuracy.py --onnx model.onnx --tflite model.tflite --data dataset.yaml
"""

import argparse
import json
import sys
from pathlib import Path

from ultralytics import YOLO


def benchmark(model_path: str, data: str, imgsz: int) -> dict:
    """对单个模型运行验证集评估。

    Args:
        model_path: 模型文件路径
        data: 数据集配置路径
        imgsz: 输入图像尺寸

    Returns:
        包含 mAP50, mAP50-95 等指标的字典

    Raises:
        FileNotFoundError: 模型或数据集配置不存在
    """
    model_file = Path(model_path)
    if not model_file.exists():
        raise FileNotFoundError(f"模型文件不存在: {model_path}")

    data_file = Path(data)
    if not data_file.exists():
        raise FileNotFoundError(f"数据集配置不存在: {data}")

    model = YOLO(model_path)
    results = model.val(data=data, imgsz=imgsz, verbose=False)
    return {
        "model": model_path,
        "mAP50": round(results.box.map50, 4),
        "mAP50_95": round(results.box.map, 4),
        "precision": round(results.box.mp, 4),
        "recall": round(results.box.mr, 4),
    }


def main():
    parser = argparse.ArgumentParser(description="模型精度对比")
    parser.add_argument("--onnx", required=True, help="ONNX 模型路径")
    parser.add_argument("--tflite", required=True, help="TFLite 模型路径")
    parser.add_argument("--data", required=True, help="验证数据集路径")
    parser.add_argument("--imgsz", type=int, default=320, help="输入图像尺寸")

    args = parser.parse_args()

    try:
        print("=" * 60)
        print("正在评估 ONNX 模型...")
        onnx_results = benchmark(args.onnx, args.data, args.imgsz)

        print("正在评估 TFLite 模型...")
        tflite_results = benchmark(args.tflite, args.data, args.imgsz)

        print("=" * 60)
        print(f"{'指标':<15} {'ONNX':<12} {'TFLite':<12} {'差异':<12}")
        print("-" * 60)
        for key in ["mAP50", "mAP50_95", "precision", "recall"]:
            diff = tflite_results[key] - onnx_results[key]
            status = "✓" if abs(diff) < 0.05 else "✗ 超过5%"
            print(f"{key:<15} {onnx_results[key]:<12} {tflite_results[key]:<12} {diff:+.4f} {status}")

        report = {"onnx": onnx_results, "tflite": tflite_results}
        report_path = Path("accuracy_report.json")
        report_path.write_text(json.dumps(report, indent=2, ensure_ascii=False))
        print(f"\n详细报告已保存: {report_path}")

    except FileNotFoundError as e:
        print(f"ERROR: {e}", file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f"ERROR: 评估失败 - {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
