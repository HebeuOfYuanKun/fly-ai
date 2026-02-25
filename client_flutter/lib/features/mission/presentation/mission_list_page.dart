import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'mission_detail_page.dart';

/// 飞行任务列表页面。
///
/// 展示任务列表，每条包含任务名称、状态徽章和时间。
/// 状态颜色：待执行=蓝色, 进行中=绿色, 已完成=灰色, 异常=红色。
class MissionListPage extends StatefulWidget {
    const MissionListPage({super.key});

    @override
    State<MissionListPage> createState() => _MissionListPageState();
}

class _MissionListPageState extends State<MissionListPage> {
    List<_DemoMission> _missions = [];

    @override
    void initState() {
        super.initState();
        _loadDemoData();
    }

    void _loadDemoData() {
        _missions = [
            _DemoMission(
                id: 1,
                name: '柑橘园 A 区巡检',
                status: 'running',
                startTime: DateTime.now().subtract(const Duration(hours: 1)),
            ),
            _DemoMission(
                id: 2,
                name: '水稻田 B 区检测',
                status: 'pending',
                startTime: DateTime.now().add(const Duration(hours: 2)),
            ),
            _DemoMission(
                id: 3,
                name: '温室 C 区日常巡检',
                status: 'completed',
                startTime:
                    DateTime.now().subtract(const Duration(days: 1)),
            ),
            _DemoMission(
                id: 4,
                name: '果园 D 区紧急任务',
                status: 'error',
                startTime:
                    DateTime.now().subtract(const Duration(hours: 5)),
            ),
            _DemoMission(
                id: 5,
                name: '茶园 E 区全覆盖',
                status: 'completed',
                startTime:
                    DateTime.now().subtract(const Duration(days: 3)),
            ),
        ];
    }

    Color _statusColor(String status) {
        switch (status) {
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

    String _statusText(String status) {
        switch (status) {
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

    IconData _statusIcon(String status) {
        switch (status) {
            case 'pending':
                return Icons.schedule;
            case 'running':
                return Icons.flight_takeoff;
            case 'completed':
                return Icons.check_circle_outline;
            case 'error':
                return Icons.error_outline;
            default:
                return Icons.help_outline;
        }
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('飞行任务')),
            body: _missions.isEmpty
                ? const Center(
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            Icon(
                                Icons.flight,
                                size: 64,
                                color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                                '暂无飞行任务',
                                style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                ),
                            ),
                        ],
                    ),
                )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _missions.length,
                    itemBuilder: (context, index) {
                        final mission = _missions[index];
                        final color = _statusColor(mission.status);
                        final timeStr = DateFormat('MM-dd HH:mm')
                            .format(mission.startTime);

                        return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                                leading: CircleAvatar(
                                    backgroundColor:
                                        color.withValues(alpha: 0.15),
                                    child: Icon(
                                        _statusIcon(mission.status),
                                        color: color,
                                    ),
                                ),
                                title: Text(mission.name),
                                subtitle: Text(timeStr),
                                trailing: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                        color:
                                            color.withValues(alpha: 0.15),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                        _statusText(mission.status),
                                        style: TextStyle(
                                            color: color,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                        ),
                                    ),
                                ),
                                onTap: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute<void>(
                                            builder: (_) =>
                                                MissionDetailPage(
                                                    id: mission.id,
                                                    name: mission.name,
                                                    status: mission.status,
                                                    startTime:
                                                        mission.startTime,
                                                ),
                                        ),
                                    );
                                },
                            ),
                        );
                    },
                ),
        );
    }
}

/// 演示用飞行任务数据。
class _DemoMission {
    final int id;
    final String name;
    final String status;
    final DateTime startTime;

    const _DemoMission({
        required this.id,
        required this.name,
        required this.status,
        required this.startTime,
    });
}
