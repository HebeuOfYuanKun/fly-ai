import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import 'api_exception.dart';
import 'auth_interceptor.dart';

/// 封装 Dio 的 API 客户端。
///
/// 集成 JWT 认证拦截器，提供统一的错误处理。
class ApiClient {
    late final Dio _dio;
    final TokenStorage tokenStorage;

    /// 创建 API 客户端。
    ///
    /// [tokenStorage] Token 存储实例。
    /// [baseUrl] API 基础地址，默认使用 [AppConfig.currentApiBaseUrl]。
    /// [onUnauthorized] 收到 401 时的回调。
    ApiClient({
        required this.tokenStorage,
        String? baseUrl,
        void Function()? onUnauthorized,
    }) {
        final finalBaseUrl = baseUrl ?? AppConfig.currentApiBaseUrl;
        if (kDebugMode) {
            debugPrint('🔗 API Client 初始化，BaseURL: $finalBaseUrl');
        }
        _dio = Dio(BaseOptions(
            baseUrl: finalBaseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 30),
            contentType: Headers.jsonContentType,
        ));
        _dio.interceptors.add(AuthInterceptor(
            tokenStorage: tokenStorage,
            onUnauthorized: onUnauthorized,
        ));
        // 添加日志拦截器（仅在 debug 模式下）
        if (kDebugMode) {
            _dio.interceptors.add(LogInterceptor(
                requestBody: true,
                responseBody: true,
                error: true,
                requestHeader: true,
                responseHeader: false,
            ));
        }
    }

    /// 发送 GET 请求。
    ///
    /// [path] 请求路径。
    /// [queryParameters] 查询参数。
    Future<Response<T>> get<T>(
        String path, {
        Map<String, dynamic>? queryParameters,
    }) async {
        try {
            return await _dio.get<T>(
                path,
                queryParameters: queryParameters,
            );
        } on DioException catch (e) {
            throw _handleError(e);
        }
    }

    /// 发送 POST 请求。
    ///
    /// [path] 请求路径。
    /// [data] 请求体数据。
    Future<Response<T>> post<T>(
        String path, {
        Object? data,
    }) async {
        try {
            return await _dio.post<T>(path, data: data);
        } on DioException catch (e) {
            throw _handleError(e);
        }
    }

    /// 上传文件。
    ///
    /// [path] 上传路径。
    /// [filePath] 本地文件路径。
    /// [fieldName] 表单字段名，默认为 'file'。
    Future<Response<T>> uploadFile<T>(
        String path, {
        required String filePath,
        String fieldName = 'file',
    }) async {
        try {
            final formData = FormData.fromMap({
                fieldName: await MultipartFile.fromFile(filePath),
            });
            return await _dio.post<T>(path, data: formData);
        } on DioException catch (e) {
            throw _handleError(e);
        }
    }

    ApiException _handleError(DioException e) {
        if (kDebugMode) {
            debugPrint('❌ API 请求失败: ${e.type}');
            debugPrint('   请求 URL: ${e.requestOptions.uri}');
            debugPrint('   错误信息: ${e.message}');
            if (e.response != null) {
                debugPrint('   响应状态码: ${e.response?.statusCode}');
            }
        }
        switch (e.type) {
            case DioExceptionType.connectionTimeout:
            case DioExceptionType.sendTimeout:
            case DioExceptionType.receiveTimeout:
                return const ApiException(
                    message: '请求超时，请检查网络连接',
                );
            case DioExceptionType.connectionError:
                return ApiException(
                    message: '网络连接失败，请检查网络设置\n'
                        '调试信息: ${e.message ?? "未知错误"}\n'
                        '请求地址: ${e.requestOptions.uri}',
                );
            case DioExceptionType.badResponse:
                final statusCode = e.response?.statusCode;
                final data = e.response?.data;
                String message = '服务器错误';
                String? errorCode;
                if (data is Map<String, dynamic>) {
                    message = data['detail'] as String? ?? message;
                    errorCode = data['error_code'] as String?;
                }
                return ApiException(
                    statusCode: statusCode,
                    message: message,
                    errorCode: errorCode,
                );
            default:
                return ApiException(message: e.message ?? '未知网络错误');
        }
    }
}
