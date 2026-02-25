import '../../../core/network/api_client.dart';
import '../../../core/network/auth_interceptor.dart';

/// 认证仓库。
///
/// 封装登录、登出逻辑，通过 [ApiClient] 与后端交互，
/// 使用 [TokenStorage] 管理本地 Token 状态。
class AuthRepository {
    final ApiClient _apiClient;
    final TokenStorage _tokenStorage;

    /// 创建认证仓库。
    ///
    /// [apiClient] API 客户端。
    /// [tokenStorage] Token 存储实例。
    AuthRepository({
        required ApiClient apiClient,
        required TokenStorage tokenStorage,
    })  : _apiClient = apiClient,
          _tokenStorage = tokenStorage;

    /// 当前是否已登录。
    bool get isLoggedIn => _tokenStorage.hasToken;

    /// 登录。
    ///
    /// [username] 用户名。
    /// [password] 密码。
    /// 成功后 Token 自动保存到 [TokenStorage]。
    Future<void> login(String username, String password) async {
        final response = await _apiClient.post<Map<String, dynamic>>(
            '/auth/login',
            data: {
                'username': username,
                'password': password,
            },
        );
        final accessToken = response.data!['access_token'] as String;
        _tokenStorage.setToken(accessToken);
    }

    /// 登出，清除本地 Token。
    void logout() {
        _tokenStorage.clear();
    }
}
