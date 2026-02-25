/// API 请求异常。
class ApiException implements Exception {
    final int? statusCode;
    final String message;
    final String? errorCode;

    const ApiException({
        this.statusCode,
        required this.message,
        this.errorCode,
    });

    @override
    String toString() => 'ApiException($statusCode, $message)';
}
