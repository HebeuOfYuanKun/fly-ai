# Flutter + TFLite 端侧 AI 推理 — 实施计划

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** 将 Client 从 Vue + Electron + Capacitor 重构为 Flutter + TFLite，实现移动端完全端侧 AI 推理。

**Architecture:** Flutter 统一 iOS/Android UI，TFLite 在 Isolate 中执行推理，drift（SQLite）做本地离线存储，dio 与后端通信，Riverpod 管理状态。后端精简为数据中心（认证、存储、模型分发），移除推理和流媒体相关组件。

**Tech Stack:** Flutter 3.x, Dart, tflite_flutter, camera, drift, dio, Riverpod, go_router, Ultralytics (Python, 模型转换)

**Design Doc:** `docs/plans/2025-02-25-flutter-tflite-refactor-design.md`

---

## Phase 0: 模型验证（2 周）

> **决策门槛**：TFLite 模型 mAP 下降不超过 5%，主流机型推理延迟 < 100ms。不通过则需重新评估方案。

---

### Task 1: 搭建模型转换环境

**Files:**
- Create: `scripts/model_convert/requirements.txt`
- Create: `scripts/model_convert/convert.py`

**Step 1: 创建模型转换依赖文件**

```txt
ultralytics==8.3.0
onnx==1.16.0
onnxruntime==1.19.0
tensorflow==2.16.1
numpy>=1.24.0
```

**Step 2: 编写模型转换脚本**

```python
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
    """
    model = YOLO(source)

    export_args = {"format": "tflite", "imgsz": imgsz}

    if fmt == "fp16":
        export_args["half"] = True
    elif fmt == "int8":
        if not data:
            print("ERROR: INT8 量化需要 --data 参数指定校准数据集", file=sys.stderr)
            sys.exit(1)
        export_args["int8"] = True
        export_args["data"] = data

    result = model.export(**export_args)
    print(f"转换完成: {result}")
    return Path(result)


def main():
    parser = argparse.ArgumentParser(description="YOLO → TFLite 模型转换工具")
    parser.add_argument("--source", required=True, help="源模型路径 (.pt / .onnx)")
    parser.add_argument("--format", choices=["fp16", "int8"], default="fp16", help="量化格式")
    parser.add_argument("--imgsz", type=int, default=320, help="输入图像尺寸")
    parser.add_argument("--data", help="INT8 校准数据集路径 (dataset.yaml)")

    args = parser.parse_args()
    convert_model(args.source, args.format, args.imgsz, args.data)


if __name__ == "__main__":
    main()
```

**Step 3: 安装依赖并测试转换**

```bash
cd scripts/model_convert
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt

# 使用 YOLOv8n 预训练模型测试转换
python convert.py --source yolov8n.pt --format fp16 --imgsz 320
```

Expected: 生成 `yolov8n_saved_model/yolov8n_float16.tflite` 文件，大小约 3-6MB。

**Step 4: Commit**

```bash
git add scripts/model_convert/
git commit -m "feat: add YOLO to TFLite model conversion script"
```

---

### Task 2: 模型精度对比验证

**Files:**
- Create: `scripts/model_convert/benchmark_accuracy.py`

**Step 1: 编写精度对比脚本**

```python
"""对比 ONNX 与 TFLite 模型的检测精度。

在相同测试集上分别用 ONNX 和 TFLite 模型推理，对比 mAP 指标。
用法:
    python benchmark_accuracy.py --onnx model.onnx --tflite model.tflite --data dataset.yaml
"""

import argparse
import json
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
    """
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
    parser.add_argument("--imgsz", type=int, default=320)

    args = parser.parse_args()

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


if __name__ == "__main__":
    main()
```

**Step 2: 运行精度对比（需要准备测试数据集）**

```bash
cd scripts/model_convert
python benchmark_accuracy.py \
    --onnx ../../backend/models/best.onnx \
    --tflite yolov8n_saved_model/yolov8n_float16.tflite \
    --data path/to/dataset.yaml \
    --imgsz 320
```

Expected: mAP50-95 差异在 5% 以内。如果超过，尝试不量化(FP32)或调大 imgsz。

**Step 3: Commit**

```bash
git add scripts/model_convert/benchmark_accuracy.py
git commit -m "feat: add model accuracy benchmark script"
```

---

### Task 3: 创建 Flutter 项目骨架

**Files:**
- Create: `client_flutter/` (Flutter 项目根目录)

**Step 1: 创建 Flutter 项目**

```bash
cd /path/to/worktree
flutter create client_flutter --org com.flyai --platforms ios,android
cd client_flutter
```

**Step 2: 配置 pubspec.yaml 核心依赖**

编辑 `client_flutter/pubspec.yaml`，在 `dependencies` 下添加：

```yaml
dependencies:
  flutter:
    sdk: flutter
  # 推理引擎
  tflite_flutter: ^0.11.0
  # 摄像头
  camera: ^0.11.0
  # 图像处理
  image: ^4.2.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
```

**Step 3: 安装依赖**

```bash
cd client_flutter
flutter pub get
```

Expected: 依赖安装成功，无冲突。

**Step 4: 验证项目可编译**

```bash
flutter analyze
flutter test
```

Expected: 0 issues，默认 widget test 通过。

**Step 5: Commit**

```bash
git add client_flutter/
git commit -m "feat: initialize Flutter project with TFLite and camera dependencies"
```

---

### Task 4: 实现 YOLO 后处理算法（NMS）

**Files:**
- Create: `client_flutter/lib/inference/detection_result.dart`
- Create: `client_flutter/lib/inference/post_processor.dart`
- Create: `client_flutter/test/inference/post_processor_test.dart`

**Step 1: 定义检测结果数据类**

创建 `client_flutter/lib/inference/detection_result.dart`：

```dart
import 'dart:ui';

/// 单个目标检测结果。
class DetectionResult {
  /// 边界框 [left, top, width, height]，归一化坐标 0.0-1.0。
  final Rect boundingBox;

  /// 检测到的目标类别索引。
  final int classIndex;

  /// 目标类别名称。
  final String className;

  /// 置信度 0.0-1.0。
  final double confidence;

  const DetectionResult({
    required this.boundingBox,
    required this.classIndex,
    required this.className,
    required this.confidence,
  });

  @override
  String toString() =>
      'DetectionResult($className, ${(confidence * 100).toStringAsFixed(1)}%, '
      'box: [${boundingBox.left.toStringAsFixed(3)}, ${boundingBox.top.toStringAsFixed(3)}, '
      '${boundingBox.width.toStringAsFixed(3)}, ${boundingBox.height.toStringAsFixed(3)}])';
}
```

**Step 2: 编写后处理算法的失败测试**

创建 `client_flutter/test/inference/post_processor_test.dart`：

