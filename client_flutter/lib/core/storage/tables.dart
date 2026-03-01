import 'package:drift/drift.dart';

/// 预警记录表。
///
/// 存储端侧检测产生的预警数据，包含位置、截图、同步状态等信息。
class AlertRecords extends Table {
    IntColumn get id => integer()();
    IntColumn get missionId => integer().nullable()();
    IntColumn get deviceId => integer()();
    TextColumn get alertType => text().withLength(max: 50)();
    IntColumn get alertLevel => integer().withDefault(const Constant(1))();
    RealColumn get confidence => real()();
    RealColumn get latitude => real().nullable()();
    RealColumn get longitude => real().nullable()();
    RealColumn get altitude => real().nullable()();
    TextColumn get snapshotPath => text().nullable()();
    TextColumn get videoClipPath => text().nullable()();
    /// 0 = 非误报, 1 = 误报
    IntColumn get isFalseAlarm => integer().withDefault(const Constant(0))();
    /// 0 = pending, 1 = synced, 2 = failed
    IntColumn get syncStatus => integer().withDefault(const Constant(0))();
    TextColumn get syncDetail => text().nullable()();
    IntColumn get serverId => integer().nullable()();
    DateTimeColumn get alertTime => dateTime()();
    DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

    @override
    Set<Column> get primaryKey => {id};
}

/// 检测模板表。
///
/// 存储检测场景的配置模板，关联模型及检测规则。
class DetectionTemplates extends Table {
    IntColumn get id => integer()();
    TextColumn get name => text().withLength(max: 100)();
    TextColumn get description => text().nullable()();
    IntColumn get modelId => integer().nullable()();
    IntColumn get status => integer().withDefault(const Constant(1))();
    TextColumn get targetsJson => text().withDefault(const Constant('[]'))();
    TextColumn get rulesJson => text().withDefault(const Constant('[]'))();
    DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

    @override
    Set<Column> get primaryKey => {id};
}

/// 设备表。
///
/// 存储无人机、摄像头等端侧设备的基本信息、视频来源及状态。
class Devices extends Table {
    IntColumn get id => integer().autoIncrement()();
    TextColumn get name => text().withLength(max: 100)();
    TextColumn get deviceType => text().withLength(max: 20)();
    /// 视频来源：'local' 表示本地摄像头，其他为流媒体 URL（RTSP/RTMP 等）。
    TextColumn get source => text().withDefault(const Constant('local'))();
    IntColumn get status => integer().withDefault(const Constant(1))();
    DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// 模型清单表。
///
/// 管理 TFLite 模型文件的元信息：版本、路径、标签、激活状态。
class ModelManifests extends Table {
    IntColumn get id => integer()();
    TextColumn get name => text().withLength(max: 100)();
    TextColumn get version => text().withLength(max: 50)();
    TextColumn get filePath => text()();
    IntColumn get fileSize => integer()();
    TextColumn get fileMd5 => text().withLength(max: 32)();
    TextColumn get labelsJson => text().withDefault(const Constant('[]'))();
    /// 0 = 非激活, 1 = 激活
    IntColumn get isActive => integer().withDefault(const Constant(0))();
    DateTimeColumn get downloadedAt => dateTime().withDefault(currentDateAndTime)();

    @override
    Set<Column> get primaryKey => {id};
}

/// 同步队列表。
///
/// 离线场景下暂存待同步到后端的操作，支持优先级和重试机制。
class SyncQueue extends Table {
    IntColumn get id => integer().autoIncrement()();
    TextColumn get action => text().withLength(max: 50)();
    TextColumn get payloadJson => text()();
    IntColumn get priority => integer().withDefault(const Constant(0))();
    IntColumn get retryCount => integer().withDefault(const Constant(0))();
    DateTimeColumn get nextRetryAt => dateTime().nullable()();
    TextColumn get status => text().withDefault(const Constant('pending'))();
    DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
