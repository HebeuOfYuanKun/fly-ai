import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// 飞行任务详情页面。
///
/// 展示任务详细信息卡片和关联预警记录（占位区域）。
class MissionDetailPage extends StatelessWidget {
    final int id;
    final String name;
    final String status;
    final DateTime startTime;

    /// 创建飞行任务详情页面。
    ///
    /// [id] 任务 ID。
    /// [name] 任务名称。
    /// [status] 任务状态。
    /// [startTime] 开始时间。
    const MissionDetailPage({
        super.key,
        required this.id,
        required this.name,
        required this.status,
        required this.startTime,
    });

    Color _statusColor(String s) {
        switch (s) {
            case 'pending':
                return Colors.blue;
            case 'running':
                return Colors.green;
            case 'completed':
                return Colors.grey;
            case 'error':
                return Colors.red;
            default:
                return Colors.grey;
        }
    }

    String _statusText(String s) {
        switch (s) {
            case 'pending':
                return '待执行';
            case 'running':
                return '进行中';
            case 'completed':
                return '已完成';
            case 'error':
                return '异常';
            default:
                return '未知';
        }
    }

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;
        final color = _statusColor(status);
        final timeStr = DateFormat('yyyy-MM-dd HH:mm').format(startTime);

        return Scaffold(
            appBar: AppBar(title: const Text('任务详情')),
            body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        Card(
                            child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                    children: [
                                        CircleAvatar(
                                            radius: 36,
                                            backgroundColor:
                                                color.withValues(alpha: 0.15),
                                            child: Icon(
                                                Icons.flight,
                                                size: 36,
                                                color: color,
                                            ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                            name,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleLarge,
                                            textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 8),
                                        Chip(
                                            label: Text(
                                                _statusText(status),
                                                style: TextStyle(
                                                    color: color,
                                                ),
                                            ),
                                            backgroundColor:
                                                color.withValues(alpha: 0.12),
                                            side: BorderSide.none,
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                            child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                    children: [
                                        _DetailRow(
                                            label: '任务 ID',
                                            value: '#$id',
                                        ),
                                        const Divider(),
                                        _DetailRow(
                                            label: '开始时间',
                                            value: timeStr,
                                        ),
                                        const Divider(),
                                        _DetailRow(
                                            label: '当前状态',
                                            value: _statusText(status),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                            '关联预警',
                            style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Card(
                            color: colorScheme.surfaceContainerHighest,
                            child: const Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(
                                    child: Column(
                                        children: [
                                            Icon(
                                                Icons.inbox,
                                                size: 40,
                                                color: Colors.grey,
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                                '暂无关联预警记录',
                                                style: TextStyle(
                                                    color: Colors.grey,
                                                ),
                                            ),
                                        ],
                                    ),
                                ),
                            ),
                        ),
                    ],
                ),
            ),
        );
    }
}

class _DetailRow extends StatelessWidget {
    final String label;
    final String value;

    const _DetailRow({required this.label, required this.value});

    @override
    Widget build(BuildContext context) {
        return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                    Text(
                        label,
                        style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                        ),
                    ),
                    Text(
                        value,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                ],
            ),
        );
    }
}