```dart
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:client_flutter/inference/detection_result.dart';
import 'package:client_flutter/inference/post_processor.dart';

void main() {
  late YoloPostProcessor processor;

  setUp(() {
    processor = YoloPostProcessor(
      confidenceThreshold: 0.5,
      iouThreshold: 0.45,
      labels: ['person', 'car', 'dog'],
    );
  });

  group('IoU 计算', () {
    test('完全重叠的框 IoU 应该为 1.0', () {
      final box = Rect.fromLTWH(0.1, 0.1, 0.5, 0.5);
      expect(processor.computeIoU(box, box), closeTo(1.0, 0.001));
    });

    test('不重叠的框 IoU 应该为 0.0', () {
      final a = Rect.fromLTWH(0.0, 0.0, 0.1, 0.1);
      final b = Rect.fromLTWH(0.5, 0.5, 0.1, 0.1);
      expect(processor.computeIoU(a, b), closeTo(0.0, 0.001));
    });

    test('部分重叠的框 IoU 应该介于 0 和 1 之间', () {
      final a = Rect.fromLTWH(0.0, 0.0, 0.4, 0.4);
      final b = Rect.fromLTWH(0.2, 0.2, 0.4, 0.4);
      final iou = processor.computeIoU(a, b);
      expect(iou, greaterThan(0.0));
      expect(iou, lessThan(1.0));
    });
  });

  group('置信度过滤', () {
    test('低于阈值的检测应被过滤', () {
      final detections = [
        DetectionResult(
          boundingBox: Rect.fromLTWH(0.1, 0.1, 0.3, 0.3),
          classIndex: 0,
          className: 'person',
          confidence: 0.3,
        ),
        DetectionResult(
          boundingBox: Rect.fromLTWH(0.5, 0.5, 0.3, 0.3),
          classIndex: 1,
          className: 'car',
          confidence: 0.8,
        ),
      ];
      final filtered = processor.filterByConfidence(detections);
      expect(filtered.length, 1);
      expect(filtered.first.className, 'car');
    });
  });

  group('NMS', () {
    test('高度重叠的同类别检测应合并为最高置信度的一个', () {
      final detections = [
        DetectionResult(
          boundingBox: Rect.fromLTWH(0.1, 0.1, 0.3, 0.3),
          classIndex: 0,
          className: 'person',
          confidence: 0.9,
        ),
        DetectionResult(
          boundingBox: Rect.fromLTWH(0.12, 0.12, 0.3, 0.3),
          classIndex: 0,
          className: 'person',
          confidence: 0.7,
        ),
      ];
      final result = processor.nms(detections);
      expect(result.length, 1);
      expect(result.first.confidence, 0.9);
    });

    test('不同类别的重叠检测不应被抑制', () {
      final detections = [
        DetectionResult(
          boundingBox: Rect.fromLTWH(0.1, 0.1, 0.3, 0.3),
          classIndex: 0,
          className: 'person',
          confidence: 0.9,
        ),
        DetectionResult(
          boundingBox: Rect.fromLTWH(0.12, 0.12, 0.3, 0.3),
          classIndex: 1,
          className: 'car',
          confidence: 0.7,
        ),
      ];
      final result = processor.nms(detections);
      expect(result.length, 2);
    });

    test('不重叠的同类别检测都应保留', () {
      final detections = [
        DetectionResult(
          boundingBox: Rect.fromLTWH(0.0, 0.0, 0.1, 0.1),
          classIndex: 0,
          className: 'person',
          confidence: 0.9,
        ),
        DetectionResult(
          boundingBox: Rect.fromLTWH(0.8, 0.8, 0.1, 0.1),
          classIndex: 0,
          className: 'person',
          confidence: 0.8,
        ),
      ];
      final result = processor.nms(detections);
      expect(result.length, 2);
    });
  });

  group('YOLOv8 输出解码', () {
    test('应正确解码 YOLOv8 原始输出 Tensor', () {
      // YOLOv8 输出形状: [1, 4+numClasses, numDetections]
      // 4 = cx, cy, w, h (归一化)
      // 这里构造一个最小的模拟输出: 1 detection, 3 classes
      final numDetections = 2;
      final numClasses = 3;
      final rows = 4 + numClasses; // 7
      final inputSize = 320;

      // 构造 [1, 7, 2] 的 flat array
      // Detection 0: cx=160, cy=160, w=100, h=100, person=0.9, car=0.1, dog=0.05
      // Detection 1: cx=50, cy=50, w=30, h=30, person=0.1, car=0.05, dog=0.3
      final output = List<double>.filled(rows * numDetections, 0);
      // det 0
      output[0 * numDetections + 0] = 160; // cx
      output[1 * numDetections + 0] = 160; // cy
      output[2 * numDetections + 0] = 100; // w
      output[3 * numDetections + 0] = 100; // h
      output[4 * numDetections + 0] = 0.9; // person
      output[5 * numDetections + 0] = 0.1; // car
      output[6 * numDetections + 0] = 0.05; // dog
      // det 1
      output[0 * numDetections + 1] = 50;
      output[1 * numDetections + 1] = 50;
      output[2 * numDetections + 1] = 30;
      output[3 * numDetections + 1] = 30;
      output[4 * numDetections + 1] = 0.1;
      output[5 * numDetections + 1] = 0.05;
      output[6 * numDetections + 1] = 0.3;

      final results = processor.decodeYolov8Output(
        output,
        numDetections: numDetections,
        inputSize: inputSize,
      );

      // 只有 person(0.9) 超过阈值 0.5（NMS 后）
      // dog(0.3) 低于阈值被过滤
      expect(results.length, 1);
      expect(results.first.className, 'person');
      expect(results.first.confidence, closeTo(0.9, 0.01));
    });
  });
}
```

**Step 3: 运行测试，确认失败**

```bash
cd client_flutter
flutter test test/inference/post_processor_test.dart
```

Expected: FAIL — `post_processor.dart` 不存在。

**Step 4: 实现后处理算法**

创建 `client_flutter/lib/inference/post_processor.dart`：

```dart
import 'dart:math';
import 'dart:ui';

import 'detection_result.dart';

/// YOLOv8 模型输出后处理器。
///
/// 负责将模型原始输出 Tensor 解码为 [DetectionResult] 列表，
/// 包括置信度过滤和非极大值抑制（NMS）。
class YoloPostProcessor {
  final double confidenceThreshold;
  final double iouThreshold;
  final List<String> labels;

  YoloPostProcessor({
    required this.confidenceThreshold,
    required this.iouThreshold,
    required this.labels,
  });

  /// 计算两个矩形框的交并比（IoU）。
  double computeIoU(Rect a, Rect b) {
    final intersection = a.intersect(b);
    if (intersection.isEmpty) return 0.0;

    final intersectionArea = intersection.width * intersection.height;
    final unionArea =
        a.width * a.height + b.width * b.height - intersectionArea;

    if (unionArea <= 0) return 0.0;
    return intersectionArea / unionArea;
  }

  /// 按置信度阈值过滤检测结果。
  List<DetectionResult> filterByConfidence(List<DetectionResult> detections) {
    return detections
        .where((d) => d.confidence >= confidenceThreshold)
        .toList();
  }

  /// 非极大值抑制，按类别分组后抑制高度重叠的检测。
  List<DetectionResult> nms(List<DetectionResult> detections) {
    final byClass = <int, List<DetectionResult>>{};
    for (final d in detections) {
      byClass.putIfAbsent(d.classIndex, () => []).add(d);
    }

    final results = <DetectionResult>[];

    for (final classDetections in byClass.values) {
      final sorted = List<DetectionResult>.from(classDetections)
        ..sort((a, b) => b.confidence.compareTo(a.confidence));

      final keep = <DetectionResult>[];
      final suppressed = List<bool>.filled(sorted.length, false);

      for (var i = 0; i < sorted.length; i++) {
        if (suppressed[i]) continue;
        keep.add(sorted[i]);
        for (var j = i + 1; j < sorted.length; j++) {
          if (suppressed[j]) continue;
          if (computeIoU(sorted[i].boundingBox, sorted[j].boundingBox) >
              iouThreshold) {
            suppressed[j] = true;
          }
        }
      }
      results.addAll(keep);
    }

    return results;
  }

  /// 解码 YOLOv8 模型原始输出。
  ///
  /// YOLOv8 输出形状: [1, 4+numClasses, numDetections]
  /// 前 4 行 = cx, cy, w, h (像素坐标)
  /// 后 numClasses 行 = 各类别置信度
  ///
  /// [rawOutput] 是展平后的一维数组，行优先排列。
  /// [numDetections] 是检测数（列数）。
  /// [inputSize] 是模型输入尺寸（用于归一化坐标）。
  List<DetectionResult> decodeYolov8Output(
    List<double> rawOutput, {
    required int numDetections,
    required int inputSize,
  }) {
    final numClasses = labels.length;
    final rows = 4 + numClasses;
    final detections = <DetectionResult>[];

    for (var i = 0; i < numDetections; i++) {
      final cx = rawOutput[0 * numDetections + i];
      final cy = rawOutput[1 * numDetections + i];
      final w = rawOutput[2 * numDetections + i];
      final h = rawOutput[3 * numDetections + i];

      var maxConf = 0.0;
      var maxClassIdx = 0;
      for (var c = 0; c < numClasses; c++) {
        final conf = rawOutput[(4 + c) * numDetections + i];
        if (conf > maxConf) {
          maxConf = conf;
          maxClassIdx = c;
        }
      }

      if (maxConf < confidenceThreshold) continue;

      final left = (cx - w / 2) / inputSize;
      final top = (cy - h / 2) / inputSize;
      final boxW = w / inputSize;
      final boxH = h / inputSize;

      detections.add(DetectionResult(
        boundingBox: Rect.fromLTWH(
          left.clamp(0.0, 1.0),
          top.clamp(0.0, 1.0),
          boxW.clamp(0.0, 1.0 - left.clamp(0.0, 1.0)),
          boxH.clamp(0.0, 1.0 - top.clamp(0.0, 1.0)),
        ),
        classIndex: maxClassIdx,
        className: labels[maxClassIdx],
        confidence: maxConf,
      ));
    }

    return nms(detections);
  }
}
```

**Step 5: 运行测试，确认全部通过**

```bash
cd client_flutter
flutter test test/inference/post_processor_test.dart -v
```

Expected: All tests PASS。

**Step 6: Commit**

```bash
git add client_flutter/lib/inference/ client_flutter/test/inference/
git commit -m "feat: implement YOLO post-processor with NMS and unit tests"
```

---

