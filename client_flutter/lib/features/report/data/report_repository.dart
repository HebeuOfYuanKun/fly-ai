import '../../../core/network/api_client.dart';

/// 报告仓库，封装检测报告的 API 调用。
class ReportRepository {
    final ApiClient _apiClient;

    /// 创建报告仓库。
    ///
    /// [apiClient] 网络请求客户端。
    ReportRepository({required ApiClient apiClient}) : _apiClient = apiClient;

    /// 获取报告列表，支持分页。
    ///
    /// [page] 页码，默认 1。
    /// 返回报告信息列表。
    Future<List<Map<String, dynamic>>> getReports({int page = 1}) async {
        try {
            final response = await _apiClient.get<Map<String, dynamic>>(
                '/reports',
                queryParameters: {'page': page},
            );
            final data = response.data;
            if (data != null && data['items'] is List) {
                return (data['items'] as List<dynamic>)
                    .map((e) => e as Map<String, dynamic>)
                    .toList();
            }
        } catch (_) {
            // 网络异常返回空列表
        }
        return [];
    }
}
