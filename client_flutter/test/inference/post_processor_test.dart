import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:client_flutter/inference/detection_result.dart';
import 'package:client_flutter/inference/post_processor.dart';

void main() {
  final labels = ['fly', 'bee', 'wasp'];

  group('IoU 计算', () {
    late YoloPostProcessor processor;

    setUp(() {
      processor = YoloPostProcessor(
        confidenceThreshold: 0.5,
        iouThreshold: 0.5,
        labels: labels,
      );
    });

    test('完全重叠的框 IoU = 1.0', () {
      const box = Rect.fromLTWH(0.1, 0.1, 0.3, 0.3);
      expect(processor.computeIoU(box, box), closeTo(1.0, 1e-6));
    });

    test('不重叠的框 IoU = 0.0', () {
      const a = Rect.fromLTWH(0.0, 0.0, 0.1, 0.1);
      const b = Rect.fromLTWH(0.5, 0.5, 0.1, 0.1);
      expect(processor.computeIoU(a, b), closeTo(0.0, 1e-6));
    });

    test('部分重叠的框 IoU 介于 0 和 1', () {
      const a = Rect.fromLTWH(0.0, 0.0, 0.4, 0.4);
      const b = Rect.fromLTWH(0.2, 0.2, 0.4, 0.4);
      final iou = processor.computeIoU(a, b);
      expect(iou, greaterThan(0.0));
      expect(iou, lessThan(1.0));
      // intersection = 0.2 * 0.2 = 0.04
      // union = 0.16 + 0.16 - 0.04 = 0.28
      // IoU = 0.04 / 0.28 ≈ 0.1429
      expect(iou, closeTo(0.04 / 0.28, 1e-4));
    });

    test('面积为 0 的框 IoU = 0.0', () {
      const a = Rect.fromLTWH(0.0, 0.0, 0.0, 0.1);
      const b = Rect.fromLTWH(0.0, 0.0, 0.1, 0.1);
      expect(processor.computeIoU(a, b), closeTo(0.0, 1e-6));
    });
  });

  group('置信度过滤', () {
    late YoloPostProcessor processor;

    setUp(() {
      processor = YoloPostProcessor(
        confidenceThreshold: 0.5,
        iouThreshold: 0.5,
        labels: labels,
      );
    });

    test('低于阈值的检测被过滤', () {
      final detections = [
        const DetectionResult(
          boundingBox: Rect.fromLTWH(0.1, 0.1, 0.2, 0.2),
          classIndex: 0,
          className: 'fly',
          confidence: 0.8,
        ),
        const DetectionResult(
          boundingBox: Rect.fromLTWH(0.3, 0.3, 0.2, 0.2),
          classIndex: 1,
          className: 'bee',
          confidence: 0.3,
        ),
        const DetectionResult(
          boundingBox: Rect.fromLTWH(0.5, 0.5, 0.2, 0.2),
          classIndex: 2,
          className: 'wasp',
          confidence: 0.5,
        ),
      ];

      final filtered = processor.filterByConfidence(detections);

      expect(filtered.length, 2);
      expect(filtered[0].className, 'fly');
      expect(filtered[1].className, 'wasp');
    });

    test('所有检测都低于阈值则返回空列表', () {
      final detections = [
        const DetectionResult(
          boundingBox: Rect.fromLTWH(0.1, 0.1, 0.2, 0.2),
          classIndex: 0,
          className: 'fly',
          confidence: 0.1,
        ),
      ];
      expect(processor.filterByConfidence(detections), isEmpty);
    });
  });

  group('NMS', () {
    late YoloPostProcessor processor;

    setUp(() {
      processor = YoloPostProcessor(
        confidenceThreshold: 0.25,
        iouThreshold: 0.45,
        labels: labels,
      );
    });

    test('高度重叠的同类别检测合并为最高置信度的一个', () {
      final detections = [
        const DetectionResult(
          boundingBox: Rect.fromLTWH(0.1, 0.1, 0.3, 0.3),
          classIndex: 0,
          className: 'fly',
          confidence: 0.9,
        ),
        const DetectionResult(
          boundingBox: Rect.fromLTWH(0.12, 0.12, 0.3, 0.3),
          classIndex: 0,
          className: 'fly',
          confidence: 0.7,
        ),
        const DetectionResult(
          boundingBox: Rect.fromLTWH(0.11, 0.11, 0.3, 0.3),
          classIndex: 0,
          className: 'fly',
          confidence: 0.6,
        ),
      ];

      final results = processor.nms(detections);

      expect(results.length, 1);
      expect(results[0].confidence, 0.9);
    });

    test('不同类别的重叠检测不被抑制', () {
      final detections = [
        const DetectionResult(
          boundingBox: Rect.fromLTWH(0.1, 0.1, 0.3, 0.3),
          classIndex: 0,
          className: 'fly',
          confidence: 0.9,
        ),
        const DetectionResult(
          boundingBox: Rect.fromLTWH(0.1, 0.1, 0.3, 0.3),
          classIndex: 1,
          className: 'bee',
          confidence: 0.8,
        ),
      ];

      final results = processor.nms(detections);

      expect(results.length, 2);
    });

    test('不重叠的同类别检测都保留', () {
      final detections = [
        const DetectionResult(
          boundingBox: Rect.fromLTWH(0.0, 0.0, 0.1, 0.1),
          classIndex: 0,
          className: 'fly',
          confidence: 0.9,
        ),
        const DetectionResult(
          boundingBox: Rect.fromLTWH(0.8, 0.8, 0.1, 0.1),
          classIndex: 0,
          className: 'fly',
          confidence: 0.8,
        ),
      ];

      final results = processor.nms(detections);

      expect(results.length, 2);
    });
  });

  group('YOLOv8 输出解码', () {
    late YoloPostProcessor processor;
    const inputSize = 640;

    setUp(() {
      processor = YoloPostProcessor(
        confidenceThreshold: 0.5,
        iouThreshold: 0.5,
        labels: labels,
      );
    });

    test('正确解码 YOLOv8 原始输出 Tensor', () {
      // YOLOv8 output shape: [1, 4+numClasses, numDetections]
      // 3 classes, 2 detections => 7 rows, 2 cols => 14 elements (row-major)
      const numClasses = 3;
      const numDetections = 2;
      const totalRows = 4 + numClasses; // 7

      // Detection 0: cx=320,cy=320,w=64,h=64, fly=0.9, bee=0.1, wasp=0.05
      // Detection 1: cx=100,cy=200,w=50,h=80, fly=0.1, bee=0.8, wasp=0.2
      final rawOutput = List<double>.filled(totalRows * numDetections, 0.0);

      void setVal(int row, int col, double val) {
        rawOutput[row * numDetections + col] = val;
      }

      setVal(0, 0, 320); // cx
      setVal(1, 0, 320); // cy
      setVal(2, 0, 64); // w
      setVal(3, 0, 64); // h
      setVal(4, 0, 0.9); // fly
      setVal(5, 0, 0.1); // bee
      setVal(6, 0, 0.05); // wasp

      setVal(0, 1, 100); // cx
      setVal(1, 1, 200); // cy
      setVal(2, 1, 50); // w
      setVal(3, 1, 80); // h
      setVal(4, 1, 0.1); // fly
      setVal(5, 1, 0.8); // bee
      setVal(6, 1, 0.2); // wasp

      final results = processor.decodeYolov8Output(
        rawOutput,
        numDetections: numDetections,
        inputSize: inputSize,
      );

      expect(results.length, 2);

      final flyResult = results.firstWhere((r) => r.className == 'fly');
      expect(flyResult.confidence, closeTo(0.9, 1e-6));
      expect(flyResult.classIndex, 0);
      expect(flyResult.boundingBox.left, closeTo((320 - 32) / 640, 1e-4));
      expect(flyResult.boundingBox.top, closeTo((320 - 32) / 640, 1e-4));
      expect(flyResult.boundingBox.width, closeTo(64 / 640, 1e-4));
      expect(flyResult.boundingBox.height, closeTo(64 / 640, 1e-4));

      final beeResult = results.firstWhere((r) => r.className == 'bee');
      expect(beeResult.confidence, closeTo(0.8, 1e-6));
      expect(beeResult.classIndex, 1);
      expect(beeResult.boundingBox.left, closeTo((100 - 25) / 640, 1e-4));
      expect(beeResult.boundingBox.top, closeTo((200 - 40) / 640, 1e-4));
      expect(beeResult.boundingBox.width, closeTo(50 / 640, 1e-4));
      expect(beeResult.boundingBox.height, closeTo(80 / 640, 1e-4));
    });

    test('所有检测都低于置信度阈值时返回空列表', () {
      const numDetections = 1;
      const totalRows = 7;
      final rawOutput = List<double>.filled(totalRows * numDetections, 0.0);

      rawOutput[0] = 100;
      rawOutput[1] = 100;
      rawOutput[2] = 50;
      rawOutput[3] = 50;
      rawOutput[4] = 0.1;
      rawOutput[5] = 0.2;
      rawOutput[6] = 0.05;

      final results = processor.decodeYolov8Output(
        rawOutput,
        numDetections: numDetections,
        inputSize: inputSize,
      );

      expect(results, isEmpty);
    });

    test('NMS 去重同类别高重叠检测', () {
      const numDetections = 2;
      const totalRows = 7;
      final rawOutput = List<double>.filled(totalRows * numDetections, 0.0);

      void setVal(int row, int col, double val) {
        rawOutput[row * numDetections + col] = val;
      }

      setVal(0, 0, 320);
      setVal(1, 0, 320);
      setVal(2, 0, 64);
      setVal(3, 0, 64);
      setVal(4, 0, 0.9);
      setVal(5, 0, 0.0);
      setVal(6, 0, 0.0);

      setVal(0, 1, 322);
      setVal(1, 1, 322);
      setVal(2, 1, 64);
      setVal(3, 1, 64);
      setVal(4, 1, 0.7);
      setVal(5, 1, 0.0);
      setVal(6, 1, 0.0);

      final results = processor.decodeYolov8Output(
        rawOutput,
        numDetections: numDetections,
        inputSize: inputSize,
      );

      expect(results.length, 1);
      expect(results[0].confidence, closeTo(0.9, 1e-6));
    });
  });
}
