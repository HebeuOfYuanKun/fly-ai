import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:client_flutter/core/storage/database.dart';

void main() {
    late AppDatabase db;

    setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
    tearDown(() => db.close());

    group('AlertRecords', () {
        test('插入和查询预警记录', () async {
            await db.insertAlert(AlertRecordsCompanion.insert(
                id: const Value(1001),
                deviceId: 100,
                alertType: 'person',
                confidence: 0.95,
                alertTime: DateTime(2025, 2, 25, 10, 0),
            ));

            final unsynced = await db.getUnsyncedAlerts();
            expect(unsynced.length, 1);
            expect(unsynced.first.alertType, 'person');
            expect(unsynced.first.syncStatus, 0);
            expect(unsynced.first.deviceId, 100);
            expect(unsynced.first.confidence, 0.95);
        });

        test('更新同步状态', () async {
            await db.insertAlert(AlertRecordsCompanion.insert(
                id: const Value(1002),
                deviceId: 100,
                alertType: 'car',
                confidence: 0.8,
                alertTime: DateTime(2025, 2, 25, 11, 0),
            ));

            final updated =
                await db.updateAlertSyncStatus(1002, 1, serverId: 9999);
            expect(updated, isTrue);

            final unsynced = await db.getUnsyncedAlerts();
            expect(unsynced, isEmpty);
        });

        test('更新不存在的记录返回 false', () async {
            final updated = await db.updateAlertSyncStatus(9999, 1);
            expect(updated, isFalse);
        });
    });

    group('SyncQueue', () {
        test('添加和查询同步任务', () async {
            await db.addSyncTask(SyncQueueCompanion.insert(
                action: 'upload_snapshot',
                payloadJson: '{"alert_id": 1001}',
                priority: const Value(1),
            ));

            final tasks = await db.getPendingTasks();
            expect(tasks.length, 1);
            expect(tasks.first.action, 'upload_snapshot');
            expect(tasks.first.status, 'pending');
        });

        test('按优先级排序返回', () async {
            await db.addSyncTask(SyncQueueCompanion.insert(
                action: 'low_priority',
                payloadJson: '{}',
                priority: const Value(0),
            ));
            await db.addSyncTask(SyncQueueCompanion.insert(
                action: 'high_priority',
                payloadJson: '{}',
                priority: const Value(10),
            ));

            final tasks = await db.getPendingTasks();
            expect(tasks.length, 2);
            expect(tasks.first.action, 'high_priority');
        });

        test('更新任务状态', () async {
            final id = await db.addSyncTask(SyncQueueCompanion.insert(
                action: 'sync_alert',
                payloadJson: '{}',
            ));

            final updated =
                await db.updateTaskStatus(id, 'completed');
            expect(updated, isTrue);

            final pending = await db.getPendingTasks();
            expect(pending, isEmpty);
        });

        test('更新任务状态含重试次数', () async {
            final id = await db.addSyncTask(SyncQueueCompanion.insert(
                action: 'retry_task',
                payloadJson: '{}',
            ));

            await db.updateTaskStatus(id, 'failed', retryCount: 3);

            final tasks = await (db.select(db.syncQueue)
                    ..where((t) => t.id.equals(id)))
                .get();
            expect(tasks.first.status, 'failed');
            expect(tasks.first.retryCount, 3);
        });

        test('limit 参数生效', () async {
            for (var i = 0; i < 20; i++) {
                await db.addSyncTask(SyncQueueCompanion.insert(
                    action: 'task_$i',
                    payloadJson: '{}',
                ));
            }

            final tasks = await db.getPendingTasks(limit: 5);
            expect(tasks.length, 5);
        });
    });

    group('ModelManifests', () {
        test('插入和查询激活模型', () async {
            await db.upsertModel(ModelManifestsCompanion.insert(
                id: const Value(1),
                name: 'yolov5s',
                version: '1.0.0',
                filePath: '/models/yolov5s.tflite',
                fileSize: 14000000,
                fileMd5: 'abc123',
                isActive: const Value(1),
            ));

            final active = await db.getActiveModel();
            expect(active, isNotNull);
            expect(active!.name, 'yolov5s');
            expect(active.isActive, 1);
        });

        test('无激活模型返回 null', () async {
            await db.upsertModel(ModelManifestsCompanion.insert(
                id: const Value(2),
                name: 'yolov5m',
                version: '2.0.0',
                filePath: '/models/yolov5m.tflite',
                fileSize: 28000000,
                fileMd5: 'def456',
            ));

            final active = await db.getActiveModel();
            expect(active, isNull);
        });

        test('upsert 更新已有记录', () async {
            await db.upsertModel(ModelManifestsCompanion.insert(
                id: const Value(3),
                name: 'model_v1',
                version: '1.0.0',
                filePath: '/models/v1.tflite',
                fileSize: 10000,
                fileMd5: 'aaa',
            ));

            await db.upsertModel(ModelManifestsCompanion.insert(
                id: const Value(3),
                name: 'model_v1_updated',
                version: '1.1.0',
                filePath: '/models/v1.tflite',
                fileSize: 10000,
                fileMd5: 'aaa',
                isActive: const Value(1),
            ));

            final active = await db.getActiveModel();
            expect(active, isNotNull);
            expect(active!.name, 'model_v1_updated');
            expect(active.version, '1.1.0');
        });
    });

    group('DetectionTemplates', () {
        test('查询激活的检测模板', () async {
            await db.into(db.detectionTemplates).insert(
                DetectionTemplatesCompanion.insert(
                    id: const Value(1),
                    name: '人员入侵检测',
                    status: const Value(1),
                ),
            );
            await db.into(db.detectionTemplates).insert(
                DetectionTemplatesCompanion.insert(
                    id: const Value(2),
                    name: '已禁用模板',
                    status: const Value(0),
                ),
            );

            final templates = await db.getActiveTemplates();
            expect(templates.length, 1);
            expect(templates.first.name, '人员入侵检测');
        });
    });
}