### Task 5: 实现 TFLite 推理引擎

**Files:**
- Create: `client_flutter/lib/inference/tflite_engine.dart`
- Create: `client_flutter/test/inference/tflite_engine_test.dart`

**Step 1: 编写推理引擎的单元测试**

创建 `client_flutter/test/inference/tflite_engine_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:client_flutter/inference/tflite_engine.dart';

void main() {
  group('TFLiteEngine 配置', () {
    test('应正确解析模型元信息', () {
      final config = ModelConfig(
        modelPath: 'assets/models/test.tflite',
        labels: ['person', 'car'],
        inputSize: 320,
        confidenceThreshold: 0.5,
        iouThreshold: 0.45,
      );

      expect(config.modelPath, 'assets/models/test.tflite');
      expect(config.labels.length, 2);
      expect(config.inputSize, 320);
    });

    test('ModelConfig 应拒绝无效的输入尺寸', () {
      expect(
        () => ModelConfig(
          modelPath: 'test.tflite',
          labels: ['a'],
          inputSize: 0,
          confidenceThreshold: 0.5,
          iouThreshold: 0.45,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('ModelConfig 应拒绝空的标签列表', () {
      expect(
        () => ModelConfig(
          modelPath: 'test.tflite',
          labels: [],
          inputSize: 320,
          confidenceThreshold: 0.5,
          iouThreshold: 0.45,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('图像预处理', () {
    test('RGB 像素归一化到 0.0-1.0', () {
      final pixels = [255, 128, 0]; // R=255, G=128, B=0
      final normalized = ImagePreprocessor.normalizePixel(pixels[0]);
      expect(normalized, closeTo(1.0, 0.01));
    });

    test('归一化值不超出范围', () {
      expect(ImagePreprocessor.normalizePixel(0), 0.0);
      expect(ImagePreprocessor.normalizePixel(255), closeTo(1.0, 0.01));
    });
  });
}
```

**Step 2: 运行测试，确认失败**

```bash
cd client_flutter
flutter test test/inference/tflite_engine_test.dart
```

Expected: FAIL — `tflite_engine.dart` 不存在。

**Step 3: 实现推理引擎**

创建 `client_flutter/lib/inference/tflite_engine.dart`：

```dart
import 'dart:isolate';
import 'dart:typed_data';

import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

import 'detection_result.dart';
import 'post_processor.dart';

/// TFLite 模型配置。
class ModelConfig {
  final String modelPath;
  final List<String> labels;
  final int inputSize;
  final double confidenceThreshold;
  final double iouThreshold;

  ModelConfig({
    required this.modelPath,
    required this.labels,
    required this.inputSize,
    required this.confidenceThreshold,
    required this.iouThreshold,
  }) {
    if (inputSize <= 0) {
      throw ArgumentError('inputSize 必须大于 0，当前值: $inputSize');
    }
    if (labels.isEmpty) {
      throw ArgumentError('labels 不能为空');
    }
  }
}

/// 图像预处理工具。
class ImagePreprocessor {
  /// 将 0-255 的像素值归一化到 0.0-1.0。
  static double normalizePixel(int value) => value / 255.0;

  /// 将 [img.Image] 预处理为模型输入 Tensor。
  ///
  /// 输出形状: [1, inputSize, inputSize, 3] (NHWC, float32)
  static Float32List preprocessImage(img.Image image, int inputSize) {
    final resized = img.copyResize(image, width: inputSize, height: inputSize);
    final buffer = Float32List(1 * inputSize * inputSize * 3);
    var idx = 0;

    for (var y = 0; y < inputSize; y++) {
      for (var x = 0; x < inputSize; x++) {
        final pixel = resized.getPixel(x, y);
        buffer[idx++] = normalizePixel(pixel.r.toInt());
        buffer[idx++] = normalizePixel(pixel.g.toInt());
        buffer[idx++] = normalizePixel(pixel.b.toInt());
      }
    }

    return buffer;
  }
}

/// TFLite 推理引擎。
///
/// 负责加载模型、执行推理、返回检测结果。
/// 推理在独立 Isolate 中执行以避免阻塞 UI 线程。
class TFLiteEngine {
  Interpreter? _interpreter;
  late final YoloPostProcessor _postProcessor;
  late final ModelConfig _config;
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  /// 加载 TFLite 模型。
  ///
  /// [config] 包含模型路径、标签列表和推理参数。
  /// [useGpuDelegate] 是否启用 GPU 加速（Android GPU / iOS CoreML）。
  Future<void> loadModel(ModelConfig config, {bool useGpuDelegate = false}) async {
    _config = config;
    _postProcessor = YoloPostProcessor(
      confidenceThreshold: config.confidenceThreshold,
      iouThreshold: config.iouThreshold,
      labels: config.labels,
    );

    final options = InterpreterOptions();
    if (useGpuDelegate) {
      options.addDelegate(GpuDelegateV2());
    }

    _interpreter = await Interpreter.fromAsset(config.modelPath, options: options);
    _isLoaded = true;
  }

  /// 对单帧图像执行推理。
  ///
  /// [imageBytes] 是 JPEG/PNG 格式的图像字节数据。
  /// 返回检测结果列表。
  List<DetectionResult> runInference(Uint8List imageBytes) {
    if (!_isLoaded || _interpreter == null) {
      throw StateError('模型未加载，请先调用 loadModel()');
    }

    final image = img.decodeImage(imageBytes);
    if (image == null) throw ArgumentError('无法解码图像');

    final input = ImagePreprocessor.preprocessImage(image, _config.inputSize);
    final inputTensor = input.reshape([1, _config.inputSize, _config.inputSize, 3]);

    final outputShape = _interpreter!.getOutputTensor(0).shape;
    final outputSize = outputShape.reduce((a, b) => a * b);
    final output = Float32List(outputSize);
    final outputMap = {0: output.reshape(outputShape)};

    _interpreter!.runForMultipleInputs([inputTensor], outputMap);

    // YOLOv8 输出: [1, 4+numClasses, numDetections]
    final numDetections = outputShape[2];

    return _postProcessor.decodeYolov8Output(
      output.toList(),
      numDetections: numDetections,
      inputSize: _config.inputSize,
    );
  }

  /// 释放模型资源。
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isLoaded = false;
  }
}
```

**Step 4: 运行测试，确认通过**

```bash
cd client_flutter
flutter test test/inference/tflite_engine_test.dart -v
```

Expected: All tests PASS（仅测试 ModelConfig 和 ImagePreprocessor，实际推理需要真机）。

**Step 5: Commit**

```bash
git add client_flutter/lib/inference/tflite_engine.dart client_flutter/test/inference/
git commit -m "feat: implement TFLite inference engine with image preprocessing"
```

---

### Task 6: 摄像头集成与实时推理 Demo

**Files:**
- Create: `client_flutter/lib/demo/camera_detection_page.dart`
- Create: `client_flutter/lib/inference/detection_painter.dart`
- Modify: `client_flutter/lib/main.dart`

**Step 1: 实现检测框绘制器**

创建 `client_flutter/lib/inference/detection_painter.dart`：

```dart
import 'dart:ui';
import 'package:flutter/material.dart';

import 'detection_result.dart';

/// 在摄像头画面上叠加绘制检测框。
class DetectionPainter extends CustomPainter {
  final List<DetectionResult> detections;
  final Size imageSize;

  DetectionPainter({required this.detections, required this.imageSize});

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / imageSize.width;
    final scaleY = size.height / imageSize.height;

    for (final detection in detections) {
      final rect = Rect.fromLTWH(
        detection.boundingBox.left * imageSize.width * scaleX,
        detection.boundingBox.top * imageSize.height * scaleY,
        detection.boundingBox.width * imageSize.width * scaleX,
        detection.boundingBox.height * imageSize.height * scaleY,
      );

      final isAlert = detection.confidence >= 0.7;
      final color = isAlert ? Colors.red : Colors.green;

      final boxPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawRect(rect, boxPaint);

      final label = '${detection.className} ${(detection.confidence * 100).toStringAsFixed(0)}%';
      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            backgroundColor: color.withOpacity(0.7),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(canvas, Offset(rect.left, rect.top - 18));
    }
  }

  @override
  bool shouldRepaint(DetectionPainter oldDelegate) =>
      detections != oldDelegate.detections;
}
```

**Step 2: 创建摄像头检测页面**

创建 `client_flutter/lib/demo/camera_detection_page.dart`：

