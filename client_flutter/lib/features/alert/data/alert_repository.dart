import 'package:drift/drift.dart';

import '../../../core/storage/database.dart';

/// 预警记录仓库。
///
/// 封装本地预警数据的查询和写入操作，基于 [AppDatabase] 实现离线存储。
class AlertRepository {
    final AppDatabase _db;

    /// 创建预警记录仓库。
    ///
    /// [db] 本地数据库实例。
    AlertRepository(this._db);

    /// 分页查询本地预警记录，按预警时间倒序排列。
    ///
    /// [limit] 每页条数，默认 20。
    /// [offset] 偏移量，默认 0。
    Future<List<AlertRecord>> getLocalAlerts({
        int limit = 20,
        int offset = 0,
    }) {
        return (_db.select(_db.alertRecords)
                ..orderBy([
                    (t) => OrderingTerm.desc(t.alertTime),
                ])
                ..limit(limit, offset: offset))
            .get();
    }

    /// 保存一条预警记录到本地数据库。
    ///
    /// [id] 预警 ID。
    /// [deviceId] 设备 ID。
    /// [alertType] 预警类型。
    /// [alertLevel] 预警等级（1=低, 2=中, 3=高）。
    /// [confidence] 置信度。
    /// [alertTime] 预警发生时间。
    /// [latitude] 纬度（可选）。
    /// [longitude] 经度（可选）。
    /// [snapshotPath] 快照路径（可选）。
    /// [videoClipPath] 视频片段路径（可选）。
    Future<int> saveLocalAlert({
        required int id,
        required int deviceId,
        required String alertType,
        int alertLevel = 1,
        required double confidence,
        required DateTime alertTime,
        double? latitude,
        double? longitude,
        String? snapshotPath,
        String? videoClipPath,
    }) {
        return _db.insertAlert(AlertRecordsCompanion(
            id: Value(id),
            deviceId: Value(deviceId),
            alertType: Value(alertType),
            alertLevel: Value(alertLevel),
            confidence: Value(confidence),
            alertTime: Value(alertTime),
            latitude: Value(latitude),
            longitude: Value(longitude),
            snapshotPath: Value(snapshotPath),
            videoClipPath: Value(videoClipPath),
        ));
    }
}
