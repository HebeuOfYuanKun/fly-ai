import 'package:dio/dio.dart';

/// JWT Token 内存存储。
class TokenStorage {
    String? _accessToken;

    /// 当前 Access Token，未设置时为 null。
    String? get accessToken => _accessToken;

    /// 是否持有有效 Token。
    bool get hasToken => _accessToken != null && _accessToken!.isNotEmpty;

    /// 保存 Token。
    void setToken(String token) => _accessToken = token;

    /// 清除 Token。
    void clear() => _accessToken = null;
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
