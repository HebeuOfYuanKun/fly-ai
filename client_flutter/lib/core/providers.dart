import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'network/api_client.dart';
import 'network/auth_interceptor.dart';
import 'network/user_storage.dart';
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

/// 用户信息持久化存储。
final userStorageProvider = Provider<UserStorage>((ref) {
    return UserStorage(ref.read(sharedPreferencesProvider));
});

/// 本地 SQLite 数据库。
final databaseProvider = Provider<AppDatabase>((ref) {
    return AppDatabase();
});

/// API 客户端，自动附带 JWT 认证。
/// 注意：onUnauthorized 回调中不直接访问 userProfileProvider，避免循环依赖。
/// userProfileProvider 会在下次读取时自动从存储中获取最新状态。
final apiClientProvider = Provider<ApiClient>((ref) {
    final tokenStorage = ref.read(tokenStorageProvider);
    final userStorage = ref.read(userStorageProvider);
    final router = ref.read(routerProvider);
    return ApiClient(
        tokenStorage: tokenStorage,
        onUnauthorized: () async {
            // 清除存储，userProfileProvider 会在下次读取时自动更新状态
            await tokenStorage.clear();
            await userStorage.clear();
            // 跳转到登录页
            router.go('/login');
        },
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

/// 用户信息状态。
/// 注意：必须在 apiClientProvider 之前定义，以避免循环依赖。
final userProfileProvider = StateNotifierProvider<UserProfileNotifier, UserProfile?>((ref) {
    return UserProfileNotifier(
        ref.read(userStorageProvider),
        ref.read(authRepositoryProvider),
        ref.read(tokenStorageProvider),
    );
});

/// 认证仓库。
final authRepositoryProvider = Provider<AuthRepository>((ref) {
    return AuthRepository(
        apiClient: ref.read(apiClientProvider),
        tokenStorage: ref.read(tokenStorageProvider),
        userStorage: ref.read(userStorageProvider),
    );
});

/// 用户信息状态管理器。
class UserProfileNotifier extends StateNotifier<UserProfile?> {
    final UserStorage _userStorage;
    final AuthRepository _authRepository;
    final TokenStorage _tokenStorage;

    UserProfileNotifier(
        this._userStorage,
        this._authRepository,
        this._tokenStorage,
    ) : super(_userStorage.user) {
        // 初始化时从本地存储加载用户信息
        _loadFromStorage();
        // 如果有 Token，尝试从服务器获取最新的用户信息
        if (_tokenStorage.hasToken) {
            _fetchProfileSilently();
        }
    }

    /// 从本地存储加载用户信息。
    void _loadFromStorage() {
        state = _userStorage.user;
    }

    /// 静默从服务器获取用户信息（不抛出异常）。
    Future<void> _fetchProfileSilently() async {
        try {
            final profile = await _authRepository.fetchProfile();
            state = profile;
        } catch (e) {
            // 静默失败，保留本地存储的用户信息
            // 如果本地也没有，则保持 null
        }
    }

    /// 从服务器获取用户信息。
    Future<void> fetchProfile() async {
        try {
            final profile = await _authRepository.fetchProfile();
            state = profile;
        } catch (e) {
            // 如果获取失败，清除状态
            state = null;
            rethrow;
        }
    }

    /// 清除用户信息。
    Future<void> clear() async {
        await _userStorage.clear();
        state = null;
    }

    /// 从存储重新加载用户信息。
    /// 当存储被外部清除时，调用此方法更新状态。
    void reloadFromStorage() {
        state = _userStorage.user;
    }
}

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