```dart
import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../inference/detection_painter.dart';
import '../inference/detection_result.dart';
import '../inference/tflite_engine.dart';

/// Phase 0 验证用的摄像头 + TFLite 实时检测 Demo 页面。
///
/// 打开摄像头实时预览，每 N 帧执行一次推理，
/// 在画面上叠加检测框，并显示 FPS 和推理耗时。
class CameraDetectionPage extends StatefulWidget {
  const CameraDetectionPage({super.key});

  @override
  State<CameraDetectionPage> createState() => _CameraDetectionPageState();
}

class _CameraDetectionPageState extends State<CameraDetectionPage> {
  CameraController? _cameraController;
  final TFLiteEngine _engine = TFLiteEngine();
  List<DetectionResult> _detections = [];
  bool _isDetecting = false;
  int _frameCount = 0;
  double _inferenceMs = 0;
  double _fps = 0;
  final _stopwatch = Stopwatch();

  @override
  void initState() {
    super.initState();
    _initCamera();
    _loadModel();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _cameraController = CameraController(
      cameras.first,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await _cameraController!.initialize();
    if (!mounted) return;
    setState(() {});

    _cameraController!.startImageStream(_onFrame);
  }

  Future<void> _loadModel() async {
    await _engine.loadModel(ModelConfig(
      modelPath: 'models/yolov8n_float16.tflite',
      labels: _loadLabels(),
      inputSize: 320,
      confidenceThreshold: 0.5,
      iouThreshold: 0.45,
    ));
  }

  List<String> _loadLabels() {
    // COCO 数据集的 80 个类别，实际项目中从模型元信息或配置文件加载
    return [
      'person', 'bicycle', 'car', 'motorcycle', 'airplane', 'bus', 'train',
      'truck', 'boat', 'traffic light', 'fire hydrant', 'stop sign',
      'parking meter', 'bench', 'bird', 'cat', 'dog', 'horse', 'sheep',
      'cow', 'elephant', 'bear', 'zebra', 'giraffe', 'backpack', 'umbrella',
      'handbag', 'tie', 'suitcase', 'frisbee', 'skis', 'snowboard',
      'sports ball', 'kite', 'baseball bat', 'baseball glove', 'skateboard',
      'surfboard', 'tennis racket', 'bottle', 'wine glass', 'cup', 'fork',
      'knife', 'spoon', 'bowl', 'banana', 'apple', 'sandwich', 'orange',
      'broccoli', 'carrot', 'hot dog', 'pizza', 'donut', 'cake', 'chair',
      'couch', 'potted plant', 'bed', 'dining table', 'toilet', 'tv',
      'laptop', 'mouse', 'remote', 'keyboard', 'cell phone', 'microwave',
      'oven', 'toaster', 'sink', 'refrigerator', 'book', 'clock', 'vase',
      'scissors', 'teddy bear', 'hair drier', 'toothbrush',
    ];
  }

  void _onFrame(CameraImage image) {
    _frameCount++;
    // 每 3 帧推理一次
    if (_frameCount % 3 != 0 || _isDetecting || !_engine.isLoaded) return;

    _isDetecting = true;
    _processFrame(image);
  }

  Future<void> _processFrame(CameraImage image) async {
    try {
      _stopwatch.reset();
      _stopwatch.start();

      // 注意: 实际项目中此处需要将 CameraImage (YUV) 转为 JPEG/PNG bytes
      // 这里是简化版本，真机测试时需要根据平台做 YUV→RGB 转换
      final bytes = _convertCameraImage(image);
      final results = _engine.runInference(bytes);

      _stopwatch.stop();
      if (mounted) {
        setState(() {
          _detections = results;
          _inferenceMs = _stopwatch.elapsedMilliseconds.toDouble();
          _fps = 1000.0 / _stopwatch.elapsedMilliseconds;
        });
      }
    } catch (e) {
      debugPrint('推理错误: $e');
    } finally {
      _isDetecting = false;
    }
  }

  Uint8List _convertCameraImage(CameraImage image) {
    // TODO: 实现 YUV420 → JPEG 转换，Phase 1 中完善
    // 临时占位：直接拼接 planes
    return image.planes.first.bytes;
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('TFLite 实时检测 Demo'),
        backgroundColor: Colors.black87,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_cameraController!),
          CustomPaint(
            painter: DetectionPainter(
              detections: _detections,
              imageSize: Size(
                _cameraController!.value.previewSize!.height,
                _cameraController!.value.previewSize!.width,
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '推理耗时: ${_inferenceMs.toStringAsFixed(1)}ms',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  Text(
                    'FPS: ${_fps.toStringAsFixed(1)}',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  Text(
                    '检测数: ${_detections.length}',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

**Step 3: 更新 main.dart 指向 Demo 页面**

编辑 `client_flutter/lib/main.dart`：

```dart
import 'package:flutter/material.dart';
import 'demo/camera_detection_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FlyAiDemoApp());
}

class FlyAiDemoApp extends StatelessWidget {
  const FlyAiDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlyAI TFLite Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const CameraDetectionPage(),
    );
  }
}
```

**Step 4: 配置平台权限**

Android - 编辑 `client_flutter/android/app/src/main/AndroidManifest.xml`，在 `<manifest>` 下添加：

```xml
<uses-permission android:name="android.permission.CAMERA" />
```

iOS - 编辑 `client_flutter/ios/Runner/Info.plist`，在 `<dict>` 下添加：

```xml
<key>NSCameraUsageDescription</key>
<string>需要摄像头权限进行 AI 实时检测</string>
```

**Step 5: 将测试模型放入 assets**

```bash
mkdir -p client_flutter/assets/models
# 将 Task 1 转换好的 TFLite 模型复制进来
cp scripts/model_convert/yolov8n_saved_model/yolov8n_float16.tflite \
   client_flutter/assets/models/
```

在 `pubspec.yaml` 中添加 assets 声明：

```yaml
flutter:
  assets:
    - assets/models/
```

**Step 6: 真机运行验证**

```bash
cd client_flutter
flutter run --release
```

Expected: 打开摄像头，显示实时检测框和 FPS/推理耗时指标。

**Step 7: Commit**

```bash
git add client_flutter/
git commit -m "feat: add camera + TFLite real-time detection demo for Phase 0 validation"
```

---

### Task 7: 设备性能 Benchmark 工具

**Files:**
- Create: `client_flutter/lib/demo/benchmark_page.dart`

**Step 1: 创建 Benchmark 页面**

创建 `client_flutter/lib/demo/benchmark_page.dart`：

```dart
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import '../inference/tflite_engine.dart';

/// 设备推理性能 Benchmark 工具。
///
/// 对模型连续推理 N 次，统计平均耗时、最小/最大/P95 耗时，
/// 用于评估不同设备的推理能力并决定帧跳过策略。
class BenchmarkPage extends StatefulWidget {
  const BenchmarkPage({super.key});

  @override
  State<BenchmarkPage> createState() => _BenchmarkPageState();
}

class _BenchmarkPageState extends State<BenchmarkPage> {
  final TFLiteEngine _engine = TFLiteEngine();
  bool _isRunning = false;
  String _status = '点击开始运行 Benchmark';
  final _results = <String>[];

