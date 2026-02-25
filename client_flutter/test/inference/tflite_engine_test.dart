import 'package:flutter_test/flutter_test.dart';

import 'package:client_flutter/inference/tflite_engine.dart';

void main() {
  group('ModelConfig 验证', () {
    test('正确存储 modelPath、labels、inputSize', () {
      final config = ModelConfig(
        modelPath: 'assets/model.tflite',
        labels: ['fly', 'bee', 'wasp'],
        inputSize: 640,
      );

      expect(config.modelPath, 'assets/model.tflite');
      expect(config.labels, ['fly', 'bee', 'wasp']);
      expect(config.inputSize, 640);
      expect(config.confidenceThreshold, 0.5);
      expect(config.iouThreshold, 0.45);
    });

    test('自定义 confidenceThreshold 和 iouThreshold', () {
      final config = ModelConfig(
        modelPath: 'assets/model.tflite',
        labels: ['fly'],
        inputSize: 320,
        confidenceThreshold: 0.7,
        iouThreshold: 0.6,
      );

      expect(config.confidenceThreshold, 0.7);
      expect(config.iouThreshold, 0.6);
    });

    test('inputSize <= 0 抛出 ArgumentError', () {
      expect(
        () => ModelConfig(
          modelPath: 'assets/model.tflite',
          labels: ['fly'],
          inputSize: 0,
        ),
        throwsA(isA<ArgumentError>()),
      );

      expect(
        () => ModelConfig(
          modelPath: 'assets/model.tflite',
          labels: ['fly'],
          inputSize: -1,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('空 labels 列表抛出 ArgumentError', () {
      expect(
        () => ModelConfig(
          modelPath: 'assets/model.tflite',
          labels: [],
          inputSize: 640,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('ImagePreprocessor', () {
    test('normalizePixel(255) 返回 1.0', () {
      expect(ImagePreprocessor.normalizePixel(255), closeTo(1.0, 1e-6));
    });

    test('normalizePixel(0) 返回 0.0', () {
      expect(ImagePreprocessor.normalizePixel(0), closeTo(0.0, 1e-6));
    });

    test('normalizePixel(128) 返回 ~0.502', () {
      expect(
        ImagePreprocessor.normalizePixel(128),
        closeTo(128 / 255.0, 1e-6),
      );
    });

    test('normalizePixel 值域在 0.0-1.0 之间', () {
      for (var i = 0; i <= 255; i++) {
        final result = ImagePreprocessor.normalizePixel(i);
        expect(result, greaterThanOrEqualTo(0.0));
        expect(result, lessThanOrEqualTo(1.0));
      }
    });
  });
}
