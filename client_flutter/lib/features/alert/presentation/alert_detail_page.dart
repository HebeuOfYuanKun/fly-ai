import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// 预警详情页面。
///
/// 展示预警完整信息，包括类型、等级、置信度、时间、位置和同步状态，
/// 以及快照和视频片段的占位区域。
class AlertDetailPage extends StatelessWidget {
    final String alertType;
    final int alertLevel;
    final double confidence;
    final DateTime alertTime;
    final double? latitude;
    final double? longitude;
    final int syncStatus;
    final String? snapshotPath;
    final String? videoClipPath;

    /// 创建预警详情页面。
    ///
    /// [alertType] 预警类型。
    /// [alertLevel] 预警等级。
    /// [confidence] 置信度。
    /// [alertTime] 预警时间。
    /// [latitude] 纬度（可选）。
    /// [longitude] 经度（可选）。
    /// [syncStatus] 同步状态，0=待同步, 1=已同步, 2=失败。
    /// [snapshotPath] 快照文件路径（可选）。
    /// [videoClipPath] 视频文件路径（可选）。
    const AlertDetailPage({
        super.key,
        required this.alertType,
        required this.alertLevel,
        required this.confidence,
        required this.alertTime,
        this.latitude,
        this.longitude,
        this.syncStatus = 0,
        this.snapshotPath,
        this.videoClipPath,
    });

    String _levelLabel(int level) {
        switch (level) {
            case 1:
                return '低风险';
            case 2:
                return '中风险';
            case 3:
                return '高风险';
            default:
                return '未知';
        }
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

    String _syncLabel(int status) {
        switch (status) {
            case 0:
                return '待同步';
            case 1:
                return '已同步';
            case 2:
                return '同步失败';
            default:
                return '未知';
        }
    }

    @override
    Widget build(BuildContext context) {
        final color = _levelColor(alertLevel);
        final timeStr =
            DateFormat('yyyy-MM-dd HH:mm:ss').format(alertTime);

        return Scaffold(
            appBar: AppBar(title: const Text('预警详情')),
            body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                    Card(
                        child: Column(
                            children: [
                                ListTile(
                                    leading: Icon(Icons.bug_report,
                                        color: color),
                                    title: const Text('预警类型'),
                                    trailing: Text(
                                        alertType,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                        ),
                                    ),
                                ),
                                ListTile(
                                    leading: Icon(Icons.shield, color: color),
                                    title: const Text('预警等级'),
                                    trailing: Chip(
                                        label: Text(
                                            _levelLabel(alertLevel),
                                            style: TextStyle(color: color),
                                        ),
                                        backgroundColor:
                                            color.withValues(alpha: 0.15),
                                        side: BorderSide.none,
                                    ),
                                ),
                                ListTile(
                                    leading: const Icon(Icons.analytics),
                                    title: const Text('置信度'),
                                    trailing: Text(
                                        '${(confidence * 100).toStringAsFixed(1)}%',
                                        style: const TextStyle(fontSize: 16),
                                    ),
                                ),
                                ListTile(
                                    leading: const Icon(Icons.access_time),
                                    title: const Text('预警时间'),
                                    trailing: Text(timeStr),
                                ),
                            ],
                        ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                        child: Column(
                            children: [
                                ListTile(
                                    leading: const Icon(Icons.location_on),
                                    title: const Text('位置'),
                                    trailing: Text(
                                        latitude != null && longitude != null
                                            ? '${latitude!.toStringAsFixed(6)}, '
                                                '${longitude!.toStringAsFixed(6)}'
                                            : '无定位信息',
                                    ),
                                ),
                                ListTile(
                                    leading: const Icon(Icons.cloud_upload),
                                    title: const Text('同步状态'),
                                    trailing: Text(_syncLabel(syncStatus)),
                                ),
                            ],
                        ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                        child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    Text(
                                        '快照',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                        height: 200,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                            color: Colors.grey.shade200,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                        ),
                                        child: const Center(
                                            child: Icon(
                                                Icons.image,
                                                size: 48,
                                                color: Colors.grey,
                                            ),
                                        ),
                                    ),
                                ],
                            ),
                        ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                        child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    Text(
                                        '视频片段',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                        height: 200,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                            color: Colors.grey.shade200,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                        ),
                                        child: const Center(
                                            child: Icon(
                                                Icons.videocam,
                                                size: 48,
                                                color: Colors.grey,
                                            ),
                                        ),
                                    ),
                                ],
                            ),
                        ),
                    ),
                ],
            ),
        );
    }
}
