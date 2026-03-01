import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/auth_interceptor.dart';
import '../../../core/network/user_storage.dart';

/// 认证仓库。
///
/// 封装登录、登出逻辑，通过 [ApiClient] 与后端交互，
/// 使用 [TokenStorage] 管理本地 Token 状态。
class AuthRepository {
    final ApiClient _apiClient;
    final TokenStorage _tokenStorage;
    final UserStorage _userStorage;

    /// 创建认证仓库。
    ///
    /// [apiClient] API 客户端。
    /// [tokenStorage] Token 存储实例。
    /// [userStorage] 用户信息存储实例。
    AuthRepository({
        required ApiClient apiClient,
        required TokenStorage tokenStorage,
        required UserStorage userStorage,
    })  : _apiClient = apiClient,
          _tokenStorage = tokenStorage,
          _userStorage = userStorage;

    /// 当前是否已登录。
    bool get isLoggedIn => _tokenStorage.hasToken;

    /// 登录。
    ///
    /// [username] 用户名（邮箱）。
    /// [password] 密码。
    /// 成功后 Token 自动保存到 [TokenStorage]，并自动获取用户信息。
    /// 若服务端返回格式异常则抛出 [ApiException]。
    Future<void> login(String username, String password) async {
        final response = await _apiClient.post<Map<String, dynamic>>(
            '/auth/login/email',
            data: {
                'email': username,
                'password': password,
            },
        );
        // 后端返回 Result 格式：{code, message, data}
        final result = response.data;
        if (result == null) {
            throw const ApiException(message: '登录响应格式异常');
        }
        final data = result['data'] as Map<String, dynamic>?;
        if (data == null || data['access_token'] is! String) {
            throw const ApiException(message: '登录响应格式异常');
        }
        await _tokenStorage.setToken(data['access_token'] as String);
        // 登录成功后自动获取用户信息
        await fetchProfile();
    }

    /// 获取当前用户信息。
    ///
    /// 成功后用户信息自动保存到 [UserStorage]。
    /// 若服务端返回格式异常则抛出 [ApiException]。
    Future<UserProfile> fetchProfile() async {
        final response = await _apiClient.get<Map<String, dynamic>>(
            '/auth/profile',
        );
        // 后端返回 Result 格式：{code, message, data}
        final result = response.data;
        if (result == null) {
            throw const ApiException(message: '获取用户信息响应格式异常');
        }
        final data = result['data'] as Map<String, dynamic>?;
        if (data == null) {
            throw const ApiException(message: '获取用户信息响应格式异常');
        }
        final profile = UserProfile.fromJson(data);
        await _userStorage.setUser(profile);
        return profile;
    }

    /// 登出，清除本地 Token 和用户信息。
    Future<void> logout() async {
        await _tokenStorage.clear();
        await _userStorage.clear();
    }
}