  Future<void> _runBenchmark() async {
    setState(() {
      _isRunning = true;
      _status = '正在加载模型...';
      _results.clear();
    });

    await _engine.loadModel(ModelConfig(
      modelPath: 'models/yolov8n_float16.tflite',
      labels: List.generate(80, (i) => 'class_$i'),
      inputSize: 320,
      confidenceThreshold: 0.5,
      iouThreshold: 0.45,
    ));

    setState(() => _status = '正在生成测试图像...');

    // 生成随机测试图像
    final testImage = img.Image(width: 640, height: 480);
    for (var y = 0; y < 480; y++) {
      for (var x = 0; x < 640; x++) {
        testImage.setPixelRgb(x, y, x % 256, y % 256, (x + y) % 256);
      }
    }
    final imageBytes = Uint8List.fromList(img.encodeJpg(testImage));

    const warmupRuns = 5;
    const benchmarkRuns = 50;

    setState(() => _status = '预热中 ($warmupRuns 次)...');
    for (var i = 0; i < warmupRuns; i++) {
      _engine.runInference(imageBytes);
    }

    setState(() => _status = '正在 Benchmark ($benchmarkRuns 次)...');
    final times = <double>[];
    for (var i = 0; i < benchmarkRuns; i++) {
      final sw = Stopwatch()..start();
      _engine.runInference(imageBytes);
      sw.stop();
      times.add(sw.elapsedMicroseconds / 1000.0);

      if (i % 10 == 0) {
        setState(() => _status = '进度: ${i + 1}/$benchmarkRuns');
      }
    }

    times.sort();
    final avg = times.reduce((a, b) => a + b) / times.length;
    final min = times.first;
    final max = times.last;
    final p95 = times[(times.length * 0.95).floor()];
    final theoreticalFps = 1000.0 / avg;

    String tier;
    if (avg < 30) {
      tier = '高性能 (推荐每帧推理)';
    } else if (avg < 60) {
      tier = '中等性能 (推荐每 2 帧推理)';
    } else if (avg < 100) {
      tier = '基本性能 (推荐每 3 帧推理)';
    } else {
      tier = '低性能 (推荐每 5 帧推理)';
    }

    setState(() {
      _isRunning = false;
      _status = 'Benchmark 完成';
      _results.addAll([
        '平均耗时: ${avg.toStringAsFixed(2)}ms',
        '最小耗时: ${min.toStringAsFixed(2)}ms',
        '最大耗时: ${max.toStringAsFixed(2)}ms',
        'P95 耗时: ${p95.toStringAsFixed(2)}ms',
        '理论 FPS: ${theoreticalFps.toStringAsFixed(1)}',
        '设备分档: $tier',
      ]);
    });

    _engine.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('推理性能 Benchmark')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_status, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            if (_isRunning) const LinearProgressIndicator(),
            if (_results.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              ...List.generate(
                _results.length,
                (i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(_results[i],
                      style: const TextStyle(fontSize: 16, fontFamily: 'monospace')),
                ),
              ),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isRunning ? null : _runBenchmark,
                child: const Text('开始 Benchmark'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**Step 2: Commit**

```bash
git add client_flutter/lib/demo/benchmark_page.dart
git commit -m "feat: add device inference benchmark tool for Phase 0 evaluation"
```

---

## Phase 0 验收检查清单

在进入 Phase 1 之前，确认以下全部通过：

- [ ] TFLite FP16 模型文件成功生成
- [ ] 精度对比: mAP50-95 下降 < 5%
- [ ] NMS 后处理单元测试全部通过
- [ ] 真机 Demo: 摄像头画面能显示检测框
- [ ] Benchmark: iPhone 13+ 推理 < 30ms, 中端 Android < 100ms
- [ ] 如果 Phase 0 不通过，回到设计文档评估替代方案

---

## Phase 1: 核心功能（6-8 周）

> **决策门槛**：断网状态下完成检测 → 预警 → 截图/视频 → 本地存储 → 恢复网络后同步成功。

---

### Task 8: Flutter 项目正式架构搭建

**Files:**
- Create: `client_flutter/lib/app.dart`
- Create: `client_flutter/lib/core/config/app_config.dart`
- Create: `client_flutter/lib/core/theme/app_theme.dart`
- Create: `client_flutter/lib/core/router/app_router.dart`
- Modify: `client_flutter/lib/main.dart`
- Modify: `client_flutter/pubspec.yaml`

**Step 1: 添加完整依赖到 pubspec.yaml**

```yaml
dependencies:
  flutter:
    sdk: flutter
  # 状态管理
  flutter_riverpod: ^2.5.0
  riverpod_annotation: ^2.3.0
  # 路由
  go_router: ^14.0.0
  # 网络
  dio: ^5.4.0
  # 本地数据库
  drift: ^2.18.0
  sqlite3_flutter_libs: ^0.5.0
  # 推理
  tflite_flutter: ^0.11.0
  camera: ^0.11.0
  image: ^4.2.0
  # 工具
  path_provider: ^2.1.0
  connectivity_plus: ^6.0.0
  crypto: ^3.0.0
  path: ^1.9.0
  shared_preferences: ^2.3.0
  local_auth: ^2.2.0
  intl: ^0.19.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  riverpod_generator: ^2.4.0
  build_runner: ^2.4.0
  drift_dev: ^2.18.0
  mockito: ^5.4.0
  build_verify: ^3.1.0
```

**Step 2: 创建应用配置**

创建 `client_flutter/lib/core/config/app_config.dart`：

```dart
/// 应用全局配置。
class AppConfig {
  static const String appName = 'FlyAI';
  static const String apiBaseUrl = 'https://api.flyai.com/api/v1';
  static const String devApiBaseUrl = 'http://localhost:8000/api/v1';

  static const int syncIntervalSeconds = 30;
  static const int maxRetryCount = 10;
  static const int maxLocalStorageMB = 1024;

  static const int defaultInputSize = 320;
  static const double defaultConfidenceThreshold = 0.5;
  static const double defaultIouThreshold = 0.45;

  static const int ringBufferSeconds = 5;
  static const int videoRecordAfterAlertSeconds = 10;
  static const int alertDebounceDurationSeconds = 30;
}
```

**Step 3: 创建主题**

创建 `client_flutter/lib/core/theme/app_theme.dart`：

```dart
import 'package:flutter/material.dart';

/// 应用主题定义。
class AppTheme {
  static ThemeData get light => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

  static ThemeData get dark => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
}
```

**Step 4: 创建路由配置**

创建 `client_flutter/lib/core/router/app_router.dart`：

```dart
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_page.dart';
import '../../features/detection/presentation/detection_page.dart';
import '../../features/alert/presentation/alert_list_page.dart';
import '../../features/home/presentation/home_page.dart';

/// 应用路由配置。
GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/home', builder: (_, __) => const HomePage()),
      GoRoute(path: '/detection', builder: (_, __) => const DetectionPage()),
      GoRoute(path: '/alerts', builder: (_, __) => const AlertListPage()),
    ],
  );
}
```

**Step 5: 创建 App 入口和占位页面**

创建 `client_flutter/lib/app.dart`：

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class FlyAiApp extends StatelessWidget {
  const FlyAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = createRouter();

    return ProviderScope(
      child: MaterialApp.router(
        title: 'FlyAI',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        routerConfig: router,
      ),
    );
  }
}
```

创建占位页面（后续 Task 中逐步实现）：
- `client_flutter/lib/features/auth/presentation/login_page.dart`
- `client_flutter/lib/features/home/presentation/home_page.dart`
- `client_flutter/lib/features/detection/presentation/detection_page.dart`
- `client_flutter/lib/features/alert/presentation/alert_list_page.dart`

每个占位页面格式如下（以 login_page.dart 为例）：

```dart
import 'package:flutter/material.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('LoginPage - TODO')),
    );
  }
}
```

更新 `client_flutter/lib/main.dart`：

```dart
import 'package:flutter/material.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FlyAiApp());
}
```

**Step 6: 验证编译**

```bash
cd client_flutter
flutter pub get
flutter analyze
flutter test
```

Expected: 0 issues，tests pass。

**Step 7: Commit**

```bash
git add client_flutter/
git commit -m "feat: set up Flutter project architecture with Riverpod, GoRouter, and theme"
```

---

### Task 9: 网络层 (Dio + JWT 拦截器)

**Files:**
- Create: `client_flutter/lib/core/network/api_client.dart`
- Create: `client_flutter/lib/core/network/auth_interceptor.dart`
- Create: `client_flutter/lib/core/network/api_exception.dart`
- Create: `client_flutter/test/core/network/auth_interceptor_test.dart`

**Step 1: 编写 Auth 拦截器测试**

创建 `client_flutter/test/core/network/auth_interceptor_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:client_flutter/core/network/auth_interceptor.dart';

void main() {
  group('TokenStorage', () {
    late TokenStorage storage;

    setUp(() {
      storage = TokenStorage();
    });

    test('初始状态 token 为 null', () {
      expect(storage.accessToken, isNull);
    });

    test('保存和读取 token', () {
      storage.setToken('test_token_123');
      expect(storage.accessToken, 'test_token_123');
    });

    test('清除 token', () {
      storage.setToken('test_token_123');
      storage.clear();
      expect(storage.accessToken, isNull);
    });

    test('hasToken 正确反映状态', () {
      expect(storage.hasToken, isFalse);
      storage.setToken('token');
      expect(storage.hasToken, isTrue);
      storage.clear();
      expect(storage.hasToken, isFalse);
    });
  });
}
```

**Step 2: 运行测试，确认失败**

```bash
cd client_flutter
flutter test test/core/network/auth_interceptor_test.dart
```

Expected: FAIL。

**Step 3: 实现网络层**

创建 `client_flutter/lib/core/network/api_exception.dart`：

```dart
/// API 请求异常。
class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final String? errorCode;

  const ApiException({
    this.statusCode,
    required this.message,
    this.errorCode,
  });

  @override
  String toString() => 'ApiException($statusCode, $message)';
}
```

创建 `client_flutter/lib/core/network/auth_interceptor.dart`：

```dart
import 'package:dio/dio.dart';

/// JWT Token 存储。
class TokenStorage {
  String? _accessToken;

  String? get accessToken => _accessToken;
  bool get hasToken => _accessToken != null && _accessToken!.isNotEmpty;

