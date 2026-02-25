import 'package:flutter/material.dart';

import '../../../demo/camera_detection_page.dart';

/// 实时检测页面。
///
/// 提供检测模板选择器，根据模板绑定的模型下载状态展示不同操作：
/// 未下载时显示警告和"去下载"按钮，已下载时显示"开始检测"按钮
/// 跳转到摄像头检测 Demo 页面。
class DetectionPage extends StatefulWidget {
    const DetectionPage({super.key});

    @override
    State<DetectionPage> createState() => _DetectionPageState();
}

class _DetectionPageState extends State<DetectionPage> {
    _DemoTemplate? _selectedTemplate;

    static const _templates = [
        _DemoTemplate(
            id: 1,
            name: '果蝇巡检模板',
            modelName: '果蝇检测模型 v2.1.0',
            isModelDownloaded: true,
        ),
        _DemoTemplate(
            id: 2,
            name: '通用害虫检测',
            modelName: '通用害虫检测 v3.0.0',
            isModelDownloaded: false,
        ),
        _DemoTemplate(
            id: 3,
            name: '水稻病虫害模板',
            modelName: '水稻病虫害 v1.0.0',
            isModelDownloaded: true,
        ),
    ];

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
            appBar: AppBar(title: const Text('实时检测')),
            body: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        DropdownButtonFormField<_DemoTemplate>(
                            initialValue: _selectedTemplate,
                            decoration: const InputDecoration(
                                labelText: '选择检测模板',
                                prefixIcon: Icon(Icons.assignment),
                                border: OutlineInputBorder(),
                            ),
                            hint: const Text('请选择检测模板'),
                            items: _templates
                                .map(
                                    (t) => DropdownMenuItem(
                                        value: t,
                                        child: Text(t.name),
                                    ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedTemplate = v),
                        ),
                        const SizedBox(height: 24),
                        if (_selectedTemplate != null) ...[
                            Card(
                                child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                            Text(
                                                '模板信息',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall,
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                                children: [
                                                    const Text('绑定模型: '),
                                                    Expanded(
                                                        child: Text(
                                                            _selectedTemplate!
                                                                .modelName,
                                                            style: TextStyle(
                                                                color: colorScheme
                                                                    .primary,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                            ),
                                                        ),
                                                    ),
                                                ],
                                            ),
                                        ],
                                    ),
                                ),
                            ),
                            const SizedBox(height: 16),
                            if (!_selectedTemplate!.isModelDownloaded) ...[
                                Card(
                                    color: Colors.orange.withValues(
                                        alpha: 0.1,
                                    ),
                                    child: const Padding(
                                        padding: EdgeInsets.all(16),
                                        child: Row(
                                            children: [
                                                Icon(
                                                    Icons.warning_amber,
                                                    color: Colors.orange,
                                                ),
                                                SizedBox(width: 12),
                                                Expanded(
                                                    child: Text(
                                                        '该模板绑定的模型尚未下载，'
                                                        '请先下载模型后再开始检测。',
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                    onPressed: () {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                                const SnackBar(
                                                    content: Text(
                                                        '跳转到模型广场下载…',
                                                    ),
                                                ),
                                            );
                                    },
                                    icon: const Icon(Icons.download),
                                    label: const Text('去下载'),
                                ),
                            ] else ...[
                                const Spacer(),
                                FilledButton.icon(
                                    onPressed: () {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    const CameraDetectionPage(),
                                            ),
                                        );
                                    },
                                    icon: const Icon(Icons.play_arrow),
                                    label: const Text('开始检测'),
                                ),
                            ],
                        ] else ...[
                            const Expanded(
                                child: Center(
                                    child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                            Icon(
                                                Icons.touch_app,
                                                size: 64,
                                                color: Colors.grey,
                                            ),
                                            SizedBox(height: 16),
                                            Text(
                                                '请先选择检测模板',
                                                style: TextStyle(
                                                    fontSize: 16,
                                                    color: Colors.grey,
                                                ),
                                            ),
                                        ],
                                    ),
                                ),
                            ),
                        ],
                    ],
                ),
            ),
        );
    }
}

/// 演示用检测模板数据。
class _DemoTemplate {
    final int id;
    final String name;
    final String modelName;
    final bool isModelDownloaded;

    const _DemoTemplate({
        required this.id,
        required this.name,
        required this.modelName,
        required this.isModelDownloaded,
    });
}
