import 'package:flutter/material.dart';

/// 实时检测页面占位。
class DetectionPage extends StatelessWidget {
    const DetectionPage({super.key});

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('实时检测')),
            body: const Center(child: Text('实时检测页面')),
        );
    }
}