  void setToken(String token) => _accessToken = token;
  void clear() => _accessToken = null;
}

/// Dio JWT 认证拦截器。
///
/// 自动在请求头中添加 Bearer Token，
/// 收到 401 响应时清除本地 Token。
class AuthInterceptor extends Interceptor {
  final TokenStorage tokenStorage;
  final void Function()? onUnauthorized;

  AuthInterceptor({
    required this.tokenStorage,
    this.onUnauthorized,
  });

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (tokenStorage.hasToken) {
      options.headers['Authorization'] = 'Bearer ${tokenStorage.accessToken}';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      tokenStorage.clear();
      onUnauthorized?.call();
    }
    handler.next(err);
  }
}
```

创建 `client_flutter/lib/core/network/api_client.dart`：

```dart
import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'api_exception.dart';
import 'auth_interceptor.dart';

/// 封装 Dio 的 API 客户端。
///
/// 提供统一的错误处理、Token 注入和响应解析。
class ApiClient {
  late final Dio _dio;
  final TokenStorage tokenStorage;

  ApiClient({
    required this.tokenStorage,
    String? baseUrl,
    void Function()? onUnauthorized,
  }) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(AuthInterceptor(
      tokenStorage: tokenStorage,
      onUnauthorized: onUnauthorized,
    ));
  }

  /// 发送 GET 请求。
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _dio.get(path, queryParameters: queryParams);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 发送 POST 请求。
  Future<Map<String, dynamic>> post(
    String path, {
    Object? data,
  }) async {
    try {
      final response = await _dio.post(path, data: data);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// 上传文件。
  Future<Map<String, dynamic>> uploadFile(
    String path, {
    required String filePath,
    required String fieldName,
    Map<String, dynamic>? extraFields,
  }) async {
    try {
      final formData = FormData.fromMap({
        fieldName: await MultipartFile.fromFile(filePath),
        ...?extraFields,
      });
      final response = await _dio.post(path, data: formData);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  ApiException _handleError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const ApiException(message: '网络请求超时');
    }
    if (e.type == DioExceptionType.connectionError) {
      return const ApiException(message: '网络连接失败');
    }
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      return ApiException(
        statusCode: e.response?.statusCode,
        message: data['detail']?.toString() ?? '请求失败',
        errorCode: data['error_code']?.toString(),
      );
    }
    return ApiException(
      statusCode: e.response?.statusCode,
      message: '请求失败: ${e.message}',
    );
  }
}
```

**Step 4: 运行测试，确认通过**

```bash
cd client_flutter
flutter test test/core/network/auth_interceptor_test.dart -v
```

Expected: All tests PASS。

**Step 5: Commit**

```bash
git add client_flutter/lib/core/network/ client_flutter/test/core/network/
git commit -m "feat: implement API client with Dio, JWT auth interceptor, and error handling"
```

---

### Task 10: 本地数据库 (drift)

**Files:**
- Create: `client_flutter/lib/core/storage/database.dart`
- Create: `client_flutter/lib/core/storage/tables.dart`
- Create: `client_flutter/test/core/storage/database_test.dart`

**Step 1: 定义数据库表**

创建 `client_flutter/lib/core/storage/tables.dart`：

```dart
import 'package:drift/drift.dart';

/// 预警记录表。
class AlertRecords extends Table {
  IntColumn get id => integer()();
  IntColumn get missionId => integer().nullable()();
  IntColumn get deviceId => integer()();
  TextColumn get alertType => text().withLength(max: 50)();
  IntColumn get alertLevel => integer().withDefault(const Constant(1))();
  RealColumn get confidence => real()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  RealColumn get altitude => real().nullable()();
  TextColumn get snapshotPath => text().nullable()();
  TextColumn get videoClipPath => text().nullable()();
  IntColumn get isFalseAlarm => integer().withDefault(const Constant(0))();
  IntColumn get syncStatus => integer().withDefault(const Constant(0))();
  TextColumn get syncDetail => text().nullable()();
  IntColumn get serverId => integer().nullable()();
  DateTimeColumn get alertTime => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// 检测模板表。
class DetectionTemplates extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text().withLength(max: 100)();
  TextColumn get description => text().nullable()();
  IntColumn get modelId => integer().nullable()();
  IntColumn get status => integer().withDefault(const Constant(1))();
  TextColumn get targetsJson => text().withDefault(const Constant('[]'))();
  TextColumn get rulesJson => text().withDefault(const Constant('[]'))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// 设备缓存表。
class Devices extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text().withLength(max: 100)();
  TextColumn get deviceType => text().withLength(max: 20)();
  IntColumn get status => integer().withDefault(const Constant(1))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// 模型清单表。
class ModelManifests extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text().withLength(max: 100)();
  TextColumn get version => text().withLength(max: 50)();
  TextColumn get filePath => text()();
  IntColumn get fileSize => integer()();
  TextColumn get fileMd5 => text().withLength(max: 32)();
  TextColumn get labelsJson => text().withDefault(const Constant('[]'))();
  IntColumn get isActive => integer().withDefault(const Constant(0))();
  DateTimeColumn get downloadedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// 同步队列表。
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get action => text().withLength(max: 50)();
  TextColumn get payloadJson => text()();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextRetryAt => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
```

**Step 2: 创建数据库类**

创建 `client_flutter/lib/core/storage/database.dart`：

```dart
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables.dart';

part 'database.g.dart';

/// 应用本地数据库。
///
/// 使用 drift (SQLite) 实现离线存储，包含预警记录、检测模板、
/// 设备缓存、模型清单和同步队列。
@DriftDatabase(tables: [
  AlertRecords,
  DetectionTemplates,
  Devices,
  ModelManifests,
  SyncQueue,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  // --- AlertRecords ---

  /// 插入预警记录。
  Future<int> insertAlert(AlertRecordsCompanion alert) =>
      into(alertRecords).insert(alert);

  /// 查询未同步的预警记录。
  Future<List<AlertRecord>> getUnsyncedAlerts() =>
      (select(alertRecords)..where((t) => t.syncStatus.equals(0))).get();

  /// 更新预警同步状态。
  Future<bool> updateAlertSyncStatus(int id, int status, {int? serverId}) =>
      (update(alertRecords)..where((t) => t.id.equals(id))).write(
        AlertRecordsCompanion(
          syncStatus: Value(status),
          serverId: Value(serverId),
        ),
      ).then((rows) => rows > 0);

  // --- SyncQueue ---

  /// 添加同步任务。
  Future<int> addSyncTask(SyncQueueCompanion task) =>
      into(syncQueue).insert(task);

  /// 获取待处理的同步任务（按优先级降序）。
  Future<List<SyncQueueData>> getPendingTasks({int limit = 10}) =>
      (select(syncQueue)
            ..where((t) => t.status.equals('pending'))
            ..orderBy([(t) => OrderingTerm.desc(t.priority)])
            ..limit(limit))
          .get();

  /// 更新同步任务状态。
  Future<bool> updateTaskStatus(int id, String status, {int? retryCount}) =>
      (update(syncQueue)..where((t) => t.id.equals(id))).write(
        SyncQueueCompanion(
          status: Value(status),
          retryCount: Value.absentIfNull(retryCount),
        ),
      ).then((rows) => rows > 0);

  // --- ModelManifests ---

  /// 获取当前激活的模型。
  Future<ModelManifest?> getActiveModel() =>
      (select(modelManifests)..where((t) => t.isActive.equals(1)))
          .getSingleOrNull();

  /// 保存模型记录。
  Future<int> upsertModel(ModelManifestsCompanion model) =>
      into(modelManifests).insertOnConflictUpdate(model);

  // --- DetectionTemplates ---

  /// 获取所有启用的检测模板。
  Future<List<DetectionTemplate>> getActiveTemplates() =>
      (select(detectionTemplates)..where((t) => t.status.equals(1))).get();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'flyai.db'));
    return NativeDatabase.createInBackground(file);
  });
}
```

**Step 3: 生成 drift 代码**

```bash
cd client_flutter
dart run build_runner build --delete-conflicting-outputs
```

Expected: 生成 `database.g.dart` 文件。

**Step 4: 编写数据库测试**

创建 `client_flutter/test/core/storage/database_test.dart`：

```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:client_flutter/core/storage/database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('AlertRecords', () {
    test('插入和查询预警记录', () async {
      await db.insertAlert(AlertRecordsCompanion.insert(
        id: const Value(1001),
        deviceId: 100,
        alertType: 'person',
        confidence: 0.95,
        alertTime: DateTime.now(),
      ));

      final unsynced = await db.getUnsyncedAlerts();
      expect(unsynced.length, 1);
      expect(unsynced.first.alertType, 'person');
      expect(unsynced.first.syncStatus, 0);
    });

    test('更新同步状态', () async {
      await db.insertAlert(AlertRecordsCompanion.insert(
        id: const Value(1002),
        deviceId: 100,
        alertType: 'car',
        confidence: 0.8,
        alertTime: DateTime.now(),
      ));

      final updated = await db.updateAlertSyncStatus(1002, 1, serverId: 9999);
      expect(updated, isTrue);

      final unsynced = await db.getUnsyncedAlerts();
      expect(unsynced, isEmpty);
    });
  });

  group('SyncQueue', () {
    test('添加和查询同步任务', () async {
      await db.addSyncTask(SyncQueueCompanion.insert(
        action: 'upload_snapshot',
        payloadJson: '{"alert_id": 1001}',
        priority: const Value(1),
      ));

      final tasks = await db.getPendingTasks();
      expect(tasks.length, 1);
      expect(tasks.first.action, 'upload_snapshot');
    });
  });
}
```

**Step 5: 运行测试**

```bash
cd client_flutter
flutter test test/core/storage/database_test.dart -v
```

Expected: All tests PASS。

**Step 6: Commit**

```bash
git add client_flutter/lib/core/storage/ client_flutter/test/core/storage/
git commit -m "feat: implement local database with drift for offline storage"
```

---

### Task 11: 模型管理器（下载、缓存、加载）

**Files:**
- Create: `client_flutter/lib/inference/model_manager.dart`
- Create: `client_flutter/test/inference/model_manager_test.dart`

**Step 1: 编写模型管理器测试**

创建 `client_flutter/test/inference/model_manager_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:client_flutter/inference/model_manager.dart';

