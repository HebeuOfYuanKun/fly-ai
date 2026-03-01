// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AlertRecordsTable extends AlertRecords
    with TableInfo<$AlertRecordsTable, AlertRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlertRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _missionIdMeta = const VerificationMeta(
    'missionId',
  );
  @override
  late final GeneratedColumn<int> missionId = GeneratedColumn<int>(
    'mission_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<int> deviceId = GeneratedColumn<int>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alertTypeMeta = const VerificationMeta(
    'alertType',
  );
  @override
  late final GeneratedColumn<String> alertType = GeneratedColumn<String>(
    'alert_type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 50),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alertLevelMeta = const VerificationMeta(
    'alertLevel',
  );
  @override
  late final GeneratedColumn<int> alertLevel = GeneratedColumn<int>(
    'alert_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _altitudeMeta = const VerificationMeta(
    'altitude',
  );
  @override
  late final GeneratedColumn<double> altitude = GeneratedColumn<double>(
    'altitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snapshotPathMeta = const VerificationMeta(
    'snapshotPath',
  );
  @override
  late final GeneratedColumn<String> snapshotPath = GeneratedColumn<String>(
    'snapshot_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _videoClipPathMeta = const VerificationMeta(
    'videoClipPath',
  );
  @override
  late final GeneratedColumn<String> videoClipPath = GeneratedColumn<String>(
    'video_clip_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFalseAlarmMeta = const VerificationMeta(
    'isFalseAlarm',
  );
  @override
  late final GeneratedColumn<int> isFalseAlarm = GeneratedColumn<int>(
    'is_false_alarm',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<int> syncStatus = GeneratedColumn<int>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncDetailMeta = const VerificationMeta(
    'syncDetail',
  );
  @override
  late final GeneratedColumn<String> syncDetail = GeneratedColumn<String>(
    'sync_detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alertTimeMeta = const VerificationMeta(
    'alertTime',
  );
  @override
  late final GeneratedColumn<DateTime> alertTime = GeneratedColumn<DateTime>(
    'alert_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    missionId,
    deviceId,
    alertType,
    alertLevel,
    confidence,
    latitude,
    longitude,
    altitude,
    snapshotPath,
    videoClipPath,
    isFalseAlarm,
    syncStatus,
    syncDetail,
    serverId,
    alertTime,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alert_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlertRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('mission_id')) {
      context.handle(
        _missionIdMeta,
        missionId.isAcceptableOrUnknown(data['mission_id']!, _missionIdMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('alert_type')) {
      context.handle(
        _alertTypeMeta,
        alertType.isAcceptableOrUnknown(data['alert_type']!, _alertTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_alertTypeMeta);
    }
    if (data.containsKey('alert_level')) {
      context.handle(
        _alertLevelMeta,
        alertLevel.isAcceptableOrUnknown(data['alert_level']!, _alertLevelMeta),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('altitude')) {
      context.handle(
        _altitudeMeta,
        altitude.isAcceptableOrUnknown(data['altitude']!, _altitudeMeta),
      );
    }
    if (data.containsKey('snapshot_path')) {
      context.handle(
        _snapshotPathMeta,
        snapshotPath.isAcceptableOrUnknown(
          data['snapshot_path']!,
          _snapshotPathMeta,
        ),
      );
    }
    if (data.containsKey('video_clip_path')) {
      context.handle(
        _videoClipPathMeta,
        videoClipPath.isAcceptableOrUnknown(
          data['video_clip_path']!,
          _videoClipPathMeta,
        ),
      );
    }
    if (data.containsKey('is_false_alarm')) {
      context.handle(
        _isFalseAlarmMeta,
        isFalseAlarm.isAcceptableOrUnknown(
          data['is_false_alarm']!,
          _isFalseAlarmMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('sync_detail')) {
      context.handle(
        _syncDetailMeta,
        syncDetail.isAcceptableOrUnknown(data['sync_detail']!, _syncDetailMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('alert_time')) {
      context.handle(
        _alertTimeMeta,
        alertTime.isAcceptableOrUnknown(data['alert_time']!, _alertTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_alertTimeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlertRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlertRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      missionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mission_id'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}device_id'],
      )!,
      alertType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alert_type'],
      )!,
      alertLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alert_level'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      altitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}altitude'],
      ),
      snapshotPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot_path'],
      ),
      videoClipPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_clip_path'],
      ),
      isFalseAlarm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_false_alarm'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_status'],
      )!,
      syncDetail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_detail'],
      ),
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      alertTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}alert_time'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AlertRecordsTable createAlias(String alias) {
    return $AlertRecordsTable(attachedDatabase, alias);
  }
}

class AlertRecord extends DataClass implements Insertable<AlertRecord> {
  final int id;
  final int? missionId;
  final int deviceId;
  final String alertType;
  final int alertLevel;
  final double confidence;
  final double? latitude;
  final double? longitude;
  final double? altitude;
  final String? snapshotPath;
  final String? videoClipPath;

  /// 0 = 非误报, 1 = 误报
  final int isFalseAlarm;

  /// 0 = pending, 1 = synced, 2 = failed
  final int syncStatus;
  final String? syncDetail;
  final int? serverId;
  final DateTime alertTime;
  final DateTime createdAt;
  const AlertRecord({
    required this.id,
    this.missionId,
    required this.deviceId,
    required this.alertType,
    required this.alertLevel,
    required this.confidence,
    this.latitude,
    this.longitude,
    this.altitude,
    this.snapshotPath,
    this.videoClipPath,
    required this.isFalseAlarm,
    required this.syncStatus,
    this.syncDetail,
    this.serverId,
    required this.alertTime,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || missionId != null) {
      map['mission_id'] = Variable<int>(missionId);
    }
    map['device_id'] = Variable<int>(deviceId);
    map['alert_type'] = Variable<String>(alertType);
    map['alert_level'] = Variable<int>(alertLevel);
    map['confidence'] = Variable<double>(confidence);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || altitude != null) {
      map['altitude'] = Variable<double>(altitude);
    }
    if (!nullToAbsent || snapshotPath != null) {
      map['snapshot_path'] = Variable<String>(snapshotPath);
    }
    if (!nullToAbsent || videoClipPath != null) {
      map['video_clip_path'] = Variable<String>(videoClipPath);
    }
    map['is_false_alarm'] = Variable<int>(isFalseAlarm);
    map['sync_status'] = Variable<int>(syncStatus);
    if (!nullToAbsent || syncDetail != null) {
      map['sync_detail'] = Variable<String>(syncDetail);
    }
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    map['alert_time'] = Variable<DateTime>(alertTime);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AlertRecordsCompanion toCompanion(bool nullToAbsent) {
    return AlertRecordsCompanion(
      id: Value(id),
      missionId: missionId == null && nullToAbsent
          ? const Value.absent()
          : Value(missionId),
      deviceId: Value(deviceId),
      alertType: Value(alertType),
      alertLevel: Value(alertLevel),
      confidence: Value(confidence),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      altitude: altitude == null && nullToAbsent
          ? const Value.absent()
          : Value(altitude),
      snapshotPath: snapshotPath == null && nullToAbsent
          ? const Value.absent()
          : Value(snapshotPath),
      videoClipPath: videoClipPath == null && nullToAbsent
          ? const Value.absent()
          : Value(videoClipPath),
      isFalseAlarm: Value(isFalseAlarm),
      syncStatus: Value(syncStatus),
      syncDetail: syncDetail == null && nullToAbsent
          ? const Value.absent()
          : Value(syncDetail),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      alertTime: Value(alertTime),
      createdAt: Value(createdAt),
    );
  }

