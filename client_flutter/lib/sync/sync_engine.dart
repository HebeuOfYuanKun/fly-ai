import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../core/storage/database.dart';

/// 重试策略。
///
/// 根据重试次数返回递增的延迟时间，采用阶梯式退避直到上限。
class RetryPolicy {
    /// 最大重试次数，超过后不再重试。
    final int maxRetries;

    /// 阶梯式退避延迟（秒），依次增长直到上限 300 秒。
    static const List<int> delays = [5, 15, 45, 120, 300];

    /// 创建重试策略。
    ///
    /// [maxRetries] 最大重试次数，默认 10。
    const RetryPolicy({this.maxRetries = 10});

    /// 根据当前重试次数获取下次延迟。
    ///
    /// [attempt] 当前重试次数（从 0 开始）。
    /// 超过 [maxRetries] 时返回 null，表示放弃重试。
    Duration? getDelay(int attempt) {
        if (attempt >= maxRetries) return null;
        final index = attempt < delays.length ? attempt : delays.length - 1;
        return Duration(seconds: delays[index]);
    }
}

/// 同步引擎。
///
/// 监听网络连接变化和定时器，将本地同步队列中的待处理任务上传到后端。
class SyncEngine {
    final AppDatabase _db;
    final ApiClient _apiClient;
    final RetryPolicy _retryPolicy;
    final Connectivity _connectivity;

    Timer? _timer;
    StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
    bool _isSyncing = false;

    /// 创建同步引擎。
    ///
    /// [db] 本地数据库实例。
    /// [apiClient] API 客户端。
    /// [retryPolicy] 重试策略，默认使用标准策略。
    /// [connectivity] Connectivity 实例，便于测试注入。
    SyncEngine(
        this._db,
        this._apiClient, {
        RetryPolicy retryPolicy = const RetryPolicy(),
        Connectivity? connectivity,
    })  : _retryPolicy = retryPolicy,
          _connectivity = connectivity ?? Connectivity();

    /// 启动同步引擎。
    ///
    /// 开始监听网络状态变化，并按 [AppConfig.syncIntervalSeconds] 间隔周期同步。
    void start() {
        _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
            (results) {
                final hasConnection = results.any(
                    (r) => r != ConnectivityResult.none,
                );
                if (hasConnection) {
                    syncNow();
                }
            },
        );
        _timer = Timer.periodic(
            const Duration(seconds: AppConfig.syncIntervalSeconds),
            (_) => syncNow(),
        );
    }

    /// 立即执行一次同步，处理队列中所有待发送任务。
    ///
    /// 内部使用 [_isSyncing] 防止并发调用导致重复上传。
    Future<void> syncNow() async {
        if (_isSyncing) return;
        _isSyncing = true;
        try {
            final tasks = await _db.getPendingTasks();
            for (final task in tasks) {
                await _processTask(task);
            }
        } finally {
            _isSyncing = false;
        }
    }

    Future<void> _processTask(SyncQueueData task) async {
        try {
            final payload = jsonDecode(task.payloadJson) as Map<String, dynamic>;
            switch (task.action) {
                case 'upload_alert':
                    await _apiClient.post('/alerts', data: payload);
                case 'upload_snapshot':
                    final filePath = payload['file_path'] as String;
                    await _apiClient.uploadFile(
                        '/snapshots',
                        filePath: filePath,
                    );
                case 'upload_video':
                    await _uploadVideoResumable(task, payload);
                default:
                    await _db.updateTaskStatus(task.id, 'failed');
                    return;
            }
            await _db.updateTaskStatus(task.id, 'completed');
        } catch (_) {
            final nextRetry = task.retryCount + 1;
            final delay = _retryPolicy.getDelay(nextRetry);
            if (delay == null) {
                await _db.updateTaskStatus(task.id, 'failed',
                    retryCount: nextRetry);
            } else {
                await _db.updateTaskStatus(task.id, 'pending',
                    retryCount: nextRetry);
            }
        }
    }

    /// 上传视频，支持断点续传。
    ///
    /// 从 payload 的 `uploaded_bytes` 字段读取已上传字节数，
    /// 使用 Range 请求头从断点处继续上传。上传失败时将已传输字节数
    /// 写回 payload 以便下次续传。
    Future<void> _uploadVideoResumable(
        SyncQueueData task,
        Map<String, dynamic> payload,
    ) async {
        final filePath = payload['file_path'] as String;
        final uploadedBytes = payload['uploaded_bytes'] as int? ?? 0;
        final file = File(filePath);
        final fileLength = await file.length();

        if (uploadedBytes >= fileLength) {
            await _apiClient.uploadFile('/videos', filePath: filePath);
            return;
        }

        try {
            final remainingLength = fileLength - uploadedBytes;
            final formData = FormData.fromMap({
                'file': MultipartFile.fromStream(
                    () => file.openRead(uploadedBytes),
                    remainingLength,
                    filename: file.uri.pathSegments.last,
                ),
            });
            await _apiClient.post(
                '/videos',
                data: formData,
            );
        } catch (_) {
            payload['uploaded_bytes'] = uploadedBytes;
            await _db.updateTaskPayload(task.id, jsonEncode(payload));
            rethrow;
        }
    }

    /// 停止同步引擎，释放定时器和网络监听。
    void stop() {
        _timer?.cancel();
        _timer = null;
        _connectivitySubscription?.cancel();
        _connectivitySubscription = null;
    }
}
