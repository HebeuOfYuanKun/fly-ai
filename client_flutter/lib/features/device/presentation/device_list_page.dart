import 'package:flutter/material.dart';

import 'device_detail_page.dart';

/// 设备列表页面。
///
/// 以卡片形式展示设备信息，包含名称、类型图标和在线状态指示器。
/// 支持下拉刷新，点击可跳转设备详情。当前使用静态演示数据。
class DeviceListPage extends StatefulWidget {
    const DeviceListPage({super.key});

    @override
    State<DeviceListPage> createState() => _DeviceListPageState();
}

class _DeviceListPageState extends State<DeviceListPage> {
    List<_DemoDevice> _devices = [];

    @override
    void initState() {
        super.initState();
        _loadDemoData();
    }

    void _loadDemoData() {
        _devices = [
            _DemoDevice(
                id: 1,
                name: 'DJI Mavic 3 #01',
                deviceType: 'drone',
                status: 1,
                createdAt: DateTime.now().subtract(const Duration(days: 30)),
            ),
            _DemoDevice(
                id: 2,
                name: '果园监控摄像头 A',
                deviceType: 'camera',
                status: 1,
                createdAt: DateTime.now().subtract(const Duration(days: 15)),
            ),
            _DemoDevice(
                id: 3,
                name: 'DJI Mini 4 Pro #02',
                deviceType: 'drone',
                status: 0,
                createdAt: DateTime.now().subtract(const Duration(days: 7)),
            ),
            _DemoDevice(
                id: 4,
                name: '温室摄像头 B',
                deviceType: 'camera',
                status: 0,
                createdAt: DateTime.now().subtract(const Duration(days: 3)),
            ),
        ];
    }

    Future<void> _onRefresh() async {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        setState(() => _loadDemoData());
    }

    IconData _typeIcon(String deviceType) {
        switch (deviceType) {
            case 'drone':
                return Icons.flight;
            case 'camera':
                return Icons.videocam;
            default:
                return Icons.devices;
        }
    }

    String _typeName(String deviceType) {
        switch (deviceType) {
            case 'drone':
                return '无人机';
            case 'camera':
                return '摄像头';
            default:
                return '未知';
        }
    }

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
            appBar: AppBar(title: const Text('设备管理')),
            body: _devices.isEmpty
                ? const Center(
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            Icon(Icons.devices, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                                '暂无设备',
                                style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                ),
                            ),
                        ],
                    ),
                )
                : RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: _devices.length,
                        itemBuilder: (context, index) {
                            final device = _devices[index];
                            final isOnline = device.status == 1;

                            return Card(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                child: ListTile(
                                    leading: CircleAvatar(
                                        backgroundColor: colorScheme
                                            .primaryContainer,
                                        child: Icon(
                                            _typeIcon(device.deviceType),
                                            color: colorScheme
                                                .onPrimaryContainer,
                                        ),
                                    ),
                                    title: Text(device.name),
                                    subtitle: Text(_typeName(
                                        device.deviceType,
                                    )),
                                    trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                            Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: isOnline
                                                        ? Colors.green
                                                        : Colors.grey,
                                                ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                                isOnline ? '在线' : '离线',
                                                style: TextStyle(
                                                    color: isOnline
                                                        ? Colors.green
                                                        : Colors.grey,
                                                    fontSize: 13,
                                                ),
                                            ),
                                        ],
                                    ),
                                    onTap: () {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    DeviceDetailPage(
                                                        id: device.id,
                                                        name: device.name,
                                                        deviceType:
                                                            device.deviceType,
                                                        status: device.status,
                                                        createdAt:
                                                            device.createdAt,
                                                    ),
                                            ),
                                        );
                                    },
                                ),
                            );
                        },
                    ),
                ),
        );
    }
}

/// 演示用设备数据。
class _DemoDevice {
    final int id;
    final String name;
    final String deviceType;
    final int status;
    final DateTime createdAt;

    const _DemoDevice({
        required this.id,
        required this.name,
        required this.deviceType,
        required this.status,
        required this.createdAt,
    });
}
