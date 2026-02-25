import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../inference/detection_painter.dart';
import '../inference/detection_result.dart';
import '../inference/tflite_engine.dart';

/// COCO 数据集 80 类标签。
const List<String> _cocoLabels = [
    'person', 'bicycle', 'car', 'motorcycle', 'airplane', 'bus', 'train',
    'truck', 'boat', 'traffic light', 'fire hydrant', 'stop sign',
    'parking meter', 'bench', 'bird', 'cat', 'dog', 'horse', 'sheep', 'cow',
    'elephant', 'bear', 'zebra', 'giraffe', 'backpack', 'umbrella', 'handbag',
    'tie', 'suitcase', 'frisbee', 'skis', 'snowboard', 'sports ball', 'kite',
    'baseball bat', 'baseball glove', 'skateboard', 'surfboard',
    'tennis racket', 'bottle', 'wine glass', 'cup', 'fork', 'knife', 'spoon',
    'bowl', 'banana', 'apple', 'sandwich', 'orange', 'broccoli', 'carrot',
    'hot dog', 'pizza', 'donut', 'cake', 'chair', 'couch', 'potted plant',
    'bed', 'dining table', 'toilet', 'tv', 'laptop', 'mouse', 'remote',
    'keyboard', 'cell phone', 'microwave', 'oven', 'toaster', 'sink',
    'refrigerator', 'book', 'clock', 'vase', 'scissors', 'teddy bear',
    'hair drier', 'toothbrush',
];

/// 摄像头实时目标检测 Demo 页面。
///
/// 使用 camera 插件获取实时画面，通过 TFLite 引擎推理后，
/// 使用 [DetectionPainter] 在预览画面上绘制检测框。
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
    bool _isInitialized = false;
    String _errorMessage = '';
    int _frameCount = 0;

    double _inferenceTimeMs = 0;
    int _fps = 0;
    int _detectionCount = 0;
    DateTime _lastFpsUpdate = DateTime.now();
    int _framesSinceLastFps = 0;

    @override
    void initState() {
        super.initState();
        _initialize();
    }

    /// 初始化摄像头和 TFLite 模型。
    Future<void> _initialize() async {
        try {
            final cameras = await availableCameras();
            if (cameras.isEmpty) {
                setState(() => _errorMessage = '未找到可用摄像头');
                return;
            }

            final camera = cameras.first;
            _cameraController = CameraController(
                camera,
                ResolutionPreset.medium,
                enableAudio: false,
            );
            await _cameraController!.initialize();

            final config = ModelConfig(
                modelPath: 'models/yolov8n.tflite',
                labels: _cocoLabels,
                inputSize: 640,
            );
            await _engine.loadModel(config);

            if (mounted) {
                setState(() => _isInitialized = true);
                _cameraController!.startImageStream(_onCameraFrame);
            }
        } catch (e) {
            if (mounted) {
                setState(() => _errorMessage = '初始化失败: $e');
            }
        }
    }

    /// 处理摄像头帧回调，每 3 帧执行一次推理。
    void _onCameraFrame(CameraImage image) {
        _frameCount++;
        if (_frameCount % 3 != 0) return;
        if (_isDetecting) return;

        _isDetecting = true;
        _processFrame(image);
    }

    /// 对单帧图像执行推理。
    Future<void> _processFrame(CameraImage image) async {
        try {
            final imageBytes = _convertCameraImage(image);
            if (imageBytes == null) {
                _isDetecting = false;
                return;
            }

            final stopwatch = Stopwatch()..start();
            final results = _engine.runInference(imageBytes);
            stopwatch.stop();

            _framesSinceLastFps++;
            final now = DateTime.now();
            final elapsed = now.difference(_lastFpsUpdate).inMilliseconds;
            if (elapsed >= 1000) {
                _fps = (_framesSinceLastFps * 1000 / elapsed).round();
                _framesSinceLastFps = 0;
                _lastFpsUpdate = now;
            }

            if (mounted) {
                setState(() {
                    _detections = results;
                    _inferenceTimeMs = stopwatch.elapsedMilliseconds.toDouble();
                    _detectionCount = results.length;
                });
            }
        } catch (e) {
            debugPrint('推理错误: $e');
        } finally {
            _isDetecting = false;
        }
    }

    /// 将 CameraImage 转换为 JPEG/PNG 字节数据。
    ///
    // TODO: Phase 1 实现完整的 YUV→RGB→JPEG 转换。
    // 当前返回 null 作为占位，实际设备测试需要根据平台
    // 处理 YUV420 (Android) 或 BGRA (iOS) 格式。
    Uint8List? _convertCameraImage(CameraImage image) {
        return null;
    }

    @override
    void dispose() {
        _cameraController?.stopImageStream();
        _cameraController?.dispose();
        _engine.dispose();
        super.dispose();
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('实时检测 Demo')),
            body: _buildBody(),
        );
    }

    Widget _buildBody() {
        if (_errorMessage.isNotEmpty) {
            return Center(
                child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                        textAlign: TextAlign.center,
                    ),
                ),
            );
        }

        if (!_isInitialized || _cameraController == null) {
            return const Center(child: CircularProgressIndicator());
        }

        return Stack(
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
                _buildStatsOverlay(),
            ],
        );
    }

    /// 构建实时统计信息覆盖层。
    Widget _buildStatsOverlay() {
        return Positioned(
            left: 12,
            top: 12,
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
                            '推理: ${_inferenceTimeMs.toStringAsFixed(1)} ms',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 14),
                        ),
                        Text(
                            'FPS: $_fps',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 14),
                        ),
                        Text(
                            '检测数: $_detectionCount',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 14),
                        ),
                    ],
                ),
            ),
        );
    }
}
