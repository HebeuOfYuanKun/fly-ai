import 'package:flutter/material.dart';

import 'demo/benchmark_page.dart';
import 'demo/camera_detection_page.dart';

void main() {
    runApp(const FlyAiApp());
}

/// Fly AI 应用入口。
class FlyAiApp extends StatelessWidget {
    const FlyAiApp({super.key});

    @override
    Widget build(BuildContext context) {
        return MaterialApp(
            title: 'Fly AI',
            theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
                useMaterial3: true,
            ),
            home: const HomePage(),
        );
    }
}

/// 首页，提供 Demo 页面导航入口。
class HomePage extends StatelessWidget {
    const HomePage({super.key});

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
                title: const Text('Fly AI - Phase 0'),
                backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            ),
            body: Center(
                child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                            FilledButton.icon(
                                onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const CameraDetectionPage(),
                                    ),
                                ),
                                icon: const Icon(Icons.camera_alt),
                                label: const Text('实时检测 Demo'),
                            ),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                                onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const BenchmarkPage(),
                                    ),
                                ),
                                icon: const Icon(Icons.speed),
                                label: const Text('性能 Benchmark'),
                            ),
                        ],
                    ),
                ),
            ),
        );
    }
}
