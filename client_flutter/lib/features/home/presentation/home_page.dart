import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../demo/camera_detection_page.dart';
import '../../../demo/benchmark_page.dart';

/// 首页，提供各功能模块的导航入口。
class HomePage extends StatelessWidget {
    const HomePage({super.key});

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('FlyAI')),
            body: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                    _buildSection(context, '核心功能', [
                        _NavItem(
                            icon: Icons.videocam,
                            title: '实时检测',
                            subtitle: '开启摄像头进行实时害虫检测',
                            onTap: () => context.go('/detection'),
                        ),
                        _NavItem(
                            icon: Icons.warning_amber,
                            title: '预警记录',
                            subtitle: '查看历史预警事件',
                            onTap: () => context.go('/alerts'),
                        ),
                    ]),
                    _buildSection(context, 'Demo 工具', [
                        _NavItem(
                            icon: Icons.camera_alt,
                            title: '检测模板',
                            subtitle: '摄像头实时检测 Demo',
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const CameraDetectionPage(),
                                ),
                            ),
                        ),
                        _NavItem(
                            icon: Icons.speed,
                            title: '性能测试',
                            subtitle: '推理引擎性能基准测试',
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                    builder: (_) => const BenchmarkPage(),
                                ),
                            ),
                        ),
                    ]),
                ],
            ),
        );
    }

    Widget _buildSection(
        BuildContext context,
        String title,
        List<_NavItem> items,
    ) {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                        ),
                    ),
                ),
                ...items.map(
                    (item) => ListTile(
                        leading: Icon(item.icon),
                        title: Text(item.title),
                        subtitle: Text(item.subtitle),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: item.onTap,
                    ),
                ),
                const Divider(),
            ],
        );
    }
}

class _NavItem {
    final IconData icon;
    final String title;
    final String subtitle;
    final VoidCallback onTap;

    const _NavItem({
        required this.icon,
        required this.title,
        required this.subtitle,
        required this.onTap,
    });
}
