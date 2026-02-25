import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// 检测报告列表页面。
///
/// 以简洁列表形式展示报告名称和生成日期。
class ReportListPage extends StatefulWidget {
    const ReportListPage({super.key});

    @override
    State<ReportListPage> createState() => _ReportListPageState();
}

class _ReportListPageState extends State<ReportListPage> {
    List<_DemoReport> _reports = [];

    @override
    void initState() {
        super.initState();
        _loadDemoData();
    }

    void _loadDemoData() {
        _reports = [
            _DemoReport(
                id: 1,
                name: '柑橘园 A 区巡检报告',
                createdAt:
                    DateTime.now().subtract(const Duration(hours: 3)),
            ),
            _DemoReport(
                id: 2,
                name: '水稻田 B 区周报',
                createdAt:
                    DateTime.now().subtract(const Duration(days: 2)),
            ),
            _DemoReport(
                id: 3,
                name: '温室 C 区月度总结',
                createdAt:
                    DateTime.now().subtract(const Duration(days: 7)),
            ),
            _DemoReport(
                id: 4,
                name: '果园 D 区异常报告',
                createdAt:
                    DateTime.now().subtract(const Duration(days: 14)),
            ),
        ];
    }

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
            appBar: AppBar(title: const Text('检测报告')),
            body: _reports.isEmpty
                ? const Center(
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            Icon(
                                Icons.article,
                                size: 64,
                                color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                                '暂无检测报告',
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
                    itemCount: _reports.length,
                    itemBuilder: (context, index) {
                        final report = _reports[index];
                        final timeStr = DateFormat('yyyy-MM-dd HH:mm')
                            .format(report.createdAt);

                        return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                                leading: CircleAvatar(
                                    backgroundColor:
                                        colorScheme.primaryContainer,
                                    child: Icon(
                                        Icons.article,
                                        color:
                                            colorScheme.onPrimaryContainer,
                                    ),
                                ),
                                title: Text(report.name),
                                subtitle: Text(timeStr),
                                trailing: const Icon(
                                    Icons.chevron_right,
                                ),
                                onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                '查看报告: ${report.name}',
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

/// 演示用报告数据。
class _DemoReport {
    final int id;
    final String name;
    final DateTime createdAt;

    const _DemoReport({
        required this.id,
        required this.name,
        required this.createdAt,
    });
}