void main() {
  group('ModelManifestEntry', () {
    test('从 JSON 正确解析', () {
      final json = {
        'id': 1001,
        'name': 'YOLOv8n',
        'version': 'v1.0',
        'filePath': '/models/1001.tflite',
        'fileSize': 6000000,
        'fileMd5': 'abc123',
        'labels': ['person', 'car'],
        'isActive': true,
      };

      final entry = ModelManifestEntry.fromJson(json);
      expect(entry.id, 1001);
      expect(entry.name, 'YOLOv8n');
      expect(entry.labels, ['person', 'car']);
      expect(entry.isActive, isTrue);
    });

    test('toJson 和 fromJson 互逆', () {
      final original = ModelManifestEntry(
        id: 1001,
        name: 'YOLOv8n',
        version: 'v1.0',
        filePath: '/models/1001.tflite',
        fileSize: 6000000,
        fileMd5: 'abc123',
        labels: ['person', 'car'],
        isActive: true,
      );

      final json = original.toJson();
      final restored = ModelManifestEntry.fromJson(json);
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.labels, original.labels);
    });
  });
}
```

**Step 2: 运行测试，确认失败**

```bash
cd client_flutter
flutter test test/inference/model_manager_test.dart
```

Expected: FAIL。

**Step 3: 实现模型管理器**

创建 `client_flutter/lib/inference/model_manager.dart`：

```dart
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// 模型清单条目。
class ModelManifestEntry {
  final int id;
  final String name;
  final String version;
  final String filePath;
  final int fileSize;
  final String fileMd5;
  final List<String> labels;
  final bool isActive;

  ModelManifestEntry({
    required this.id,
    required this.name,
    required this.version,
    required this.filePath,
    required this.fileSize,
    required this.fileMd5,
    required this.labels,
    required this.isActive,
  });

  factory ModelManifestEntry.fromJson(Map<String, dynamic> json) {
    return ModelManifestEntry(
      id: json['id'] as int,
      name: json['name'] as String,
      version: json['version'] as String,
      filePath: json['filePath'] as String,
      fileSize: json['fileSize'] as int,
      fileMd5: json['fileMd5'] as String,
      labels: List<String>.from(json['labels'] as List),
      isActive: json['isActive'] as bool,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'version': version,
        'filePath': filePath,
        'fileSize': fileSize,
        'fileMd5': fileMd5,
        'labels': labels,
        'isActive': isActive,
      };
}

/// 端侧模型管理器。
///
/// 负责模型的下载、MD5 校验、本地缓存和加载。
/// 模型文件存储在 App Sandbox 的 models/ 目录。
class ModelManager {
  final Dio _dio;
  String? _modelsDir;

  ModelManager({required Dio dio}) : _dio = dio;

  /// 获取模型存储目录。
  Future<String> get modelsDir async {
    if (_modelsDir != null) return _modelsDir!;
    final appDir = await getApplicationDocumentsDirectory();
    _modelsDir = p.join(appDir.path, 'models');
    await Directory(_modelsDir!).create(recursive: true);
    return _modelsDir!;
  }

  /// 检查模型是否已下载到本地。
  Future<bool> isModelDownloaded(int modelId) async {
    final dir = await modelsDir;
    final file = File(p.join(dir, '$modelId.tflite'));
    return file.exists();
  }

  /// 下载模型文件。
  ///
  /// [downloadUrl] 是 MinIO 预签名下载链接。
  /// [modelId] 用于本地文件命名。
  /// [expectedMd5] 用于下载后完整性校验。
  /// [onProgress] 下载进度回调 (0.0-1.0)。
  Future<String> downloadModel({
    required String downloadUrl,
    required int modelId,
    required String expectedMd5,
    void Function(double progress)? onProgress,
  }) async {
    final dir = await modelsDir;
    final filePath = p.join(dir, '$modelId.tflite');
    final tempPath = '$filePath.tmp';

    await _dio.download(
      downloadUrl,
      tempPath,
      onReceiveProgress: (received, total) {
        if (total > 0) onProgress?.call(received / total);
      },
    );

    final tempFile = File(tempPath);
    final bytes = await tempFile.readAsBytes();
    final actualMd5 = md5.convert(bytes).toString();

    if (actualMd5 != expectedMd5) {
      await tempFile.delete();
      throw Exception(
        '模型文件 MD5 校验失败: expected=$expectedMd5, actual=$actualMd5',
      );
    }

    await tempFile.rename(filePath);
    return filePath;
  }

  /// 删除本地模型文件。
  Future<void> deleteModel(int modelId) async {
    final dir = await modelsDir;
    final file = File(p.join(dir, '$modelId.tflite'));
    if (await file.exists()) await file.delete();
  }

