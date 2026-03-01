import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'database.g.dart';

/// 应用本地数据库。
///
/// 基于 drift 实现的 SQLite 持久化层，支持预警记录、同步队列、
/// 模型管理、检测模板和设备信息的离线存储与查询。
@DriftDatabase(tables: [
    AlertRecords,
    DetectionTemplates,
    Devices,
    ModelManifests,
    SyncQueue,
])
class AppDatabase extends _$AppDatabase {
    /// 创建数据库实例，使用默认的文件存储连接。
    AppDatabase() : super(_openConnection());

    /// 创建测试用数据库实例。
    ///
    /// [e] 通常传入 `NativeDatabase.memory()` 实现内存数据库。
    AppDatabase.forTesting(super.e);

    @override
    int get schemaVersion => 2;

    @override
    MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
            await m.createAll();
            await _insertDefaultDevices();
        },
        onUpgrade: (m, from, to) async {
            if (from < 2) {
                await m.addColumn(devices, devices.source);
                await _insertDefaultDevices();
            }
        },
    );

    /// 首次启动插入默认本地摄像头设备。
    Future<void> _insertDefaultDevices() async {
        await into(devices).insert(DevicesCompanion.insert(
            name: '本地摄像头',
            deviceType: 'camera',
            source: const Value('local'),
            status: const Value(1),
        ));
    }

    // ==================== Devices ====================

    /// 插入设备。
    ///
    /// [device] 设备数据。
    /// 返回新记录的自增 ID。
    Future<int> insertDevice(DevicesCompanion device) {
        return into(devices).insert(device);
    }

    /// 查询所有设备，按更新时间倒序。
    Future<List<Device>> getAllDevices() {
        return (select(devices)
                ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
            .get();
    }

    /// 查询在线设备（status = 1）。
    Future<List<Device>> getOnlineDevices() {
        return (select(devices)
                ..where((t) => t.status.equals(1))
                ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
            .get();
    }

    /// 更新设备状态。
    ///
    /// [id] 设备主键。
    /// [status] 目标状态：0=离线, 1=在线。
    Future<bool> updateDeviceStatus(int id, int status) async {
        final count = await (update(devices)
                ..where((t) => t.id.equals(id)))
            .write(DevicesCompanion(
                status: Value(status),
                updatedAt: Value(DateTime.now()),
            ));
        return count > 0;
    }

    /// 删除设备。
    ///
    /// [id] 设备主键。
    Future<bool> deleteDevice(int id) async {
        final count = await (delete(devices)
                ..where((t) => t.id.equals(id)))
            .go();
        return count > 0;
    }

    // ==================== AlertRecords ====================

    /// 插入一条预警记录。
    ///
    /// [alert] 预警记录数据。
    /// 返回新记录的行 ID。
    Future<int> insertAlert(AlertRecordsCompanion alert) {
        return into(alertRecords).insert(alert);
    }

    /// 查询所有未同步的预警记录（syncStatus = 0）。
    Future<List<AlertRecord>> getUnsyncedAlerts() {
        return (select(alertRecords)
                ..where((t) => t.syncStatus.equals(0)))
            .get();
    }

    /// 更新预警记录的同步状态。
    ///
    /// [id] 记录主键。
    /// [status] 目标同步状态：0=pending, 1=synced, 2=failed。
    /// [serverId] 同步成功后由服务端返回的 ID（可选）。
    /// 返回是否更新成功。
    Future<bool> updateAlertSyncStatus(
        int id,
        int status, {
        int? serverId,
    }) async {
        final count = await (update(alertRecords)
                ..where((t) => t.id.equals(id)))
            .write(AlertRecordsCompanion(
                syncStatus: Value(status),
                serverId: Value(serverId),
            ));
        return count > 0;
    }

    /// 查询已同步的预警记录（syncStatus = 1）。
    Future<List<AlertRecord>> getSyncedAlerts() {
        return (select(alertRecords)
                ..where((t) => t.syncStatus.equals(1)))
            .get();
    }

    /// 清空预警记录的文件路径字段。
    ///
    /// [id] 记录主键。
    /// [clearSnapshot] 是否清除截图路径。
    /// [clearVideo] 是否清除视频路径。
    Future<bool> clearAlertFilePath(
        int id, {
        bool clearSnapshot = false,
        bool clearVideo = false,
    }) async {
        final values = <String, dynamic>{};
        if (clearSnapshot) values['snapshot_path'] = null;
        if (clearVideo) values['video_clip_path'] = null;
        if (values.isEmpty) return false;

        final count = await (update(alertRecords)
                ..where((t) => t.id.equals(id)))
            .write(AlertRecordsCompanion(
                snapshotPath: clearSnapshot
                    ? const Value(null)
                    : const Value.absent(),
                videoClipPath: clearVideo
                    ? const Value(null)
                    : const Value.absent(),
            ));
        return count > 0;
    }

    // ==================== SyncQueue ====================

    /// 添加一条同步任务到队列。
    ///
    /// [task] 同步任务数据。
    /// 返回新任务的自增 ID。
    Future<int> addSyncTask(SyncQueueCompanion task) {
        return into(syncQueue).insert(task);
    }

    /// 查询待执行的同步任务，按优先级降序排列。
    ///
    /// [limit] 最大返回条数，默认 10。
    Future<List<SyncQueueData>> getPendingTasks({int limit = 10}) {
        return (select(syncQueue)
                ..where((t) => t.status.equals('pending'))
                ..orderBy([
                    (t) => OrderingTerm.desc(t.priority),
                    (t) => OrderingTerm.asc(t.createdAt),
                ])
                ..limit(limit))
            .get();
    }

    /// 更新同步任务状态。
    ///
    /// [id] 任务主键。
    /// [status] 目标状态，如 'pending'、'processing'、'completed'、'failed'。
    /// [retryCount] 重试次数（可选）。
    /// 返回是否更新成功。
    Future<bool> updateTaskStatus(
        int id,
        String status, {
        int? retryCount,
    }) async {
        final companion = SyncQueueCompanion(
            status: Value(status),
        );
        if (retryCount != null) {
            final count = await (update(syncQueue)
                    ..where((t) => t.id.equals(id)))
                .write(SyncQueueCompanion(
                    status: Value(status),
                    retryCount: Value(retryCount),
                ));
            return count > 0;
        }
        final count = await (update(syncQueue)
                ..where((t) => t.id.equals(id)))
            .write(companion);
        return count > 0;
    }

    /// 更新同步任务的 payload 内容（用于断点续传等场景）。
    ///
    /// [id] 任务主键。
    /// [payloadJson] 新的 payload JSON 字符串。
    Future<bool> updateTaskPayload(int id, String payloadJson) async {
        final count = await (update(syncQueue)
                ..where((t) => t.id.equals(id)))
            .write(SyncQueueCompanion(
                payloadJson: Value(payloadJson),
            ));
        return count > 0;
    }

    // ==================== ModelManifests ====================

    /// 查询当前激活的模型（isActive = 1）。
    ///
    /// 返回激活的模型记录，若无激活模型则返回 null。
    Future<ModelManifest?> getActiveModel() {
        return (select(modelManifests)
                ..where((t) => t.isActive.equals(1))
                ..limit(1))
            .getSingleOrNull();
    }

    /// 插入或更新模型记录。
    ///
    /// [model] 模型清单数据。
    /// 返回受影响的行 ID。
    Future<int> upsertModel(ModelManifestsCompanion model) {
        return into(modelManifests).insertOnConflictUpdate(model);
    }

    // ==================== DetectionTemplates ====================

    /// 查询所有激活的检测模板（status = 1）。
    Future<List<DetectionTemplate>> getActiveTemplates() {
        return (select(detectionTemplates)
                ..where((t) => t.status.equals(1)))
            .get();
    }
}

/// 打开数据库文件连接。
LazyDatabase _openConnection() {
    return LazyDatabase(() async {
        final dir = await getApplicationDocumentsDirectory();
        final file = File(p.join(dir.path, 'flyai.db'));
        return NativeDatabase.createInBackground(file);
    });
}
