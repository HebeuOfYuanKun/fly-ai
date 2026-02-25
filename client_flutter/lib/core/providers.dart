import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'network/api_client.dart';
import 'network/auth_interceptor.dart';
import 'router/app_router.dart';
import 'storage/database.dart';
import '../features/alert/data/alert_repository.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/device/data/device_repository.dart';
import '../features/mission/data/mission_repository.dart';
import '../features/model_marketplace/data/model_repository.dart';
import '../features/report/data/report_repository.dart';
import '../features/template/data/template_repository.dart';
import '../inference/model_manager.dart';
import '../sync/sync_engine.dart';

/// SharedPreferences 实例，必须在 main() 中通过 ProviderScope.overrides 注入。
final sharedPreferencesProvider = Provider<SharedPreferences>(
    (ref) => throw UnimplementedError('必须在 ProviderScope.overrides 中初始化'),
);

/// JWT Token 持久化存储。
final tokenStorageProvider = Provider<TokenStorage>((ref) {
    return TokenStorage(ref.read(sharedPreferencesProvider));
});

/// 本地 SQLite 数据库。
final databaseProvider = Provider<AppDatabase>((ref) {
    return AppDatabase();
});

/// API 客户端，自动附带 JWT 认证。
final apiClientProvider = Provider<ApiClient>((ref) {
    final tokenStorage = ref.read(tokenStorageProvider);
    final router = ref.read(routerProvider);
    return ApiClient(
        tokenStorage: tokenStorage,
        onUnauthorized: () => router.go('/login'),
    );
});

/// 模型文件下载专用 Dio（无认证拦截器，使用绝对 URL）。
final modelDioProvider = Provider<Dio>((ref) {
    return Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(minutes: 5),
    ));
});

/// GoRouter 路由配置（全局单例，避免 build 中重复创建）。
final routerProvider = Provider<GoRouter>((ref) {
    final tokenStorage = ref.read(tokenStorageProvider);
    return createRouter(tokenStorage);
});

/// 认证仓库。
final authRepositoryProvider = Provider<AuthRepository>((ref) {
    return AuthRepository(
        apiClient: ref.read(apiClientProvider),
        tokenStorage: ref.read(tokenStorageProvider),
    );
});

/// 预警记录仓库。
final alertRepositoryProvider = Provider<AlertRepository>((ref) {
    return AlertRepository(ref.read(databaseProvider));
});

/// 设备仓库。
final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
    return DeviceRepository(
        apiClient: ref.read(apiClientProvider),
        db: ref.read(databaseProvider),
    );
});

/// 飞行任务仓库。
final missionRepositoryProvider = Provider<MissionRepository>((ref) {
    return MissionRepository(apiClient: ref.read(apiClientProvider));
});

/// 报告仓库。
final reportRepositoryProvider = Provider<ReportRepository>((ref) {
    return ReportRepository(apiClient: ref.read(apiClientProvider));
});

/// 检测模板仓库。
final templateRepositoryProvider = Provider<TemplateRepository>((ref) {
    return TemplateRepository(
        apiClient: ref.read(apiClientProvider),
        db: ref.read(databaseProvider),
    );
});

/// 本地模型管理器。
final modelManagerProvider = Provider<ModelManager>((ref) {
    return ModelManager(ref.read(modelDioProvider));
});

/// 模型市场仓库。
final modelMarketplaceRepositoryProvider =
    Provider<ModelMarketplaceRepository>((ref) {
    return ModelMarketplaceRepository(
        apiClient: ref.read(apiClientProvider),
        modelManager: ref.read(modelManagerProvider),
    );
});

/// 同步引擎。
final syncEngineProvider = Provider<SyncEngine>((ref) {
    return SyncEngine(
        ref.read(databaseProvider),
        ref.read(apiClientProvider),
    );
});