  /// 获取本地模型文件路径。
  Future<String?> getModelPath(int modelId) async {
    final dir = await modelsDir;
    final file = File(p.join(dir, '$modelId.tflite'));
    return await file.exists() ? file.path : null;
  }
}
```

**Step 4: 运行测试，确认通过**

```bash
cd client_flutter
flutter test test/inference/model_manager_test.dart -v
```

Expected: All tests PASS。

**Step 5: Commit**

```bash
git add client_flutter/lib/inference/model_manager.dart client_flutter/test/inference/
git commit -m "feat: implement model manager with download, MD5 verification, and local cache"
```

---

### Task 12: 同步引擎

**Files:**
- Create: `client_flutter/lib/sync/sync_engine.dart`
- Create: `client_flutter/test/sync/sync_engine_test.dart`

**Step 1: 编写同步引擎测试**

创建 `client_flutter/test/sync/sync_engine_test.dart`：

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:client_flutter/sync/sync_engine.dart';

void main() {
  group('RetryPolicy', () {
    test('指数退避计算正确', () {
      final policy = RetryPolicy();

      expect(policy.getDelay(0).inSeconds, 5);
      expect(policy.getDelay(1).inSeconds, 15);
      expect(policy.getDelay(2).inSeconds, 45);
      expect(policy.getDelay(3).inSeconds, 120);
      expect(policy.getDelay(4).inSeconds, 300);
    });

    test('超过最大重试次数时返回 null', () {
      final policy = RetryPolicy(maxRetries: 3);
      expect(policy.getDelay(3), isNull);
    });

    test('延迟不超过最大值', () {
      final policy = RetryPolicy();
      final delay = policy.getDelay(9);
      expect(delay, isNotNull);
      expect(delay!.inSeconds, lessThanOrEqualTo(300));
    });
  });
}
```

**Step 2: 运行测试，确认失败**

```bash
cd client_flutter
flutter test test/sync/sync_engine_test.dart
```

Expected: FAIL。

**Step 3: 实现同步引擎**

创建 `client_flutter/lib/sync/sync_engine.dart`：

```dart
import 'dart:async';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../core/storage/database.dart';

/// 重试策略：指数退避。
class RetryPolicy {
  final int maxRetries;
  static const _delays = [5, 15, 45, 120, 300]; // 秒

  const RetryPolicy({this.maxRetries = 10});

  /// 计算第 [attempt] 次重试的延迟。超过最大次数返回 null。
  Duration? getDelay(int attempt) {
    if (attempt >= maxRetries) return null;
    final idx = min(attempt, _delays.length - 1);
    return Duration(seconds: _delays[idx]);
  }
}

/// 数据同步引擎。
///
/// 负责将端侧离线产生的预警记录、截图、视频等数据
/// 同步到后端服务器。支持断网自动暂停、恢复网络自动重试、
/// 指数退避重试策略。
class SyncEngine {
  final AppDatabase _db;
  final ApiClient _apiClient;
  final RetryPolicy _retryPolicy;

  Timer? _periodicTimer;
  StreamSubscription? _connectivitySub;
  bool _isSyncing = false;

  SyncEngine({
    required AppDatabase db,
    required ApiClient apiClient,
    RetryPolicy retryPolicy = const RetryPolicy(),
  })  : _db = db,
        _apiClient = apiClient,
        _retryPolicy = retryPolicy;

  /// 启动同步引擎。
  ///
  /// 监听网络状态变化，在线时定时同步。
  void start() {
    _connectivitySub = Connectivity()
        .onConnectivityChanged
        .listen((results) {
      final isOnline = results.any((r) => r != ConnectivityResult.none);
      if (isOnline) syncNow();
    });

    _periodicTimer = Timer.periodic(
      const Duration(seconds: AppConfig.syncIntervalSeconds),
      (_) => syncNow(),
    );
  }

  /// 立即触发一次同步。
  Future<void> syncNow() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final tasks = await _db.getPendingTasks(limit: 10);
      for (final task in tasks) {
        await _processTask(task);
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _processTask(SyncQueueData task) async {
    try {
      switch (task.action) {
        case 'upload_alert':
          await _uploadAlert(task);
          break;
        case 'upload_snapshot':
          await _uploadSnapshot(task);
          break;
        case 'upload_video':
          await _uploadVideo(task);
          break;
        default:
          await _db.updateTaskStatus(task.id, 'failed');
          return;
      }
      await _db.updateTaskStatus(task.id, 'done');
    } catch (e) {
      final nextDelay = _retryPolicy.getDelay(task.retryCount);
      if (nextDelay == null) {
        await _db.updateTaskStatus(task.id, 'failed');
      } else {
        await _db.updateTaskStatus(
          task.id,
          'pending',
          retryCount: task.retryCount + 1,
        );
      }
    }
  }

  Future<void> _uploadAlert(SyncQueueData task) async {
    await _apiClient.post('/alerts/batch', data: task.payloadJson);
  }

  Future<void> _uploadSnapshot(SyncQueueData task) async {
    // TODO: 解析 payload 中的 file_path，调用文件上传 API
    await _apiClient.post('/upload/snapshot', data: task.payloadJson);
  }

  Future<void> _uploadVideo(SyncQueueData task) async {
    // TODO: 实现断点续传逻辑
    await _apiClient.post('/upload/video-clip', data: task.payloadJson);
  }

  /// 停止同步引擎。
  void stop() {
    _periodicTimer?.cancel();
    _connectivitySub?.cancel();
    _periodicTimer = null;
    _connectivitySub = null;
  }
}
```

**Step 4: 运行测试，确认通过**

```bash
cd client_flutter
flutter test test/sync/sync_engine_test.dart -v
```

Expected: All tests PASS。

**Step 5: Commit**

```bash
git add client_flutter/lib/sync/ client_flutter/test/sync/
git commit -m "feat: implement sync engine with retry policy and connectivity monitoring"
```

---

### Task 13: 认证模块（登录页 + JWT 存储）

**Files:**
- Modify: `client_flutter/lib/features/auth/presentation/login_page.dart`
- Create: `client_flutter/lib/features/auth/data/auth_repository.dart`

**Step 1: 实现认证仓库**

创建 `client_flutter/lib/features/auth/data/auth_repository.dart`：

```dart
import '../../../core/network/api_client.dart';
import '../../../core/network/auth_interceptor.dart';

/// 认证仓库，处理登录/登出逻辑。
class AuthRepository {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  AuthRepository({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  })  : _apiClient = apiClient,
        _tokenStorage = tokenStorage;

  bool get isLoggedIn => _tokenStorage.hasToken;

  /// 账号密码登录。
  ///
  /// 成功后将 JWT Token 存储到本地。
  Future<void> login(String username, String password) async {
    final response = await _apiClient.post('/auth/login', data: {
      'username': username,
      'password': password,
    });
    final token = response['data']['access_token'] as String;
    _tokenStorage.setToken(token);
  }

  /// 登出，清除本地 Token。
  void logout() {
    _tokenStorage.clear();
  }
}
```

**Step 2: 实现登录页面 UI**

编辑 `client_flutter/lib/features/auth/presentation/login_page.dart`：

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// 登录页面。
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      // TODO: 接入 AuthRepository
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('登录失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.flight,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'FlyAI',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 48),
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: '用户名',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? '请输入用户名' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: '密码',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? '请输入密码' : null,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('登录'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

**Step 3: 验证编译**

```bash
cd client_flutter
flutter analyze
```

Expected: 0 issues。

**Step 4: Commit**

```bash
git add client_flutter/lib/features/auth/
git commit -m "feat: implement login page UI and auth repository"
```

---

### Task 14: 预警记录页面

**Files:**
- Modify: `client_flutter/lib/features/alert/presentation/alert_list_page.dart`
- Create: `client_flutter/lib/features/alert/presentation/alert_detail_page.dart`
- Create: `client_flutter/lib/features/alert/data/alert_repository.dart`

**Step 1: 实现预警仓库**

创建 `client_flutter/lib/features/alert/data/alert_repository.dart`：

```dart
import '../../../core/storage/database.dart';

/// 预警记录仓库。
///
/// 优先从本地数据库查询，同时支持从后端拉取历史数据。
class AlertRepository {
  final AppDatabase _db;

  AlertRepository({required AppDatabase db}) : _db = db;

  /// 查询本地预警记录。
  Future<List<AlertRecord>> getLocalAlerts({int limit = 50, int offset = 0}) {
    return (_db.select(_db.alertRecords)
          ..orderBy([(t) => OrderingTerm.desc(t.alertTime)])
          ..limit(limit, offset: offset))
        .get();
  }

  /// 保存端侧检测产生的预警到本地。
  Future<void> saveLocalAlert({
    required int id,
    required int deviceId,
    required String alertType,
    required int alertLevel,
    required double confidence,
    required DateTime alertTime,
    double? latitude,
    double? longitude,
    double? altitude,
    String? snapshotPath,
    String? videoClipPath,
    int? missionId,
  }) async {
    await _db.insertAlert(AlertRecordsCompanion.insert(
      id: Value(id),
      deviceId: deviceId,
      alertType: alertType,
      alertLevel: Value(alertLevel),
      confidence: confidence,
      alertTime: alertTime,
      latitude: Value(latitude),
      longitude: Value(longitude),
      altitude: Value(altitude),
      snapshotPath: Value(snapshotPath),
      videoClipPath: Value(videoClipPath),
      missionId: Value(missionId),
    ));
  }
}
```

**Step 2: 实现预警列表页**

编辑 `client_flutter/lib/features/alert/presentation/alert_list_page.dart`：

```dart
import 'package:flutter/material.dart';

/// 预警记录列表页面。
class AlertListPage extends StatelessWidget {
  const AlertListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('预警记录')),
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: 0, // TODO: 接入 AlertRepository
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.warning_amber, color: Colors.orange),
              title: const Text('检测类型'),
              subtitle: const Text('时间'),
              trailing: const Text('置信度'),
            ),
          );
        },
      ),
    );
  }
}
```

**Step 3: Commit**

```bash
git add client_flutter/lib/features/alert/
git commit -m "feat: implement alert repository and alert list page"
```

---

## Phase 1 验收检查清单

- [ ] `flutter analyze` 0 issues
- [ ] 所有单元测试通过 (`flutter test`)
- [ ] 登录页面可正常展示
- [ ] 摄像头 + TFLite 实时推理在真机运行
- [ ] 预警检测 → 截图 → 写入本地 SQLite → 显示在列表
- [ ] 断网 → 预警正常工作 → 恢复网络 → 同步成功
- [ ] 模型下载 → MD5 校验 → 加载推理 流程通过

---

## 后续 Phase

Phase 2（完整功能）和 Phase 3（上线优化）的实施计划将在 Phase 1 验收通过后编写，包括：
- 模型广场（浏览/上传/下载/审核）
- 飞行任务模块
- 报告模块
- 通知设置
- 断点续传
- 视频录制完善
- 性能调优与各机型适配
- App Store / Play Store 提审
