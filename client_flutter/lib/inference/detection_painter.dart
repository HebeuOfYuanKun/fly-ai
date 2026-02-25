import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'detection_result.dart';

/// 目标检测结果绘制器，在摄像头预览上绘制边界框和标签。
class DetectionPainter extends CustomPainter {
    /// 当前帧的检测结果列表。
    final List<DetectionResult> detections;

    /// 原始图像尺寸，用于坐标映射。
    final Size imageSize;

    /// 创建检测结果绘制器。
    ///
    /// [detections] 检测结果列表。
    /// [imageSize] 原始图像尺寸。
    DetectionPainter({
        required this.detections,
        required this.imageSize,
    });

    @override
    void paint(Canvas canvas, Size size) {
        final scaleX = size.width / imageSize.width;
        final scaleY = size.height / imageSize.height;

        for (final detection in detections) {
            final box = detection.boundingBox;
            final rect = Rect.fromLTWH(
                box.left * imageSize.width * scaleX,
                box.top * imageSize.height * scaleY,
                box.width * imageSize.width * scaleX,
                box.height * imageSize.height * scaleY,
            );

            final isHighConfidence = detection.confidence >= 0.7;
            final boxPaint = Paint()
                ..color = isHighConfidence ? Colors.red : Colors.green
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2.0;

            canvas.drawRect(rect, boxPaint);

            final label =
                '${detection.className} ${(detection.confidence * 100).toStringAsFixed(0)}%';
            final textPainter = TextPainter(
                text: TextSpan(
                    text: label,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        background: Paint()
                            ..color = isHighConfidence
                                ? Colors.red.withValues(alpha: 0.7)
                                : Colors.green.withValues(alpha: 0.7),
                    ),
                ),
                textDirection: ui.TextDirection.ltr,
            );
            textPainter.layout();

            final labelY = rect.top - textPainter.height;
            textPainter.paint(
                canvas,
                Offset(rect.left, labelY < 0 ? rect.top : labelY),
            );
        }
    }

    @override
    bool shouldRepaint(covariant DetectionPainter oldDelegate) {
        return oldDelegate.detections != detections;
    }
}
