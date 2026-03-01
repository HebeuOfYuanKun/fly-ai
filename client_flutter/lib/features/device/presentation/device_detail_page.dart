import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// 设备详情页面。
///
/// 展示设备的详细信息，包括名称、类型、状态和创建时间，
/// 提供"开始检测"占位按钮。
class DeviceDetailPage extends StatelessWidget {
    final int id;
    final String name;
    final String deviceType;
    final int status;
    final DateTime createdAt;

    /// 创建设备详情页面。
    ///
    /// [id] 设备 ID。
    /// [name] 设备名称。
    /// [deviceType] 设备类型（drone/camera）。
    /// [status] 设备状态（0=离线, 1=在线）。
    /// [createdAt] 创建时间。
    const DeviceDetailPage({
        super.key,
        required this.id,
        required this.name,
        required this.deviceType,
        required this.status,
        required this.createdAt,
    });

    String _typeName(String type) {
        switch (type) {
            case 'drone':
                return '无人机';
            case 'camera':
                return '摄像头';
            default:
                return '未知';
        }
    }

    IconData _typeIcon(String type) {
        switch (type) {
            case 'drone':
                return Icons.flight;
            case 'camera':
                return Icons.videocam;
            default:
                return Icons.devices;
        }
    }

    @override
    Widget build(BuildContext context) {
        final isOnline = status == 1;
        final colorScheme = Theme.of(context).colorScheme;
        final timeStr = DateFormat('yyyy-MM-dd HH:mm').format(createdAt);

        return Scaffold(
            appBar: AppBar(title: const Text('设备详情')),
            body: Padding(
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
                                                colorScheme.primaryContainer,
                                            child: Icon(
                                                _typeIcon(deviceType),
                                                size: 36,
                                                color: colorScheme
                                                    .onPrimaryContainer,
                                            ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                            name,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleLarge,
                                        ),
                                        const SizedBox(height: 8),
                                        Chip(
                                            avatar: Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: isOnline
                                                        ? Colors.green
                                                        : Colors.grey,
                                                ),
                                            ),
                                            label: Text(
                                                isOnline ? '在线' : '离线',
                                            ),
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
                                            label: '设备类型',
                                            value: _typeName(deviceType),
                                        ),
                                        const Divider(),
                                        _DetailRow(
                                            label: '设备状态',
                                            value: isOnline ? '在线' : '离线',
                                        ),
                                        const Divider(),
                                        _DetailRow(
                                            label: '创建时间',
                                            value: timeStr,
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        const Spacer(),
                        FilledButton.icon(
                            onPressed: isOnline
                                ? () => context.push(
                                    '/detection?deviceId=$id'
                                    '&deviceName=${Uri.encodeComponent(name)}',
                                )
                                : null,
                            icon: const Icon(Icons.play_arrow),
                            label: Text(
                                isOnline ? '开始检测' : '设备离线',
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
