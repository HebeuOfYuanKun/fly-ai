import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../core/storage/database.dart';

/// 清理结果。
class CleanupResult {
    /// 已删除文件数。
    final int filesDeleted;

    /// 释放空间（MB）。
    final int freedMB;

    /// 清理后是否仍超出存储上限。
    final bool limitExceeded;

    const CleanupResult({
        required this.filesDeleted,
        required this.freedMB,
        this.limitExceeded = false,
    });

    /// 空结果：无文件删除、无空间释放。
    factory CleanupResult.empty() =>
        const CleanupResult(filesDeleted: 0, freedMB: 0);
}

/// 端侧存储清理器。
///
/// 按策略清理已同步的截图和视频文件，防止占用过多存储空间。
/// 清理规则：
/// - 已同步截图：24 小时后删除
/// - 已同步视频：6 小时后删除
/// - 总空间上限：1GB，超出后按 已同步视频→截图→告警 优先级清理
class StorageCleaner {
    final AppDatabase _db;

    /// 最大允许存储（MB）。
    static const int maxStorageMB = 1024;

    /// 已同步截图保留时长。
    static const Duration snapshotRetention = Duration(hours: 24);

    /// 已同步视频保留时长。
    static const Duration videoRetention = Duration(hours: 6);

    /// 创建存储清理器。
    ///
    /// [db] 应用数据库实例。
    StorageCleaner({required AppDatabase db}) : _db = db;

    /// 获取当前存储使用量（MB）。
    ///
    /// 扫描 models/ 目录和应用文档目录下的媒体文件，返回总占用（MB）。
    Future<int> getStorageUsageMB() async {
        int totalBytes = 0;
        final appDir = await getApplicationDocumentsDirectory();

        final dirsToScan = [
            Directory('${appDir.path}/models'),
            Directory('${appDir.path}/snapshots'),
            Directory('${appDir.path}/videos'),
        ];

        for (final dir in dirsToScan) {
            if (await dir.exists()) {
                await for (final entity in dir.list(recursive: true)) {
                    if (entity is File) {
                        totalBytes += await entity.length();
                    }
                }
            }
        }

        return totalBytes ~/ (1024 * 1024);
    }

    /// 清理已同步且超过保留期限的文件。
    ///
    /// 查询 syncStatus=1 的预警记录，检查截图/视频文件是否超过保留期限，
    /// 超期则删除文件并清空数据库中对应的路径字段。
    /// 返回清理结果（已删除文件数和释放空间）。
    Future<CleanupResult> cleanSyncedFiles() async {
        final now = DateTime.now();
        final syncedAlerts = await _db.getSyncedAlerts();
        int filesDeleted = 0;
        int freedBytes = 0;

        for (final alert in syncedAlerts) {
            final age = now.difference(alert.createdAt);

            if (alert.snapshotPath != null && age > snapshotRetention) {
                final file = File(alert.snapshotPath!);
                if (await file.exists()) {
                    freedBytes += await file.length();
                    await file.delete();
                    filesDeleted++;
                }
                await _db.clearAlertFilePath(alert.id, clearSnapshot: true);
            }

            if (alert.videoClipPath != null && age > videoRetention) {
                final file = File(alert.videoClipPath!);
                if (await file.exists()) {
                    freedBytes += await file.length();
                    await file.delete();
                    filesDeleted++;
                }
                await _db.clearAlertFilePath(alert.id, clearVideo: true);
            }
        }

        return CleanupResult(
            filesDeleted: filesDeleted,
            freedMB: freedBytes ~/ (1024 * 1024),
        );
    }

    /// 超过存储上限时按优先级清理。
    ///
    /// 优先级：已同步视频 → 已同步截图。
    /// 若清理后仍超出上限，标记 [CleanupResult.limitExceeded] 为 true。
    Future<CleanupResult> cleanIfOverLimit() async {
        final usage = await getStorageUsageMB();
        if (usage <= maxStorageMB) return CleanupResult.empty();

        final result = await cleanSyncedFiles();

        final postUsage = await getStorageUsageMB();
        return CleanupResult(
            filesDeleted: result.filesDeleted,
            freedMB: result.freedMB,
            limitExceeded: postUsage > maxStorageMB,
        );
    }
}
