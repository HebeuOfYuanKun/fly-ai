import 'dart:ui';

import 'detection_result.dart';

/// YOLOv8 模型输出后处理器，负责解码原始 Tensor、置信度过滤和 NMS。
class YoloPostProcessor {
  /// 置信度阈值，低于此值的检测将被过滤。
  final double confidenceThreshold;

  /// IoU 阈值，NMS 中高于此值的重叠框将被抑制。
  final double iouThreshold;

  /// 类别标签列表，索引对应模型输出的类别编号。
  final List<String> labels;

  const YoloPostProcessor({
    required this.confidenceThreshold,
    required this.iouThreshold,
    required this.labels,
  });

  /// 计算两个矩形的 IoU（Intersection over Union）。
  ///
  /// [a] 和 [b] 为两个矩形区域。
  /// 返回 IoU 值，范围 0.0-1.0。
  double computeIoU(Rect a, Rect b) {
    final intersection = a.intersect(b);

    if (intersection.isEmpty || intersection.width <= 0 || intersection.height <= 0) {
      return 0.0;
    }

    final intersectionArea = intersection.width * intersection.height;
    final aArea = a.width * a.height;
    final bArea = b.width * b.height;
    final unionArea = aArea + bArea - intersectionArea;

    if (unionArea <= 0) {
      return 0.0;
    }

    return intersectionArea / unionArea;
  }

  /// 根据 [confidenceThreshold] 过滤低置信度检测。
  ///
  /// [detections] 待过滤的检测列表。
  /// 返回置信度 >= 阈值的检测列表。
  List<DetectionResult> filterByConfidence(List<DetectionResult> detections) {
    return detections
        .where((d) => d.confidence >= confidenceThreshold)
        .toList();
  }

  /// 对检测结果执行按类别的非极大值抑制（NMS）。
  ///
  /// 按类别分组后，在每个类别内按置信度降序排序，
  /// 抑制与已选框 IoU 超过 [iouThreshold] 的低置信度框。
  ///
  /// [detections] 待处理的检测列表。
  /// 返回 NMS 后保留的检测列表。
  List<DetectionResult> nms(List<DetectionResult> detections) {
    final grouped = <int, List<DetectionResult>>{};
    for (final d in detections) {
      grouped.putIfAbsent(d.classIndex, () => []).add(d);
    }

    final results = <DetectionResult>[];

    for (final group in grouped.values) {
      group.sort((a, b) => b.confidence.compareTo(a.confidence));

      final kept = <DetectionResult>[];
      for (final candidate in group) {
        var suppressed = false;
        for (final selected in kept) {
          if (computeIoU(candidate.boundingBox, selected.boundingBox) > iouThreshold) {
            suppressed = true;
            break;
          }
        }
        if (!suppressed) {
          kept.add(candidate);
        }
      }

      results.addAll(kept);
    }

    return results;
  }

  /// 解码 YOLOv8 原始输出 Tensor 为检测结果列表。
  ///
  /// YOLOv8 输出格式: [1, 4+numClasses, numDetections]，行主序扁平数组。
  /// - Row 0-3: cx, cy, w, h（像素坐标）
  /// - Row 4+: 各类别置信度
  ///
  /// [rawOutput] 模型原始输出的扁平数组。
  /// [numDetections] 检测框数量（Tensor 最后一维）。
  /// [inputSize] 模型输入尺寸（像素），用于归一化坐标。
  /// 返回经过置信度过滤和 NMS 后的检测结果。
  List<DetectionResult> decodeYolov8Output(
    List<double> rawOutput, {
    required int numDetections,
    required int inputSize,
  }) {
    final numClasses = labels.length;
    final candidates = <DetectionResult>[];

    for (var i = 0; i < numDetections; i++) {
      final cx = rawOutput[0 * numDetections + i];
      final cy = rawOutput[1 * numDetections + i];
      final w = rawOutput[2 * numDetections + i];
      final h = rawOutput[3 * numDetections + i];

      var maxConf = -1.0;
      var maxClassIndex = 0;
      for (var c = 0; c < numClasses; c++) {
        final conf = rawOutput[(4 + c) * numDetections + i];
        if (conf > maxConf) {
          maxConf = conf;
          maxClassIndex = c;
        }
      }

      if (maxConf < confidenceThreshold) continue;

      final size = inputSize.toDouble();
      final left = (cx - w / 2) / size;
      final top = (cy - h / 2) / size;
      final normW = w / size;
      final normH = h / size;

      candidates.add(DetectionResult(
        boundingBox: Rect.fromLTWH(left, top, normW, normH),
        classIndex: maxClassIndex,
        className: labels[maxClassIndex],
        confidence: maxConf,
      ));
    }

    return nms(candidates);
  }
}
