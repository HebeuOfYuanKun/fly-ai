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

/// 摄像头实时目标检测页面。
///
/// 使用 camera 插件获取实时画面，通过 TFLite 引擎推理后，
/// 使用 [DetectionPainter] 在预览画面上绘制检测框。
/// 在模拟器或无摄像头设备上自动降级为占位提示。
class CameraDetectionPage extends StatefulWidget {
    const CameraDetectionPage({super.key});

    @override
    State<CameraDetectionPage> createState() => _CameraDetectionPageState();
}

class _CameraDetectionPageState extends State<CameraDetectionPage> {
    CameraController? _cameraController;
    TFLiteEngine? _engine;
    List<DetectionResult> _detections = [];
    bool _isDetecting = false;
    bool _isInitialized = false;
    String? _errorMessage;
    bool _isLoading = true;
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

    /// 初始化摄像头和 TFLite 模型，任一步骤失败则降级显示提示。
    Future<void> _initialize() async {
        try {
            final cameras = await availableCameras();
            if (cameras.isEmpty) {
                if (mounted) {
                    setState(() {
                        _errorMessage = '未找到可用摄像头。\n'
                            '请在真机上运行以使用实时检测功能。';
                        _isLoading = false;
                    });
                }
                return;
            }

            _cameraController = CameraController(
                cameras.first,
                ResolutionPreset.medium,
                enableAudio: false,
            );
            await _cameraController!.initialize();

            try {
                _engine = TFLiteEngine();
                final config = ModelConfig(
                    modelPath: 'models/yolov8n.tflite',
                    labels: _cocoLabels,
                    inputSize: 640,
                );
                await _engine!.loadModel(config);
            } catch (modelError) {
                debugPrint('模型加载失败（预期）: $modelError');
            }

            if (mounted) {
                setState(() {
                    _isInitialized = true;
                    _isLoading = false;
                });
                if (_engine != null) {
                    _cameraController!.startImageStream(_onCameraFrame);
                }
            }
        } catch (e) {
            if (mounted) {
                setState(() {
                    _errorMessage = '摄像头初始化失败：$e\n'
                        '模拟器可能不支持此功能，请在真机上运行。';
                    _isLoading = false;
                });
            }
        }
    }

    void _onCameraFrame(CameraImage image) {
        _frameCount++;
        if (_frameCount % 3 != 0) return;
        if (_isDetecting) return;

        _isDetecting = true;
        _processFrame(image);
    }

    Future<void> _processFrame(CameraImage image) async {
        try {
            final imageBytes = _convertCameraImage(image);
            if (imageBytes == null || _engine == null) {
                _isDetecting = false;
                return;
            }

            final stopwatch = Stopwatch()..start();
            final results = _engine!.runInference(imageBytes);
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

    // TODO: 实现 YUV420 (Android) / BGRA (iOS) → RGB 转换
    Uint8List? _convertCameraImage(CameraImage image) {
        return null;
    }

    @override
    void dispose() {
        _cameraController?.stopImageStream();
        _cameraController?.dispose();
        _engine?.dispose();
        super.dispose();
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
                leading: BackButton(
                    onPressed: () => Navigator.of(context).pop(),
                ),
                title: const Text('实时检测'),
            ),
            body: _buildBody(context),
        );
    }

    Widget _buildBody(BuildContext context) {
        if (_isLoading) {
            return const Center(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('正在初始化摄像头…'),
                    ],
                ),
            );
        }

        if (_errorMessage != null) {
            return Center(
                child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            const Icon(
                                Icons.videocam_off,
                                size: 72,
                                color: Colors.grey,
                            ),
                            const SizedBox(height: 24),
                            Text(
                                _errorMessage!,
                                style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                ),
                                textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            OutlinedButton.icon(
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.arrow_back),
                                label: const Text('返回'),
                            ),
                        ],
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
                if (_detections.isNotEmpty)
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
                if (_engine == null)
                    Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Card(
                            color: Colors.orange.shade50,
                            child: const Padding(
                                padding: EdgeInsets.all(12),
                                child: Row(
                                    children: [
                                        Icon(Icons.info_outline,
                                            color: Colors.orange),
                                        SizedBox(width: 8),
                                        Expanded(
                                            child: Text(
                                                '模型未加载，仅显示摄像头预览。'
                                                '请下载模型后重试。',
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                    ),
            ],
        );
    }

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