  factory AlertRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlertRecord(
      id: serializer.fromJson<int>(json['id']),
      missionId: serializer.fromJson<int?>(json['missionId']),
      deviceId: serializer.fromJson<int>(json['deviceId']),
      alertType: serializer.fromJson<String>(json['alertType']),
      alertLevel: serializer.fromJson<int>(json['alertLevel']),
      confidence: serializer.fromJson<double>(json['confidence']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      altitude: serializer.fromJson<double?>(json['altitude']),
      snapshotPath: serializer.fromJson<String?>(json['snapshotPath']),
      videoClipPath: serializer.fromJson<String?>(json['videoClipPath']),
      isFalseAlarm: serializer.fromJson<int>(json['isFalseAlarm']),
      syncStatus: serializer.fromJson<int>(json['syncStatus']),
      syncDetail: serializer.fromJson<String?>(json['syncDetail']),
      serverId: serializer.fromJson<int?>(json['serverId']),
      alertTime: serializer.fromJson<DateTime>(json['alertTime']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'missionId': serializer.toJson<int?>(missionId),
      'deviceId': serializer.toJson<int>(deviceId),
      'alertType': serializer.toJson<String>(alertType),
      'alertLevel': serializer.toJson<int>(alertLevel),
      'confidence': serializer.toJson<double>(confidence),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'altitude': serializer.toJson<double?>(altitude),
      'snapshotPath': serializer.toJson<String?>(snapshotPath),
      'videoClipPath': serializer.toJson<String?>(videoClipPath),
      'isFalseAlarm': serializer.toJson<int>(isFalseAlarm),
      'syncStatus': serializer.toJson<int>(syncStatus),
      'syncDetail': serializer.toJson<String?>(syncDetail),
      'serverId': serializer.toJson<int?>(serverId),
      'alertTime': serializer.toJson<DateTime>(alertTime),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AlertRecord copyWith({
    int? id,
    Value<int?> missionId = const Value.absent(),
    int? deviceId,
    String? alertType,
    int? alertLevel,
    double? confidence,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<double?> altitude = const Value.absent(),
    Value<String?> snapshotPath = const Value.absent(),
    Value<String?> videoClipPath = const Value.absent(),
    int? isFalseAlarm,
    int? syncStatus,
    Value<String?> syncDetail = const Value.absent(),
    Value<int?> serverId = const Value.absent(),
    DateTime? alertTime,
    DateTime? createdAt,
  }) => AlertRecord(
    id: id ?? this.id,
    missionId: missionId.present ? missionId.value : this.missionId,
    deviceId: deviceId ?? this.deviceId,
    alertType: alertType ?? this.alertType,
    alertLevel: alertLevel ?? this.alertLevel,
    confidence: confidence ?? this.confidence,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    altitude: altitude.present ? altitude.value : this.altitude,
    snapshotPath: snapshotPath.present ? snapshotPath.value : this.snapshotPath,
    videoClipPath: videoClipPath.present
        ? videoClipPath.value
        : this.videoClipPath,
    isFalseAlarm: isFalseAlarm ?? this.isFalseAlarm,
    syncStatus: syncStatus ?? this.syncStatus,
    syncDetail: syncDetail.present ? syncDetail.value : this.syncDetail,
    serverId: serverId.present ? serverId.value : this.serverId,
    alertTime: alertTime ?? this.alertTime,
    createdAt: createdAt ?? this.createdAt,
  );
  AlertRecord copyWithCompanion(AlertRecordsCompanion data) {
    return AlertRecord(
      id: data.id.present ? data.id.value : this.id,
      missionId: data.missionId.present ? data.missionId.value : this.missionId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      alertType: data.alertType.present ? data.alertType.value : this.alertType,
      alertLevel: data.alertLevel.present
          ? data.alertLevel.value
          : this.alertLevel,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      altitude: data.altitude.present ? data.altitude.value : this.altitude,
      snapshotPath: data.snapshotPath.present
          ? data.snapshotPath.value
          : this.snapshotPath,
      videoClipPath: data.videoClipPath.present
          ? data.videoClipPath.value
          : this.videoClipPath,
      isFalseAlarm: data.isFalseAlarm.present
          ? data.isFalseAlarm.value
          : this.isFalseAlarm,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      syncDetail: data.syncDetail.present
          ? data.syncDetail.value
          : this.syncDetail,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      alertTime: data.alertTime.present ? data.alertTime.value : this.alertTime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlertRecord(')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('deviceId: $deviceId, ')
          ..write('alertType: $alertType, ')
          ..write('alertLevel: $alertLevel, ')
          ..write('confidence: $confidence, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('altitude: $altitude, ')
          ..write('snapshotPath: $snapshotPath, ')
          ..write('videoClipPath: $videoClipPath, ')
          ..write('isFalseAlarm: $isFalseAlarm, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('syncDetail: $syncDetail, ')
          ..write('serverId: $serverId, ')
          ..write('alertTime: $alertTime, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    missionId,
    deviceId,
    alertType,
    alertLevel,
    confidence,
    latitude,
    longitude,
    altitude,
    snapshotPath,
    videoClipPath,
    isFalseAlarm,
    syncStatus,
    syncDetail,
    serverId,
    alertTime,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlertRecord &&
          other.id == this.id &&
          other.missionId == this.missionId &&
          other.deviceId == this.deviceId &&
          other.alertType == this.alertType &&
          other.alertLevel == this.alertLevel &&
          other.confidence == this.confidence &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.altitude == this.altitude &&
          other.snapshotPath == this.snapshotPath &&
          other.videoClipPath == this.videoClipPath &&
          other.isFalseAlarm == this.isFalseAlarm &&
          other.syncStatus == this.syncStatus &&
          other.syncDetail == this.syncDetail &&
          other.serverId == this.serverId &&
          other.alertTime == this.alertTime &&
          other.createdAt == this.createdAt);
}

class AlertRecordsCompanion extends UpdateCompanion<AlertRecord> {
  final Value<int> id;
  final Value<int?> missionId;
  final Value<int> deviceId;
  final Value<String> alertType;
  final Value<int> alertLevel;
  final Value<double> confidence;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> altitude;
  final Value<String?> snapshotPath;
  final Value<String?> videoClipPath;
  final Value<int> isFalseAlarm;
  final Value<int> syncStatus;
  final Value<String?> syncDetail;
  final Value<int?> serverId;
  final Value<DateTime> alertTime;
  final Value<DateTime> createdAt;
  const AlertRecordsCompanion({
    this.id = const Value.absent(),
    this.missionId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.alertType = const Value.absent(),
    this.alertLevel = const Value.absent(),
    this.confidence = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.altitude = const Value.absent(),
    this.snapshotPath = const Value.absent(),
    this.videoClipPath = const Value.absent(),
    this.isFalseAlarm = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.syncDetail = const Value.absent(),
    this.serverId = const Value.absent(),
    this.alertTime = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AlertRecordsCompanion.insert({
    this.id = const Value.absent(),
    this.missionId = const Value.absent(),
    required int deviceId,
    required String alertType,
    this.alertLevel = const Value.absent(),
    required double confidence,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.altitude = const Value.absent(),
    this.snapshotPath = const Value.absent(),
    this.videoClipPath = const Value.absent(),
    this.isFalseAlarm = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.syncDetail = const Value.absent(),
    this.serverId = const Value.absent(),
    required DateTime alertTime,
    this.createdAt = const Value.absent(),
  }) : deviceId = Value(deviceId),
       alertType = Value(alertType),
       confidence = Value(confidence),
       alertTime = Value(alertTime);
  static Insertable<AlertRecord> custom({
    Expression<int>? id,
    Expression<int>? missionId,
    Expression<int>? deviceId,
    Expression<String>? alertType,
    Expression<int>? alertLevel,
    Expression<double>? confidence,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? altitude,
    Expression<String>? snapshotPath,
    Expression<String>? videoClipPath,
    Expression<int>? isFalseAlarm,
    Expression<int>? syncStatus,
    Expression<String>? syncDetail,
    Expression<int>? serverId,
    Expression<DateTime>? alertTime,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (missionId != null) 'mission_id': missionId,
      if (deviceId != null) 'device_id': deviceId,
      if (alertType != null) 'alert_type': alertType,
      if (alertLevel != null) 'alert_level': alertLevel,
      if (confidence != null) 'confidence': confidence,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (altitude != null) 'altitude': altitude,
      if (snapshotPath != null) 'snapshot_path': snapshotPath,
      if (videoClipPath != null) 'video_clip_path': videoClipPath,
      if (isFalseAlarm != null) 'is_false_alarm': isFalseAlarm,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (syncDetail != null) 'sync_detail': syncDetail,
      if (serverId != null) 'server_id': serverId,
      if (alertTime != null) 'alert_time': alertTime,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AlertRecordsCompanion copyWith({
    Value<int>? id,
    Value<int?>? missionId,
    Value<int>? deviceId,
    Value<String>? alertType,
    Value<int>? alertLevel,
    Value<double>? confidence,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<double?>? altitude,
    Value<String?>? snapshotPath,
    Value<String?>? videoClipPath,
    Value<int>? isFalseAlarm,
    Value<int>? syncStatus,
    Value<String?>? syncDetail,
    Value<int?>? serverId,
    Value<DateTime>? alertTime,
    Value<DateTime>? createdAt,
  }) {
    return AlertRecordsCompanion(
      id: id ?? this.id,
      missionId: missionId ?? this.missionId,
      deviceId: deviceId ?? this.deviceId,
      alertType: alertType ?? this.alertType,
      alertLevel: alertLevel ?? this.alertLevel,
      confidence: confidence ?? this.confidence,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      altitude: altitude ?? this.altitude,
      snapshotPath: snapshotPath ?? this.snapshotPath,
      videoClipPath: videoClipPath ?? this.videoClipPath,
      isFalseAlarm: isFalseAlarm ?? this.isFalseAlarm,
      syncStatus: syncStatus ?? this.syncStatus,
      syncDetail: syncDetail ?? this.syncDetail,
      serverId: serverId ?? this.serverId,
      alertTime: alertTime ?? this.alertTime,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (missionId.present) {
      map['mission_id'] = Variable<int>(missionId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<int>(deviceId.value);
    }
    if (alertType.present) {
      map['alert_type'] = Variable<String>(alertType.value);
    }
    if (alertLevel.present) {
      map['alert_level'] = Variable<int>(alertLevel.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (altitude.present) {
      map['altitude'] = Variable<double>(altitude.value);
    }
    if (snapshotPath.present) {
      map['snapshot_path'] = Variable<String>(snapshotPath.value);
    }
    if (videoClipPath.present) {
      map['video_clip_path'] = Variable<String>(videoClipPath.value);
    }
    if (isFalseAlarm.present) {
      map['is_false_alarm'] = Variable<int>(isFalseAlarm.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<int>(syncStatus.value);
    }
    if (syncDetail.present) {
      map['sync_detail'] = Variable<String>(syncDetail.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (alertTime.present) {
      map['alert_time'] = Variable<DateTime>(alertTime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlertRecordsCompanion(')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('deviceId: $deviceId, ')
          ..write('alertType: $alertType, ')
          ..write('alertLevel: $alertLevel, ')
          ..write('confidence: $confidence, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('altitude: $altitude, ')
          ..write('snapshotPath: $snapshotPath, ')
          ..write('videoClipPath: $videoClipPath, ')
          ..write('isFalseAlarm: $isFalseAlarm, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('syncDetail: $syncDetail, ')
          ..write('serverId: $serverId, ')
          ..write('alertTime: $alertTime, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $DetectionTemplatesTable extends DetectionTemplates
    with TableInfo<$DetectionTemplatesTable, DetectionTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DetectionTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 100),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelIdMeta = const VerificationMeta(
    'modelId',
  );
  @override
  late final GeneratedColumn<int> modelId = GeneratedColumn<int>(
    'model_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<int> status = GeneratedColumn<int>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _targetsJsonMeta = const VerificationMeta(
    'targetsJson',
  );
  @override
  late final GeneratedColumn<String> targetsJson = GeneratedColumn<String>(
    'targets_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _rulesJsonMeta = const VerificationMeta(
    'rulesJson',
  );
  @override
  late final GeneratedColumn<String> rulesJson = GeneratedColumn<String>(
    'rules_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    modelId,
    status,
    targetsJson,
    rulesJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'detection_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<DetectionTemplate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('model_id')) {
      context.handle(
        _modelIdMeta,
        modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('targets_json')) {
      context.handle(
        _targetsJsonMeta,
        targetsJson.isAcceptableOrUnknown(
          data['targets_json']!,
          _targetsJsonMeta,
        ),
      );
    }
    if (data.containsKey('rules_json')) {
      context.handle(
        _rulesJsonMeta,
        rulesJson.isAcceptableOrUnknown(data['rules_json']!, _rulesJsonMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DetectionTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DetectionTemplate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      modelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}model_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status'],
      )!,
      targetsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}targets_json'],
      )!,
      rulesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rules_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DetectionTemplatesTable createAlias(String alias) {
    return $DetectionTemplatesTable(attachedDatabase, alias);
  }
}

class DetectionTemplate extends DataClass
    implements Insertable<DetectionTemplate> {
  final int id;
  final String name;
  final String? description;
  final int? modelId;
  final int status;
  final String targetsJson;
  final String rulesJson;
  final DateTime updatedAt;
  const DetectionTemplate({
    required this.id,
    required this.name,
    this.description,
    this.modelId,
    required this.status,
    required this.targetsJson,
    required this.rulesJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || modelId != null) {
      map['model_id'] = Variable<int>(modelId);
    }
    map['status'] = Variable<int>(status);
    map['targets_json'] = Variable<String>(targetsJson);
    map['rules_json'] = Variable<String>(rulesJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DetectionTemplatesCompanion toCompanion(bool nullToAbsent) {
    return DetectionTemplatesCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      modelId: modelId == null && nullToAbsent
          ? const Value.absent()
          : Value(modelId),
      status: Value(status),
      targetsJson: Value(targetsJson),
      rulesJson: Value(rulesJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory DetectionTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DetectionTemplate(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      modelId: serializer.fromJson<int?>(json['modelId']),
      status: serializer.fromJson<int>(json['status']),
      targetsJson: serializer.fromJson<String>(json['targetsJson']),
      rulesJson: serializer.fromJson<String>(json['rulesJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'modelId': serializer.toJson<int?>(modelId),
      'status': serializer.toJson<int>(status),
      'targetsJson': serializer.toJson<String>(targetsJson),
      'rulesJson': serializer.toJson<String>(rulesJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DetectionTemplate copyWith({
    int? id,
    String? name,
    Value<String?> description = const Value.absent(),
    Value<int?> modelId = const Value.absent(),
    int? status,
    String? targetsJson,
    String? rulesJson,
    DateTime? updatedAt,
  }) => DetectionTemplate(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    modelId: modelId.present ? modelId.value : this.modelId,
    status: status ?? this.status,
    targetsJson: targetsJson ?? this.targetsJson,
    rulesJson: rulesJson ?? this.rulesJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DetectionTemplate copyWithCompanion(DetectionTemplatesCompanion data) {
    return DetectionTemplate(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      status: data.status.present ? data.status.value : this.status,
      targetsJson: data.targetsJson.present
          ? data.targetsJson.value
          : this.targetsJson,
      rulesJson: data.rulesJson.present ? data.rulesJson.value : this.rulesJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DetectionTemplate(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('modelId: $modelId, ')
          ..write('status: $status, ')
          ..write('targetsJson: $targetsJson, ')
          ..write('rulesJson: $rulesJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    modelId,
    status,
    targetsJson,
    rulesJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DetectionTemplate &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.modelId == this.modelId &&
          other.status == this.status &&
          other.targetsJson == this.targetsJson &&
          other.rulesJson == this.rulesJson &&
          other.updatedAt == this.updatedAt);
}

class DetectionTemplatesCompanion extends UpdateCompanion<DetectionTemplate> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<int?> modelId;
  final Value<int> status;
  final Value<String> targetsJson;
  final Value<String> rulesJson;
  final Value<DateTime> updatedAt;
  const DetectionTemplatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.modelId = const Value.absent(),
    this.status = const Value.absent(),
    this.targetsJson = const Value.absent(),
    this.rulesJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DetectionTemplatesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.modelId = const Value.absent(),
    this.status = const Value.absent(),
    this.targetsJson = const Value.absent(),
    this.rulesJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<DetectionTemplate> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<int>? modelId,
    Expression<int>? status,
    Expression<String>? targetsJson,
    Expression<String>? rulesJson,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (modelId != null) 'model_id': modelId,
      if (status != null) 'status': status,
      if (targetsJson != null) 'targets_json': targetsJson,
      if (rulesJson != null) 'rules_json': rulesJson,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DetectionTemplatesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<int?>? modelId,
    Value<int>? status,
    Value<String>? targetsJson,
    Value<String>? rulesJson,
    Value<DateTime>? updatedAt,
  }) {
    return DetectionTemplatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      modelId: modelId ?? this.modelId,
      status: status ?? this.status,
      targetsJson: targetsJson ?? this.targetsJson,
      rulesJson: rulesJson ?? this.rulesJson,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (modelId.present) {
      map['model_id'] = Variable<int>(modelId.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(status.value);
    }
    if (targetsJson.present) {
      map['targets_json'] = Variable<String>(targetsJson.value);
    }
    if (rulesJson.present) {
      map['rules_json'] = Variable<String>(rulesJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DetectionTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('modelId: $modelId, ')
          ..write('status: $status, ')
          ..write('targetsJson: $targetsJson, ')
          ..write('rulesJson: $rulesJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DevicesTable extends Devices with TableInfo<$DevicesTable, Device> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 100),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceTypeMeta = const VerificationMeta(
    'deviceType',
  );
  @override
  late final GeneratedColumn<String> deviceType = GeneratedColumn<String>(
    'device_type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<int> status = GeneratedColumn<int>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    deviceType,
    source,
    status,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<Device> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('device_type')) {
      context.handle(
        _deviceTypeMeta,
        deviceType.isAcceptableOrUnknown(data['device_type']!, _deviceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceTypeMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Device map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Device(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      deviceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_type'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DevicesTable createAlias(String alias) {
    return $DevicesTable(attachedDatabase, alias);
  }
}

class Device extends DataClass implements Insertable<Device> {
  final int id;
  final String name;
  final String deviceType;

  /// 视频来源：'local' 表示本地摄像头，其他为流媒体 URL（RTSP/RTMP 等）。
  final String source;
  final int status;
  final DateTime updatedAt;
  const Device({
    required this.id,
    required this.name,
    required this.deviceType,
    required this.source,
    required this.status,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['device_type'] = Variable<String>(deviceType);
    map['source'] = Variable<String>(source);
    map['status'] = Variable<int>(status);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DevicesCompanion toCompanion(bool nullToAbsent) {
    return DevicesCompanion(
      id: Value(id),
      name: Value(name),
      deviceType: Value(deviceType),
      source: Value(source),
      status: Value(status),
      updatedAt: Value(updatedAt),
    );
  }

  factory Device.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Device(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      deviceType: serializer.fromJson<String>(json['deviceType']),
      source: serializer.fromJson<String>(json['source']),
      status: serializer.fromJson<int>(json['status']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'deviceType': serializer.toJson<String>(deviceType),
      'source': serializer.toJson<String>(source),
      'status': serializer.toJson<int>(status),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Device copyWith({
    int? id,
    String? name,
    String? deviceType,
    String? source,
    int? status,
    DateTime? updatedAt,
  }) => Device(
    id: id ?? this.id,
    name: name ?? this.name,
    deviceType: deviceType ?? this.deviceType,
    source: source ?? this.source,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Device copyWithCompanion(DevicesCompanion data) {
    return Device(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      deviceType: data.deviceType.present
          ? data.deviceType.value
          : this.deviceType,
      source: data.source.present ? data.source.value : this.source,
      status: data.status.present ? data.status.value : this.status,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Device(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('deviceType: $deviceType, ')
          ..write('source: $source, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, deviceType, source, status, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Device &&
          other.id == this.id &&
          other.name == this.name &&
          other.deviceType == this.deviceType &&
          other.source == this.source &&
          other.status == this.status &&
          other.updatedAt == this.updatedAt);
}

class DevicesCompanion extends UpdateCompanion<Device> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> deviceType;
  final Value<String> source;
  final Value<int> status;
  final Value<DateTime> updatedAt;
  const DevicesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.deviceType = const Value.absent(),
    this.source = const Value.absent(),
    this.status = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DevicesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String deviceType,
    this.source = const Value.absent(),
    this.status = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name),
       deviceType = Value(deviceType);
  static Insertable<Device> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? deviceType,
    Expression<String>? source,
    Expression<int>? status,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (deviceType != null) 'device_type': deviceType,
      if (source != null) 'source': source,
      if (status != null) 'status': status,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DevicesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? deviceType,
    Value<String>? source,
    Value<int>? status,
    Value<DateTime>? updatedAt,
  }) {
    return DevicesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      deviceType: deviceType ?? this.deviceType,
      source: source ?? this.source,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (deviceType.present) {
      map['device_type'] = Variable<String>(deviceType.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(status.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevicesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('deviceType: $deviceType, ')
          ..write('source: $source, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ModelManifestsTable extends ModelManifests
    with TableInfo<$ModelManifestsTable, ModelManifest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModelManifestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 100),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 50),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileMd5Meta = const VerificationMeta(
    'fileMd5',
  );
  @override
  late final GeneratedColumn<String> fileMd5 = GeneratedColumn<String>(
    'file_md5',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 32),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelsJsonMeta = const VerificationMeta(
    'labelsJson',
  );
  @override
  late final GeneratedColumn<String> labelsJson = GeneratedColumn<String>(
    'labels_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<int> isActive = GeneratedColumn<int>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _downloadedAtMeta = const VerificationMeta(
    'downloadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> downloadedAt = GeneratedColumn<DateTime>(
    'downloaded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    version,
    filePath,
    fileSize,
    fileMd5,
    labelsJson,
    isActive,
    downloadedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'model_manifests';
  @override
  VerificationContext validateIntegrity(
    Insertable<ModelManifest> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_fileSizeMeta);
    }
    if (data.containsKey('file_md5')) {
      context.handle(
        _fileMd5Meta,
        fileMd5.isAcceptableOrUnknown(data['file_md5']!, _fileMd5Meta),
      );
    } else if (isInserting) {
      context.missing(_fileMd5Meta);
    }
    if (data.containsKey('labels_json')) {
      context.handle(
        _labelsJsonMeta,
        labelsJson.isAcceptableOrUnknown(data['labels_json']!, _labelsJsonMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
        _downloadedAtMeta,
        downloadedAt.isAcceptableOrUnknown(
          data['downloaded_at']!,
          _downloadedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ModelManifest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ModelManifest(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      )!,
      fileMd5: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_md5'],
      )!,
      labelsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}labels_json'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_active'],
      )!,
      downloadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}downloaded_at'],
      )!,
    );
  }

  @override
  $ModelManifestsTable createAlias(String alias) {
    return $ModelManifestsTable(attachedDatabase, alias);
  }
}

class ModelManifest extends DataClass implements Insertable<ModelManifest> {
  final int id;
  final String name;
  final String version;
  final String filePath;
  final int fileSize;
  final String fileMd5;
  final String labelsJson;

  /// 0 = 非激活, 1 = 激活
  final int isActive;
  final DateTime downloadedAt;
  const ModelManifest({
    required this.id,
    required this.name,
    required this.version,
    required this.filePath,
    required this.fileSize,
    required this.fileMd5,
    required this.labelsJson,
    required this.isActive,
    required this.downloadedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['version'] = Variable<String>(version);
    map['file_path'] = Variable<String>(filePath);
    map['file_size'] = Variable<int>(fileSize);
    map['file_md5'] = Variable<String>(fileMd5);
    map['labels_json'] = Variable<String>(labelsJson);
    map['is_active'] = Variable<int>(isActive);
    map['downloaded_at'] = Variable<DateTime>(downloadedAt);
    return map;
  }

  ModelManifestsCompanion toCompanion(bool nullToAbsent) {
    return ModelManifestsCompanion(
      id: Value(id),
      name: Value(name),
      version: Value(version),
      filePath: Value(filePath),
      fileSize: Value(fileSize),
      fileMd5: Value(fileMd5),
      labelsJson: Value(labelsJson),
      isActive: Value(isActive),
      downloadedAt: Value(downloadedAt),
    );
  }

  factory ModelManifest.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ModelManifest(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      version: serializer.fromJson<String>(json['version']),
      filePath: serializer.fromJson<String>(json['filePath']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      fileMd5: serializer.fromJson<String>(json['fileMd5']),
      labelsJson: serializer.fromJson<String>(json['labelsJson']),
      isActive: serializer.fromJson<int>(json['isActive']),
      downloadedAt: serializer.fromJson<DateTime>(json['downloadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'version': serializer.toJson<String>(version),
      'filePath': serializer.toJson<String>(filePath),
      'fileSize': serializer.toJson<int>(fileSize),
      'fileMd5': serializer.toJson<String>(fileMd5),
      'labelsJson': serializer.toJson<String>(labelsJson),
      'isActive': serializer.toJson<int>(isActive),
      'downloadedAt': serializer.toJson<DateTime>(downloadedAt),
    };
  }

  ModelManifest copyWith({
    int? id,
    String? name,
    String? version,
    String? filePath,
    int? fileSize,
    String? fileMd5,
    String? labelsJson,
    int? isActive,
    DateTime? downloadedAt,
  }) => ModelManifest(
    id: id ?? this.id,
    name: name ?? this.name,
    version: version ?? this.version,
    filePath: filePath ?? this.filePath,
    fileSize: fileSize ?? this.fileSize,
    fileMd5: fileMd5 ?? this.fileMd5,
    labelsJson: labelsJson ?? this.labelsJson,
    isActive: isActive ?? this.isActive,
    downloadedAt: downloadedAt ?? this.downloadedAt,
  );
  ModelManifest copyWithCompanion(ModelManifestsCompanion data) {
    return ModelManifest(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      version: data.version.present ? data.version.value : this.version,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      fileMd5: data.fileMd5.present ? data.fileMd5.value : this.fileMd5,
      labelsJson: data.labelsJson.present
          ? data.labelsJson.value
          : this.labelsJson,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      downloadedAt: data.downloadedAt.present
          ? data.downloadedAt.value
          : this.downloadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ModelManifest(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('version: $version, ')
          ..write('filePath: $filePath, ')
          ..write('fileSize: $fileSize, ')
          ..write('fileMd5: $fileMd5, ')
          ..write('labelsJson: $labelsJson, ')
          ..write('isActive: $isActive, ')
          ..write('downloadedAt: $downloadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    version,
    filePath,
    fileSize,
    fileMd5,
    labelsJson,
    isActive,
    downloadedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ModelManifest &&
          other.id == this.id &&
          other.name == this.name &&
          other.version == this.version &&
          other.filePath == this.filePath &&
          other.fileSize == this.fileSize &&
          other.fileMd5 == this.fileMd5 &&
          other.labelsJson == this.labelsJson &&
          other.isActive == this.isActive &&
          other.downloadedAt == this.downloadedAt);
}

class ModelManifestsCompanion extends UpdateCompanion<ModelManifest> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> version;
  final Value<String> filePath;
  final Value<int> fileSize;
  final Value<String> fileMd5;
  final Value<String> labelsJson;
  final Value<int> isActive;
  final Value<DateTime> downloadedAt;
  const ModelManifestsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.version = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.fileMd5 = const Value.absent(),
    this.labelsJson = const Value.absent(),
    this.isActive = const Value.absent(),
    this.downloadedAt = const Value.absent(),
  });
  ModelManifestsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String version,
    required String filePath,
    required int fileSize,
    required String fileMd5,
    this.labelsJson = const Value.absent(),
    this.isActive = const Value.absent(),
    this.downloadedAt = const Value.absent(),
  }) : name = Value(name),
       version = Value(version),
       filePath = Value(filePath),
       fileSize = Value(fileSize),
       fileMd5 = Value(fileMd5);
  static Insertable<ModelManifest> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? version,
    Expression<String>? filePath,
    Expression<int>? fileSize,
    Expression<String>? fileMd5,
    Expression<String>? labelsJson,
    Expression<int>? isActive,
    Expression<DateTime>? downloadedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (version != null) 'version': version,
      if (filePath != null) 'file_path': filePath,
      if (fileSize != null) 'file_size': fileSize,
      if (fileMd5 != null) 'file_md5': fileMd5,
      if (labelsJson != null) 'labels_json': labelsJson,
      if (isActive != null) 'is_active': isActive,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
    });
  }

  ModelManifestsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? version,
    Value<String>? filePath,
    Value<int>? fileSize,
    Value<String>? fileMd5,
    Value<String>? labelsJson,
    Value<int>? isActive,
    Value<DateTime>? downloadedAt,
  }) {
    return ModelManifestsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      version: version ?? this.version,
      filePath: filePath ?? this.filePath,
      fileSize: fileSize ?? this.fileSize,
      fileMd5: fileMd5 ?? this.fileMd5,
      labelsJson: labelsJson ?? this.labelsJson,
      isActive: isActive ?? this.isActive,
      downloadedAt: downloadedAt ?? this.downloadedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (fileMd5.present) {
      map['file_md5'] = Variable<String>(fileMd5.value);
    }
    if (labelsJson.present) {
      map['labels_json'] = Variable<String>(labelsJson.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<int>(isActive.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModelManifestsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('version: $version, ')
          ..write('filePath: $filePath, ')
          ..write('fileSize: $fileSize, ')
          ..write('fileMd5: $fileMd5, ')
          ..write('labelsJson: $labelsJson, ')
          ..write('isActive: $isActive, ')
          ..write('downloadedAt: $downloadedAt')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueTable extends SyncQueue
    with TableInfo<$SyncQueueTable, SyncQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 50),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextRetryAtMeta = const VerificationMeta(
    'nextRetryAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextRetryAt = GeneratedColumn<DateTime>(
    'next_retry_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    action,
    payloadJson,
    priority,
    retryCount,
    nextRetryAt,
    status,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncQueueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('next_retry_at')) {
      context.handle(
        _nextRetryAtMeta,
        nextRetryAt.isAcceptableOrUnknown(
          data['next_retry_at']!,
          _nextRetryAtMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      nextRetryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_retry_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SyncQueueTable createAlias(String alias) {
    return $SyncQueueTable(attachedDatabase, alias);
  }
}

class SyncQueueData extends DataClass implements Insertable<SyncQueueData> {
  final int id;
  final String action;
  final String payloadJson;
  final int priority;
  final int retryCount;
  final DateTime? nextRetryAt;
  final String status;
  final DateTime createdAt;
  const SyncQueueData({
    required this.id,
    required this.action,
    required this.payloadJson,
    required this.priority,
    required this.retryCount,
    this.nextRetryAt,
    required this.status,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['action'] = Variable<String>(action);
    map['payload_json'] = Variable<String>(payloadJson);
    map['priority'] = Variable<int>(priority);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || nextRetryAt != null) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt);
    }
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncQueueCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueCompanion(
      id: Value(id),
      action: Value(action),
      payloadJson: Value(payloadJson),
      priority: Value(priority),
      retryCount: Value(retryCount),
      nextRetryAt: nextRetryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextRetryAt),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory SyncQueueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueData(
      id: serializer.fromJson<int>(json['id']),
      action: serializer.fromJson<String>(json['action']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      priority: serializer.fromJson<int>(json['priority']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      nextRetryAt: serializer.fromJson<DateTime?>(json['nextRetryAt']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'action': serializer.toJson<String>(action),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'priority': serializer.toJson<int>(priority),
      'retryCount': serializer.toJson<int>(retryCount),
      'nextRetryAt': serializer.toJson<DateTime?>(nextRetryAt),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncQueueData copyWith({
    int? id,
    String? action,
    String? payloadJson,
    int? priority,
    int? retryCount,
    Value<DateTime?> nextRetryAt = const Value.absent(),
    String? status,
    DateTime? createdAt,
  }) => SyncQueueData(
    id: id ?? this.id,
    action: action ?? this.action,
    payloadJson: payloadJson ?? this.payloadJson,
    priority: priority ?? this.priority,
    retryCount: retryCount ?? this.retryCount,
    nextRetryAt: nextRetryAt.present ? nextRetryAt.value : this.nextRetryAt,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncQueueData copyWithCompanion(SyncQueueCompanion data) {
    return SyncQueueData(
      id: data.id.present ? data.id.value : this.id,
      action: data.action.present ? data.action.value : this.action,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      priority: data.priority.present ? data.priority.value : this.priority,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      nextRetryAt: data.nextRetryAt.present
          ? data.nextRetryAt.value
          : this.nextRetryAt,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueData(')
          ..write('id: $id, ')
          ..write('action: $action, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('priority: $priority, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    action,
    payloadJson,
    priority,
    retryCount,
    nextRetryAt,
    status,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueData &&
          other.id == this.id &&
          other.action == this.action &&
          other.payloadJson == this.payloadJson &&
          other.priority == this.priority &&
          other.retryCount == this.retryCount &&
          other.nextRetryAt == this.nextRetryAt &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class SyncQueueCompanion extends UpdateCompanion<SyncQueueData> {
  final Value<int> id;
  final Value<String> action;
  final Value<String> payloadJson;
  final Value<int> priority;
  final Value<int> retryCount;
  final Value<DateTime?> nextRetryAt;
  final Value<String> status;
  final Value<DateTime> createdAt;
  const SyncQueueCompanion({
    this.id = const Value.absent(),
    this.action = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.priority = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SyncQueueCompanion.insert({
    this.id = const Value.absent(),
    required String action,
    required String payloadJson,
    this.priority = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : action = Value(action),
       payloadJson = Value(payloadJson);
  static Insertable<SyncQueueData> custom({
    Expression<int>? id,
    Expression<String>? action,
    Expression<String>? payloadJson,
    Expression<int>? priority,
    Expression<int>? retryCount,
    Expression<DateTime>? nextRetryAt,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (action != null) 'action': action,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (priority != null) 'priority': priority,
      if (retryCount != null) 'retry_count': retryCount,
      if (nextRetryAt != null) 'next_retry_at': nextRetryAt,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SyncQueueCompanion copyWith({
    Value<int>? id,
    Value<String>? action,
    Value<String>? payloadJson,
    Value<int>? priority,
    Value<int>? retryCount,
    Value<DateTime?>? nextRetryAt,
    Value<String>? status,
    Value<DateTime>? createdAt,
  }) {
    return SyncQueueCompanion(
      id: id ?? this.id,
      action: action ?? this.action,
      payloadJson: payloadJson ?? this.payloadJson,
      priority: priority ?? this.priority,
      retryCount: retryCount ?? this.retryCount,
      nextRetryAt: nextRetryAt ?? this.nextRetryAt,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (nextRetryAt.present) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueCompanion(')
          ..write('id: $id, ')
          ..write('action: $action, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('priority: $priority, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AlertRecordsTable alertRecords = $AlertRecordsTable(this);
  late final $DetectionTemplatesTable detectionTemplates =
      $DetectionTemplatesTable(this);
  late final $DevicesTable devices = $DevicesTable(this);
  late final $ModelManifestsTable modelManifests = $ModelManifestsTable(this);
  late final $SyncQueueTable syncQueue = $SyncQueueTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    alertRecords,
    detectionTemplates,
    devices,
    modelManifests,
    syncQueue,
  ];
}

typedef $$AlertRecordsTableCreateCompanionBuilder =
    AlertRecordsCompanion Function({
      Value<int> id,
      Value<int?> missionId,
      required int deviceId,
      required String alertType,
      Value<int> alertLevel,
      required double confidence,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> altitude,
      Value<String?> snapshotPath,
      Value<String?> videoClipPath,
      Value<int> isFalseAlarm,
      Value<int> syncStatus,
      Value<String?> syncDetail,
      Value<int?> serverId,
      required DateTime alertTime,
      Value<DateTime> createdAt,
    });
typedef $$AlertRecordsTableUpdateCompanionBuilder =
    AlertRecordsCompanion Function({
      Value<int> id,
      Value<int?> missionId,
      Value<int> deviceId,
      Value<String> alertType,
      Value<int> alertLevel,
      Value<double> confidence,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> altitude,
      Value<String?> snapshotPath,
      Value<String?> videoClipPath,
      Value<int> isFalseAlarm,
      Value<int> syncStatus,
      Value<String?> syncDetail,
      Value<int?> serverId,
      Value<DateTime> alertTime,
      Value<DateTime> createdAt,
    });

class $$AlertRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $AlertRecordsTable> {
  $$AlertRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get missionId => $composableBuilder(
    column: $table.missionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alertType => $composableBuilder(
    column: $table.alertType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get alertLevel => $composableBuilder(
    column: $table.alertLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get altitude => $composableBuilder(
    column: $table.altitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshotPath => $composableBuilder(
    column: $table.snapshotPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoClipPath => $composableBuilder(
    column: $table.videoClipPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isFalseAlarm => $composableBuilder(
    column: $table.isFalseAlarm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncDetail => $composableBuilder(
    column: $table.syncDetail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get alertTime => $composableBuilder(
    column: $table.alertTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlertRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlertRecordsTable> {
  $$AlertRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get missionId => $composableBuilder(
    column: $table.missionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alertType => $composableBuilder(
    column: $table.alertType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get alertLevel => $composableBuilder(
    column: $table.alertLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get altitude => $composableBuilder(
    column: $table.altitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshotPath => $composableBuilder(
    column: $table.snapshotPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoClipPath => $composableBuilder(
    column: $table.videoClipPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isFalseAlarm => $composableBuilder(
    column: $table.isFalseAlarm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncDetail => $composableBuilder(
    column: $table.syncDetail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get alertTime => $composableBuilder(
    column: $table.alertTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlertRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlertRecordsTable> {
  $$AlertRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => column);

  GeneratedColumn<int> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get alertType =>
      $composableBuilder(column: $table.alertType, builder: (column) => column);

  GeneratedColumn<int> get alertLevel => $composableBuilder(
    column: $table.alertLevel,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get altitude =>
      $composableBuilder(column: $table.altitude, builder: (column) => column);

  GeneratedColumn<String> get snapshotPath => $composableBuilder(
    column: $table.snapshotPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get videoClipPath => $composableBuilder(
    column: $table.videoClipPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isFalseAlarm => $composableBuilder(
    column: $table.isFalseAlarm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncDetail => $composableBuilder(
    column: $table.syncDetail,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<DateTime> get alertTime =>
      $composableBuilder(column: $table.alertTime, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AlertRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlertRecordsTable,
          AlertRecord,
          $$AlertRecordsTableFilterComposer,
          $$AlertRecordsTableOrderingComposer,
          $$AlertRecordsTableAnnotationComposer,
          $$AlertRecordsTableCreateCompanionBuilder,
          $$AlertRecordsTableUpdateCompanionBuilder,
          (
            AlertRecord,
            BaseReferences<_$AppDatabase, $AlertRecordsTable, AlertRecord>,
          ),
          AlertRecord,
          PrefetchHooks Function()
        > {
  $$AlertRecordsTableTableManager(_$AppDatabase db, $AlertRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlertRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlertRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlertRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> missionId = const Value.absent(),
                Value<int> deviceId = const Value.absent(),
                Value<String> alertType = const Value.absent(),
                Value<int> alertLevel = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> altitude = const Value.absent(),
                Value<String?> snapshotPath = const Value.absent(),
                Value<String?> videoClipPath = const Value.absent(),
                Value<int> isFalseAlarm = const Value.absent(),
                Value<int> syncStatus = const Value.absent(),
                Value<String?> syncDetail = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<DateTime> alertTime = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AlertRecordsCompanion(
                id: id,
                missionId: missionId,
                deviceId: deviceId,
                alertType: alertType,
                alertLevel: alertLevel,
                confidence: confidence,
                latitude: latitude,
                longitude: longitude,
                altitude: altitude,
                snapshotPath: snapshotPath,
                videoClipPath: videoClipPath,
                isFalseAlarm: isFalseAlarm,
                syncStatus: syncStatus,
                syncDetail: syncDetail,
                serverId: serverId,
                alertTime: alertTime,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> missionId = const Value.absent(),
                required int deviceId,
                required String alertType,
                Value<int> alertLevel = const Value.absent(),
                required double confidence,
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> altitude = const Value.absent(),
                Value<String?> snapshotPath = const Value.absent(),
                Value<String?> videoClipPath = const Value.absent(),
                Value<int> isFalseAlarm = const Value.absent(),
                Value<int> syncStatus = const Value.absent(),
                Value<String?> syncDetail = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                required DateTime alertTime,
                Value<DateTime> createdAt = const Value.absent(),
              }) => AlertRecordsCompanion.insert(
                id: id,
                missionId: missionId,
                deviceId: deviceId,
                alertType: alertType,
                alertLevel: alertLevel,
                confidence: confidence,
                latitude: latitude,
                longitude: longitude,
                altitude: altitude,
                snapshotPath: snapshotPath,
                videoClipPath: videoClipPath,
                isFalseAlarm: isFalseAlarm,
                syncStatus: syncStatus,
                syncDetail: syncDetail,
                serverId: serverId,
                alertTime: alertTime,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlertRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlertRecordsTable,
      AlertRecord,
      $$AlertRecordsTableFilterComposer,
      $$AlertRecordsTableOrderingComposer,
      $$AlertRecordsTableAnnotationComposer,
      $$AlertRecordsTableCreateCompanionBuilder,
      $$AlertRecordsTableUpdateCompanionBuilder,
      (
        AlertRecord,
        BaseReferences<_$AppDatabase, $AlertRecordsTable, AlertRecord>,
      ),
      AlertRecord,
      PrefetchHooks Function()
    >;
typedef $$DetectionTemplatesTableCreateCompanionBuilder =
    DetectionTemplatesCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> description,
      Value<int?> modelId,
      Value<int> status,
      Value<String> targetsJson,
      Value<String> rulesJson,
      Value<DateTime> updatedAt,
    });
typedef $$DetectionTemplatesTableUpdateCompanionBuilder =
    DetectionTemplatesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> description,
      Value<int?> modelId,
      Value<int> status,
      Value<String> targetsJson,
      Value<String> rulesJson,
      Value<DateTime> updatedAt,
    });

class $$DetectionTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $DetectionTemplatesTable> {
  $$DetectionTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetsJson => $composableBuilder(
    column: $table.targetsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rulesJson => $composableBuilder(
    column: $table.rulesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DetectionTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $DetectionTemplatesTable> {
  $$DetectionTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetsJson => $composableBuilder(
    column: $table.targetsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rulesJson => $composableBuilder(
    column: $table.rulesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DetectionTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DetectionTemplatesTable> {
  $$DetectionTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get targetsJson => $composableBuilder(
    column: $table.targetsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rulesJson =>
      $composableBuilder(column: $table.rulesJson, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DetectionTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DetectionTemplatesTable,
          DetectionTemplate,
          $$DetectionTemplatesTableFilterComposer,
          $$DetectionTemplatesTableOrderingComposer,
          $$DetectionTemplatesTableAnnotationComposer,
          $$DetectionTemplatesTableCreateCompanionBuilder,
          $$DetectionTemplatesTableUpdateCompanionBuilder,
          (
            DetectionTemplate,
            BaseReferences<
              _$AppDatabase,
              $DetectionTemplatesTable,
              DetectionTemplate
            >,
          ),
          DetectionTemplate,
          PrefetchHooks Function()
        > {
  $$DetectionTemplatesTableTableManager(
    _$AppDatabase db,
    $DetectionTemplatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DetectionTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DetectionTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DetectionTemplatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int?> modelId = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<String> targetsJson = const Value.absent(),
                Value<String> rulesJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DetectionTemplatesCompanion(
                id: id,
                name: name,
                description: description,
                modelId: modelId,
                status: status,
                targetsJson: targetsJson,
                rulesJson: rulesJson,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> description = const Value.absent(),
                Value<int?> modelId = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<String> targetsJson = const Value.absent(),
                Value<String> rulesJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DetectionTemplatesCompanion.insert(
                id: id,
                name: name,
                description: description,
                modelId: modelId,
                status: status,
                targetsJson: targetsJson,
                rulesJson: rulesJson,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DetectionTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DetectionTemplatesTable,
      DetectionTemplate,
      $$DetectionTemplatesTableFilterComposer,
      $$DetectionTemplatesTableOrderingComposer,
      $$DetectionTemplatesTableAnnotationComposer,
      $$DetectionTemplatesTableCreateCompanionBuilder,
      $$DetectionTemplatesTableUpdateCompanionBuilder,
      (
        DetectionTemplate,
        BaseReferences<
          _$AppDatabase,
          $DetectionTemplatesTable,
          DetectionTemplate
        >,
      ),
      DetectionTemplate,
      PrefetchHooks Function()
    >;
typedef $$DevicesTableCreateCompanionBuilder =
    DevicesCompanion Function({
      Value<int> id,
      required String name,
      required String deviceType,
      Value<String> source,
      Value<int> status,
      Value<DateTime> updatedAt,
    });
typedef $$DevicesTableUpdateCompanionBuilder =
    DevicesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> deviceType,
      Value<String> source,
      Value<int> status,
      Value<DateTime> updatedAt,
    });

class $$DevicesTableFilterComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceType => $composableBuilder(
    column: $table.deviceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DevicesTableOrderingComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceType => $composableBuilder(
    column: $table.deviceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DevicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get deviceType => $composableBuilder(
    column: $table.deviceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DevicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DevicesTable,
          Device,
          $$DevicesTableFilterComposer,
          $$DevicesTableOrderingComposer,
          $$DevicesTableAnnotationComposer,
          $$DevicesTableCreateCompanionBuilder,
          $$DevicesTableUpdateCompanionBuilder,
          (Device, BaseReferences<_$AppDatabase, $DevicesTable, Device>),
          Device,
          PrefetchHooks Function()
        > {
  $$DevicesTableTableManager(_$AppDatabase db, $DevicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> deviceType = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DevicesCompanion(
                id: id,
                name: name,
                deviceType: deviceType,
                source: source,
                status: status,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String deviceType,
                Value<String> source = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DevicesCompanion.insert(
                id: id,
                name: name,
                deviceType: deviceType,
                source: source,
                status: status,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DevicesTable,
      Device,
      $$DevicesTableFilterComposer,
      $$DevicesTableOrderingComposer,
      $$DevicesTableAnnotationComposer,
      $$DevicesTableCreateCompanionBuilder,
      $$DevicesTableUpdateCompanionBuilder,
      (Device, BaseReferences<_$AppDatabase, $DevicesTable, Device>),
      Device,
      PrefetchHooks Function()
    >;
typedef $$ModelManifestsTableCreateCompanionBuilder =
    ModelManifestsCompanion Function({
      Value<int> id,
      required String name,
      required String version,
      required String filePath,
      required int fileSize,
      required String fileMd5,
      Value<String> labelsJson,
      Value<int> isActive,
      Value<DateTime> downloadedAt,
    });
typedef $$ModelManifestsTableUpdateCompanionBuilder =
    ModelManifestsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> version,
      Value<String> filePath,
      Value<int> fileSize,
      Value<String> fileMd5,
      Value<String> labelsJson,
      Value<int> isActive,
      Value<DateTime> downloadedAt,
    });

class $$ModelManifestsTableFilterComposer
    extends Composer<_$AppDatabase, $ModelManifestsTable> {
  $$ModelManifestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileMd5 => $composableBuilder(
    column: $table.fileMd5,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ModelManifestsTableOrderingComposer
    extends Composer<_$AppDatabase, $ModelManifestsTable> {
  $$ModelManifestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileMd5 => $composableBuilder(
    column: $table.fileMd5,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ModelManifestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModelManifestsTable> {
  $$ModelManifestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<String> get fileMd5 =>
      $composableBuilder(column: $table.fileMd5, builder: (column) => column);

  GeneratedColumn<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => column,
  );
}

class $$ModelManifestsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ModelManifestsTable,
          ModelManifest,
          $$ModelManifestsTableFilterComposer,
          $$ModelManifestsTableOrderingComposer,
          $$ModelManifestsTableAnnotationComposer,
          $$ModelManifestsTableCreateCompanionBuilder,
          $$ModelManifestsTableUpdateCompanionBuilder,
          (
            ModelManifest,
            BaseReferences<_$AppDatabase, $ModelManifestsTable, ModelManifest>,
          ),
          ModelManifest,
          PrefetchHooks Function()
        > {
  $$ModelManifestsTableTableManager(
    _$AppDatabase db,
    $ModelManifestsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModelManifestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModelManifestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModelManifestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<String> fileMd5 = const Value.absent(),
                Value<String> labelsJson = const Value.absent(),
                Value<int> isActive = const Value.absent(),
                Value<DateTime> downloadedAt = const Value.absent(),
              }) => ModelManifestsCompanion(
                id: id,
                name: name,
                version: version,
                filePath: filePath,
                fileSize: fileSize,
                fileMd5: fileMd5,
                labelsJson: labelsJson,
                isActive: isActive,
                downloadedAt: downloadedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String version,
                required String filePath,
                required int fileSize,
                required String fileMd5,
                Value<String> labelsJson = const Value.absent(),
                Value<int> isActive = const Value.absent(),
                Value<DateTime> downloadedAt = const Value.absent(),
              }) => ModelManifestsCompanion.insert(
                id: id,
                name: name,
                version: version,
                filePath: filePath,
                fileSize: fileSize,
                fileMd5: fileMd5,
                labelsJson: labelsJson,
                isActive: isActive,
                downloadedAt: downloadedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ModelManifestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ModelManifestsTable,
      ModelManifest,
      $$ModelManifestsTableFilterComposer,
      $$ModelManifestsTableOrderingComposer,
      $$ModelManifestsTableAnnotationComposer,
      $$ModelManifestsTableCreateCompanionBuilder,
      $$ModelManifestsTableUpdateCompanionBuilder,
      (
        ModelManifest,
        BaseReferences<_$AppDatabase, $ModelManifestsTable, ModelManifest>,
      ),
      ModelManifest,
      PrefetchHooks Function()
    >;
typedef $$SyncQueueTableCreateCompanionBuilder =
    SyncQueueCompanion Function({
      Value<int> id,
      required String action,
      required String payloadJson,
      Value<int> priority,
      Value<int> retryCount,
      Value<DateTime?> nextRetryAt,
      Value<String> status,
      Value<DateTime> createdAt,
    });
typedef $$SyncQueueTableUpdateCompanionBuilder =
    SyncQueueCompanion Function({
      Value<int> id,
      Value<String> action,
      Value<String> payloadJson,
      Value<int> priority,
      Value<int> retryCount,
      Value<DateTime?> nextRetryAt,
      Value<String> status,
      Value<DateTime> createdAt,
    });

class $$SyncQueueTableFilterComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncQueueTable,
          SyncQueueData,
          $$SyncQueueTableFilterComposer,
          $$SyncQueueTableOrderingComposer,
          $$SyncQueueTableAnnotationComposer,
          $$SyncQueueTableCreateCompanionBuilder,
          $$SyncQueueTableUpdateCompanionBuilder,
          (
            SyncQueueData,
            BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueData>,
          ),
          SyncQueueData,
          PrefetchHooks Function()
        > {
  $$SyncQueueTableTableManager(_$AppDatabase db, $SyncQueueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> nextRetryAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SyncQueueCompanion(
                id: id,
                action: action,
                payloadJson: payloadJson,
                priority: priority,
                retryCount: retryCount,
                nextRetryAt: nextRetryAt,
                status: status,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String action,
                required String payloadJson,
                Value<int> priority = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> nextRetryAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SyncQueueCompanion.insert(
                id: id,
                action: action,
                payloadJson: payloadJson,
                priority: priority,
                retryCount: retryCount,
                nextRetryAt: nextRetryAt,
                status: status,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncQueueTable,
      SyncQueueData,
      $$SyncQueueTableFilterComposer,
      $$SyncQueueTableOrderingComposer,
      $$SyncQueueTableAnnotationComposer,
      $$SyncQueueTableCreateCompanionBuilder,
      $$SyncQueueTableUpdateCompanionBuilder,
      (
        SyncQueueData,
        BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueData>,
      ),
      SyncQueueData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AlertRecordsTableTableManager get alertRecords =>
      $$AlertRecordsTableTableManager(_db, _db.alertRecords);
  $$DetectionTemplatesTableTableManager get detectionTemplates =>
      $$DetectionTemplatesTableTableManager(_db, _db.detectionTemplates);
  $$DevicesTableTableManager get devices =>
      $$DevicesTableTableManager(_db, _db.devices);
  $$ModelManifestsTableTableManager get modelManifests =>
      $$ModelManifestsTableTableManager(_db, _db.modelManifests);
  $$SyncQueueTableTableManager get syncQueue =>
      $$SyncQueueTableTableManager(_db, _db.syncQueue);
}
