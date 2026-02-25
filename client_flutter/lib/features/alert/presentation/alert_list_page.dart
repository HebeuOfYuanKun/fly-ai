import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'alert_detail_page.dart';

/// 预警记录列表页面。
///
/// 以卡片形式展示预警记录，按等级着色，支持下拉刷新。
/// 当前使用静态演示数据。
class AlertListPage extends StatefulWidget {
    const AlertListPage({super.key});

    @override
    State<AlertListPage> createState() => _AlertListPageState();
}

class _AlertListPageState extends State<AlertListPage> {
    List<_DemoAlert> _alerts = [];

    @override
    void initState() {
        super.initState();
        _loadDemoData();
    }

    void _loadDemoData() {
        _alerts = [
            _DemoAlert(
                id: 1,
                alertType: '果蝇',
                alertLevel: 3,
                confidence: 0.95,
                alertTime: DateTime.now().subtract(const Duration(minutes: 5)),
            ),
            _DemoAlert(
                id: 2,
                alertType: '蚜虫',
                alertLevel: 2,
                confidence: 0.82,
                alertTime:
                    DateTime.now().subtract(const Duration(minutes: 30)),
            ),
            _DemoAlert(
                id: 3,
                alertType: '白粉虱',
                alertLevel: 1,
                confidence: 0.67,
                alertTime: DateTime.now().subtract(const Duration(hours: 2)),
            ),
            _DemoAlert(
                id: 4,
                alertType: '蓟马',
                alertLevel: 2,
                confidence: 0.78,
                alertTime: DateTime.now().subtract(const Duration(hours: 5)),
            ),
            _DemoAlert(
                id: 5,
                alertType: '红蜘蛛',
                alertLevel: 3,
                confidence: 0.91,
                alertTime: DateTime.now().subtract(const Duration(days: 1)),
            ),
        ];
    }

    Future<void> _onRefresh() async {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        setState(() => _loadDemoData());
    }

    Color _levelColor(int level) {
        switch (level) {
            case 1:
                return Colors.blue;
            case 2:
                return Colors.orange;
            case 3:
                return Colors.red;
            default:
                return Colors.grey;
        }
    }

    IconData _alertIcon(String alertType) {
        switch (alertType) {
            case '果蝇':
                return Icons.bug_report;
            case '蚜虫':
                return Icons.pest_control;
            case '白粉虱':
                return Icons.air;
            case '蓟马':
                return Icons.grass;
            case '红蜘蛛':
                return Icons.pest_control;
            default:
                return Icons.warning;
        }
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('预警记录')),
            body: _alerts.isEmpty
                ? const Center(
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            Icon(Icons.inbox, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                                '暂无预警记录',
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
                        itemCount: _alerts.length,
                        itemBuilder: (context, index) {
                            final alert = _alerts[index];
                            final color = _levelColor(alert.alertLevel);
                            final timeStr = DateFormat('MM-dd HH:mm')
                                .format(alert.alertTime);

                            return Card(
                                margin:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: ListTile(
                                    leading: CircleAvatar(
                                        backgroundColor:
                                            color.withValues(alpha: 0.15),
                                        child: Icon(
                                            _alertIcon(alert.alertType),
                                            color: color,
                                        ),
                                    ),
                                    title: Text(alert.alertType),
                                    subtitle: Text(timeStr),
                                    trailing: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                            color:
                                                color.withValues(alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                            '${(alert.confidence * 100).toStringAsFixed(0)}%',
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
                                                    AlertDetailPage(
                                                        alertType:
                                                            alert.alertType,
                                                        alertLevel:
                                                            alert.alertLevel,
                                                        confidence:
                                                            alert.confidence,
                                                        alertTime:
                                                            alert.alertTime,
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

/// 演示用预警数据。
class _DemoAlert {
    final int id;
    final String alertType;
    final int alertLevel;
    final double confidence;
    final DateTime alertTime;

    const _DemoAlert({
        required this.id,
        required this.alertType,
        required this.alertLevel,
        required this.confidence,
        required this.alertTime,
    });
}
