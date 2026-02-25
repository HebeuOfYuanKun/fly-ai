import 'package:flutter/material.dart';

/// 我的模型页面。
///
/// 展示当前用户上传的模型列表，包含状态 Chip 标识
/// （待校验/活跃/归档/校验失败），公开模型显示审核状态。
class MyModelsPage extends StatefulWidget {
    const MyModelsPage({super.key});

    @override
    State<MyModelsPage> createState() => _MyModelsPageState();
}

class _MyModelsPageState extends State<MyModelsPage> {
    List<_DemoMyModel> _models = [];

    @override
    void initState() {
        super.initState();
        _loadDemoData();
    }

    void _loadDemoData() {
        _models = const [
            _DemoMyModel(
                id: 101,
                name: '果蝇检测模型 Pro',
                version: 'v2.1.0',
                status: 'active',
                isPublic: true,
                reviewStatus: 'approved',
            ),
            _DemoMyModel(
                id: 102,
                name: '蚜虫专项模型',
                version: 'v1.0.0',
                status: 'pending',
                isPublic: false,
                reviewStatus: null,
            ),
            _DemoMyModel(
                id: 103,
                name: '早期病害识别',
                version: 'v0.9.0',
                status: 'failed',
                isPublic: true,
                reviewStatus: 'rejected',
            ),
            _DemoMyModel(
                id: 104,
                name: '旧版害虫模型',
                version: 'v1.2.0',
                status: 'archived',
                isPublic: false,
                reviewStatus: null,
            ),
        ];
    }

    Color _statusColor(String status) {
        switch (status) {
            case 'pending':
                return Colors.grey;
            case 'active':
                return Colors.green;
            case 'archived':
                return Colors.orange;
            case 'failed':
                return Colors.red;
            default:
                return Colors.grey;
        }
    }

    String _statusText(String status) {
        switch (status) {
            case 'pending':
                return '待校验';
            case 'active':
                return '活跃';
            case 'archived':
                return '归档';
            case 'failed':
                return '校验失败';
            default:
                return '未知';
        }
    }

    String _reviewText(String? review) {
        switch (review) {
            case 'approved':
                return '审核通过';
            case 'rejected':
                return '审核未通过';
            case 'pending':
                return '审核中';
            default:
                return '';
        }
    }

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
            appBar: AppBar(title: const Text('我的模型')),
            body: _models.isEmpty
                ? const Center(
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            Icon(
                                Icons.model_training,
                                size: 64,
                                color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                                '暂无上传的模型',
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
                    itemCount: _models.length,
                    itemBuilder: (context, index) {
                        final model = _models[index];
                        final statusColor = _statusColor(model.status);

                        return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                                leading: CircleAvatar(
                                    backgroundColor:
                                        colorScheme.primaryContainer,
                                    child: Icon(
                                        Icons.model_training,
                                        color:
                                            colorScheme.onPrimaryContainer,
                                    ),
                                ),
                                title: Text(model.name),
                                subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                        Text(model.version),
                                        if (model.isPublic &&
                                            model.reviewStatus != null)
                                            Text(
                                                _reviewText(
                                                    model.reviewStatus,
                                                ),
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color: colorScheme
                                                        .onSurfaceVariant,
                                                ),
                                            ),
                                    ],
                                ),
                                trailing: Chip(
                                    label: Text(
                                        _statusText(model.status),
                                        style: TextStyle(
                                            color: statusColor,
                                            fontSize: 12,
                                        ),
                                    ),
                                    backgroundColor:
                                        statusColor.withValues(alpha: 0.12),
                                    side: BorderSide.none,
                                    visualDensity: VisualDensity.compact,
                                ),
                            ),
                        );
                    },
                ),
        );
    }
}

/// 演示用个人模型数据。
class _DemoMyModel {
    final int id;
    final String name;
    final String version;
    final String status;
    final bool isPublic;
    final String? reviewStatus;

    const _DemoMyModel({
        required this.id,
        required this.name,
        required this.version,
        required this.status,
        required this.isPublic,
        required this.reviewStatus,
    });
}
