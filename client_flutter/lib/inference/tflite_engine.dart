import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'detection_result.dart';
import 'post_processor.dart';

/// TFLite 模型配置，包含模型路径、标签、输入尺寸及后处理阈值。
class ModelConfig {
    /// 模型文件的 asset 路径。
    final String modelPath;

    /// 类别标签列表，索引对应模型输出的类别编号。
    final List<String> labels;

    /// 模型输入的正方形尺寸（像素）。
    final int inputSize;

    /// 置信度阈值，低于此值的检测将被过滤，默认 0.5。
    final double confidenceThreshold;

    /// IoU 阈值，NMS 中高于此值的重叠框将被抑制，默认 0.45。
    final double iouThreshold;

    /// 创建模型配置。
    ///
    /// [modelPath] 模型 asset 路径。
    /// [labels] 类别标签列表，不可为空。
    /// [inputSize] 输入尺寸，必须大于 0。
    /// [confidenceThreshold] 置信度阈值。
    /// [iouThreshold] IoU 阈值。
    ModelConfig({
        required this.modelPath,
        required this.labels,
        required this.inputSize,
        this.confidenceThreshold = 0.5,
        this.iouThreshold = 0.45,
    }) {
        if (inputSize <= 0) {
            throw ArgumentError('inputSize must be > 0, got $inputSize');
        }
        if (labels.isEmpty) {
            throw ArgumentError('labels cannot be empty');
        }
    }
}

/// 图像预处理器，将原始图像转换为模型输入 Tensor。
class ImagePreprocessor {
    /// 将像素值归一化到 0.0-1.0 范围。
    ///
    /// [value] 原始像素值（0-255）。
    /// 返回归一化后的浮点数。
    static double normalizePixel(int value) => value / 255.0;

    /// 预处理图像为模型输入 Tensor。
    ///
    /// 将图像缩放到 [inputSize] x [inputSize]，
    /// 并转换为 [1, inputSize, inputSize, 3] 的 Float32 张量，
    /// RGB 值归一化到 0.0-1.0。
    ///
    /// [image] 待处理的图像。
    /// [inputSize] 模型输入的正方形尺寸。
    /// 返回 Float32List 格式的输入张量。
    static Float32List preprocessImage(img.Image image, int inputSize) {
        final resized = img.copyResize(
            image,
            width: inputSize,
            height: inputSize,
            interpolation: img.Interpolation.linear,
        );

        final buffer = Float32List(1 * inputSize * inputSize * 3);
        var offset = 0;
        for (var y = 0; y < inputSize; y++) {
            for (var x = 0; x < inputSize; x++) {
                final pixel = resized.getPixel(x, y);
                buffer[offset++] = normalizePixel(pixel.r.toInt());
                buffer[offset++] = normalizePixel(pixel.g.toInt());
                buffer[offset++] = normalizePixel(pixel.b.toInt());
            }
        }

        return buffer;
    }
}

/// TFLite 推理引擎，封装模型加载、图像预处理和推理执行。
class TFLiteEngine {
    Interpreter? _interpreter;
    ModelConfig? _config;
    bool _isLoaded = false;

    /// 模型是否已加载就绪。
    bool get isLoaded => _isLoaded;

    /// 当前模型配置，未加载时为 null。
    ModelConfig? get config => _config;

    /// 从 asset 加载 TFLite 模型。
    ///
    /// [config] 模型配置。
    /// [useGpuDelegate] 是否启用 GPU 委托加速，默认 false。
    Future<void> loadModel(
        ModelConfig config, {
        bool useGpuDelegate = false,
    }) async {
        dispose();

        final options = InterpreterOptions();
        if (useGpuDelegate) {
            options.addDelegate(GpuDelegateV2());
        }

        _interpreter = await Interpreter.fromAsset(
            config.modelPath,
            options: options,
        );
        _config = config;
        _isLoaded = true;
    }

    /// 对图像字节执行目标检测推理。
    ///
    /// 解码图像 -> 预处理 -> 运行推理 -> 后处理。
    ///
    /// [imageBytes] PNG/JPEG 格式的图像字节数据。
    /// 返回检测结果列表。
    /// 若模型未加载则抛出 [StateError]。
    List<DetectionResult> runInference(Uint8List imageBytes) {
        if (!_isLoaded || _interpreter == null || _config == null) {
            throw StateError('Model not loaded. Call loadModel() first.');
        }

        final config = _config!;
        final interpreter = _interpreter!;

        final image = img.decodeImage(imageBytes);
        if (image == null) {
            throw ArgumentError('Failed to decode image bytes');
        }

        final inputTensor = ImagePreprocessor.preprocessImage(
            image,
            config.inputSize,
        );
        final input = inputTensor.reshape([
            1,
            config.inputSize,
            config.inputSize,
            3,
        ]);

        final outputShape = interpreter.getOutputTensor(0).shape;
        final outputSize = outputShape.reduce((a, b) => a * b);
        final output = Float32List(outputSize);
        final outputMap = <int, Object>{0: output};

        interpreter.runForMultipleInputs([input], outputMap);

        // YOLOv8 输出: [1, 4+numClasses, numDetections]
        final numDetections = outputShape.last;
        final postProcessor = YoloPostProcessor(
            confidenceThreshold: config.confidenceThreshold,
            iouThreshold: config.iouThreshold,
            labels: config.labels,
        );

        return postProcessor.decodeYolov8Output(
            output.toList(),
            numDetections: numDetections,
            inputSize: config.inputSize,
        );
    }

    /// 释放推理引擎资源。
    void dispose() {
        _interpreter?.close();
        _interpreter = null;
        _config = null;
        _isLoaded = false;
    }
}
