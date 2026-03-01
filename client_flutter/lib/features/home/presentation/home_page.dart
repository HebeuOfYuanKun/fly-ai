import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../demo/benchmark_page.dart';
import '../../../demo/camera_detection_page.dart';

/// 首页概览，提供最近预警摘要和快捷功能入口。
class HomePage extends StatelessWidget {
    const HomePage({super.key});

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
            appBar: AppBar(title: const Text('AI检测系统')),
            body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                    _buildRecentAlerts(context, colorScheme),
                    const SizedBox(height: 24),
                    _buildQuickActions(context, colorScheme),
                    const SizedBox(height: 24),
                    _buildDemoSection(context, colorScheme),
                ],
            ),
        );
    }

    Widget _buildRecentAlerts(
        BuildContext context,
        ColorScheme colorScheme,
    ) {
        const alerts = [
            _DemoAlert(type: '果蝇', level: 3, time: '10 分钟前'),
            _DemoAlert(type: '蚜虫', level: 2, time: '1 小时前'),
            _DemoAlert(type: '白粉虱', level: 1, time: '3 小时前'),
        ];

        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                        Text(
                            '最近预警',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                            onPressed: () => context.go('/alerts'),
                            child: const Text('查看全部'),
                        ),
                    ],
                ),
                const SizedBox(height: 8),
                ...alerts.map((alert) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                        leading: CircleAvatar(
                            backgroundColor: _levelColor(alert.level)
                                .withValues(alpha: 0.15),
                            child: Icon(
                                Icons.warning_amber,
                                color: _levelColor(alert.level),
                            ),
                        ),
                        title: Text('检测到${alert.type}'),
                        subtitle: Text(alert.time),
                        trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                            ),
                            decoration: BoxDecoration(
                                color: _levelColor(alert.level)
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                                _levelText(alert.level),
                                style: TextStyle(
                                    color: _levelColor(alert.level),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                ),
                            ),
                        ),
                    ),
                )),
            ],
        );
    }

    Widget _buildQuickActions(
        BuildContext context,
        ColorScheme colorScheme,
    ) {
        const actions = [
            _QuickAction(
                icon: Icons.videocam,
                label: '开始检测',
                route: '/detection',
            ),
            _QuickAction(
                icon: Icons.store,
                label: '模型广场',
                route: '/marketplace',
            ),
            _QuickAction(
                icon: Icons.assignment,
                label: '检测模板',
                route: '/templates',
            ),
            _QuickAction(
                icon: Icons.flight,
                label: '飞行任务',
                route: '/missions',
            ),
            _QuickAction(
                icon: Icons.article,
                label: '报告',
                route: '/reports',
            ),
            _QuickAction(
                icon: Icons.settings,
                label: '设置',
                route: '/profile',
            ),
        ];

        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                Text(
                    '快捷功能',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1,
                        ),
                    itemCount: actions.length,
                    itemBuilder: (context, index) {
                        final action = actions[index];
                        return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                    color: colorScheme.outlineVariant,
                                    width: 0.5,
                                ),
                            ),
                            child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => context.push(action.route),
                                child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                        Icon(
                                            action.icon,
                                            size: 32,
                                            color: colorScheme.primary,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                            action.label,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.w500,
                                                ),
                                        ),
                                    ],
                                ),
                            ),
                        );
                    },
                ),
            ],
        );
    }

    Widget _buildDemoSection(
        BuildContext context,
        ColorScheme colorScheme,
    ) {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                Text(
                    'Demo 工具',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Card(
                    child: ListTile(
                        leading: Icon(
                            Icons.camera_alt,
                            color: colorScheme.primary,
                        ),
                        title: const Text('摄像头检测 Demo'),
                        subtitle: const Text('摄像头实时检测演示'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                                builder: (_) =>
                                    const CameraDetectionPage(),
                            ),
                        ),
                    ),
                ),
                const SizedBox(height: 4),
                Card(
                    child: ListTile(
                        leading: Icon(
                            Icons.speed,
                            color: colorScheme.primary,
                        ),
                        title: const Text('性能测试'),
                        subtitle: const Text('推理引擎性能基准测试'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                                builder: (_) => const BenchmarkPage(),
                            ),
                        ),
                    ),
                ),
            ],
        );
    }

    Color _levelColor(int level) {
        switch (level) {
            case 3:
                return Colors.red;
            case 2:
                return Colors.orange;
            default:
                return Colors.amber;
        }
    }

    String _levelText(int level) {
        switch (level) {
            case 3:
                return '紧急';
            case 2:
                return '重要';
            default:
                return '普通';
        }
    }
}

class _DemoAlert {
    final String type;
    final int level;
    final String time;

    const _DemoAlert({
        required this.type,
        required this.level,
        required this.time,
    });
}

class _QuickAction {
    final IconData icon;
    final String label;
    final String route;

    const _QuickAction({
        required this.icon,
        required this.label,
        required this.route,
    });
}
