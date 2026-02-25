import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// JWT Token 持久化存储。
///
/// 使用 [SharedPreferences] 将 Token 持久化到本地，App 重启后无需重新登录。
class TokenStorage {
    static const _tokenKey = 'access_token';
    final SharedPreferences _prefs;

    /// 创建 Token 存储。
    ///
    /// [prefs] SharedPreferences 实例。
    TokenStorage(this._prefs);

    /// 当前 Access Token，未设置时为 null。
    String? get accessToken => _prefs.getString(_tokenKey);

    /// 是否持有有效 Token。
    bool get hasToken {
        final token = accessToken;
        return token != null && token.isNotEmpty;
    }

    /// 保存 Token。
    Future<void> setToken(String token) => _prefs.setString(_tokenKey, token);

    /// 清除 Token。
    Future<void> clear() => _prefs.remove(_tokenKey);
}

/// Dio JWT 认证拦截器。
///
/// 自动在请求头添加 Bearer Token，收到 401 响应时清除 Token。
class AuthInterceptor extends Interceptor {
    final TokenStorage tokenStorage;
    final void Function()? onUnauthorized;

    /// 创建认证拦截器。
    ///
    /// [tokenStorage] Token 存储实例。
    /// [onUnauthorized] 收到 401 时的回调，可用于跳转登录页。
    AuthInterceptor({required this.tokenStorage, this.onUnauthorized});

    @override
    void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
        if (tokenStorage.hasToken) {
            options.headers['Authorization'] =
                'Bearer ${tokenStorage.accessToken}';
        }
        handler.next(options);
    }

    @override
    void onError(DioException err, ErrorInterceptorHandler handler) {
        if (err.response?.statusCode == 401) {
            tokenStorage.clear();
            onUnauthorized?.call();
        }
        handler.next(err);
    }
}
