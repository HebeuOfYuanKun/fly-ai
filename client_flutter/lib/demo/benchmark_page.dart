import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import '../inference/tflite_engine.dart';

/// COCO 数据集 80 类标签（Benchmark 用）。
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

const int _warmupIterations = 5;
const int _benchmarkIterations = 50;

/// 设备性能 Benchmark 工具页面。
///
/// 加载 TFLite 模型后，使用随机测试图像进行多轮推理，
/// 统计推理耗时并评估设备性能等级。
class BenchmarkPage extends StatefulWidget {
    const BenchmarkPage({super.key});

    @override
    State<BenchmarkPage> createState() => _BenchmarkPageState();
}

class _BenchmarkPageState extends State<BenchmarkPage> {
    final TFLiteEngine _engine = TFLiteEngine();
    bool _isRunning = false;
    bool _isCompleted = false;
    String _statusText = '点击按钮开始 Benchmark';
    double _progress = 0.0;

    double _avgMs = 0;
    double _minMs = 0;
    double _maxMs = 0;
    double _p95Ms = 0;
    double _theoreticalFps = 0;
    String _deviceTier = '';
    String _tierAdvice = '';

    @override
    void dispose() {
        _engine.dispose();
        super.dispose();
    }

    /// 生成随机 RGB 测试图像。
    ///
    /// [width] 图像宽度。
    /// [height] 图像高度。
    /// 返回 PNG 编码的字节数据。
    Uint8List _generateRandomImage(int width, int height) {
        final random = Random();
        final image = img.Image(width: width, height: height);

        for (var y = 0; y < height; y++) {
            for (var x = 0; x < width; x++) {
                image.setPixelRgb(
                    x, y,
                    random.nextInt(256),
                    random.nextInt(256),
                    random.nextInt(256),
                );
            }
        }

        return Uint8List.fromList(img.encodePng(image));
    }

    /// 执行 Benchmark 测试。
    Future<void> _runBenchmark() async {
        setState(() {
            _isRunning = true;
            _isCompleted = false;
            _progress = 0.0;
            _statusText = '正在加载模型...';
        });

        try {
            final config = ModelConfig(
                modelPath: 'models/yolov8n.tflite',
                labels: _cocoLabels,
                inputSize: 640,
            );
            await _engine.loadModel(config);

            setState(() => _statusText = '正在生成测试图像...');
            final testImage = _generateRandomImage(640, 480);

            setState(() => _statusText = '预热中 (0/$_warmupIterations)...');
            for (var i = 0; i < _warmupIterations; i++) {
                _engine.runInference(testImage);
                if (mounted) {
                    setState(() =>
                        _statusText = '预热中 (${i + 1}/$_warmupIterations)...');
                }
            }

            final times = <double>[];
            for (var i = 0; i < _benchmarkIterations; i++) {
                final stopwatch = Stopwatch()..start();
                _engine.runInference(testImage);
                stopwatch.stop();
                times.add(stopwatch.elapsedMicroseconds / 1000.0);

                if (mounted) {
                    setState(() {
                        _progress = (i + 1) / _benchmarkIterations;
                        _statusText =
                            '推理中 (${i + 1}/$_benchmarkIterations)...';
                    });
                }

                // 让 UI 线程有机会刷新
                await Future<void>.delayed(Duration.zero);
            }

            _calculateResults(times);
        } catch (e) {
            if (mounted) {
                setState(() {
                    _isRunning = false;
                    _statusText = 'Benchmark 失败: $e';
                });
            }
        }
    }

    /// 计算 Benchmark 统计结果。
    void _calculateResults(List<double> times) {
        times.sort();
        final sum = times.reduce((a, b) => a + b);
        final avg = sum / times.length;
        final minVal = times.first;
        final maxVal = times.last;
        final p95Index = (times.length * 0.95).ceil() - 1;
        final p95 = times[p95Index.clamp(0, times.length - 1)];

        String tier;
        String advice;
        if (avg < 30) {
            tier = '高性能';
            advice = '推荐每帧推理';
        } else if (avg < 60) {
            tier = '中等性能';
            advice = '推荐每 2 帧推理';
        } else if (avg < 100) {
            tier = '基本性能';
            advice = '推荐每 3 帧推理';
        } else {
            tier = '低性能';
            advice = '推荐每 5 帧推理';
        }

        if (mounted) {
            setState(() {
                _avgMs = avg;
                _minMs = minVal;
                _maxMs = maxVal;
                _p95Ms = p95;
                _theoreticalFps = 1000.0 / avg;
                _deviceTier = tier;
                _tierAdvice = advice;
                _isRunning = false;
                _isCompleted = true;
                _statusText = 'Benchmark 完成';
            });
        }
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('性能 Benchmark')),
            body: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        FilledButton.icon(
                            onPressed: _isRunning ? null : _runBenchmark,
                            icon: _isRunning
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                    ),
                                )
                                : const Icon(Icons.speed),
                            label: Text(_isRunning ? '测试中...' : '开始 Benchmark'),
                        ),
                        const SizedBox(height: 16),
                        if (_isRunning) ...[
                            LinearProgressIndicator(value: _progress),
                            const SizedBox(height: 8),
                        ],
                        Text(
                            _statusText,
                            style: Theme.of(context).textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        if (_isCompleted) _buildResults(),
                    ],
                ),
            ),
        );
    }

    /// 构建 Benchmark 结果展示区域。
    Widget _buildResults() {
        final resultText = '''
╔══════════════════════════════════════╗
║        Benchmark 测试结果            ║
╠══════════════════════════════════════╣
║  测试轮次: $_benchmarkIterations 次
║  预热轮次: $_warmupIterations 次
╠══════════════════════════════════════╣
║  平均耗时: ${_avgMs.toStringAsFixed(2)} ms
║  最小耗时: ${_minMs.toStringAsFixed(2)} ms
║  最大耗时: ${_maxMs.toStringAsFixed(2)} ms
║  P95 耗时: ${_p95Ms.toStringAsFixed(2)} ms
║  理论 FPS: ${_theoreticalFps.toStringAsFixed(1)}
╠══════════════════════════════════════╣
║  设备等级: $_deviceTier
║  建议策略: $_tierAdvice
╚══════════════════════════════════════╝
''';

        return Expanded(
            child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                    child: Text(
                        resultText,
                        style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 14,
                            height: 1.5,
                        ),
                    ),
                ),
            ),
        );
    }
}
