import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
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

    /// 通过邮箱密码登录。
    ///
    /// [email] 邮箱。
    /// [password] 密码。
    /// 成功后 Token 自动保存到 [TokenStorage]。
    /// 若服务端返回格式异常则抛出 [ApiException]。
    Future<void> login(String email, String password) async {
        final response = await _apiClient.post<Map<String, dynamic>>(
            '/auth/login/email',
            data: {
                'email': email,
                'password': password,
            },
        );
        final body = response.data;
        final tokenData = body?['data'] as Map<String, dynamic>?;
        if (tokenData == null || tokenData['access_token'] is! String) {
            final msg = body?['message'] as String? ?? '登录响应格式异常';
            throw ApiException(message: msg);
        }
        await _tokenStorage.setToken(tokenData['access_token'] as String);
    }

    /// 获取当前登录用户的个人资料。
    ///
    /// 返回包含 nickname, avatar_url, email, phone, role 等字段的 Map。
    /// 未登录或请求失败时返回 null。
    Future<Map<String, dynamic>?> getProfile() async {
        try {
            final response = await _apiClient.get<Map<String, dynamic>>(
                '/auth/profile',
            );
            final body = response.data;
            return body?['data'] as Map<String, dynamic>?;
        } catch (_) {
            return null;
        }
    }

    /// 更新当前用户资料。
    ///
    /// [nickname] 新昵称（可选）。
    /// [avatarUrl] 新头像地址（可选）。
    /// 返回更新后的用户资料 Map，失败时抛出 [ApiException]。
    Future<Map<String, dynamic>?> updateProfile({
        String? nickname,
        String? avatarUrl,
    }) async {
        final data = <String, dynamic>{};
        if (nickname != null) data['nickname'] = nickname;
        if (avatarUrl != null) data['avatar_url'] = avatarUrl;
        final response = await _apiClient.put<Map<String, dynamic>>(
            '/auth/profile',
            data: data,
        );
        return response.data?['data'] as Map<String, dynamic>?;
    }

    /// 登出，清除本地 Token。
    Future<void> logout() => _tokenStorage.clear();
}
