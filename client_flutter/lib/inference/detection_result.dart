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
