import '../../../core/network/api_client.dart';

/// 飞行任务仓库，封装任务列表和详情的 API 调用。
class MissionRepository {
    final ApiClient _apiClient;

    /// 创建飞行任务仓库。
    ///
    /// [apiClient] 网络请求客户端。
    MissionRepository({required ApiClient apiClient}) : _apiClient = apiClient;

    /// 获取任务列表，支持分页。
    ///
    /// [page] 页码，默认 1。
    /// 返回任务信息列表。
    Future<List<Map<String, dynamic>>> getMissions({int page = 1}) async {
        try {
            final response = await _apiClient.get<Map<String, dynamic>>(
                '/missions',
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

    /// 获取任务详情。
    ///
    /// [id] 任务 ID。
    /// 返回任务详情 Map，失败时返回 null。
    Future<Map<String, dynamic>?> getMissionDetail(int id) async {
        try {
            final response = await _apiClient.get<Map<String, dynamic>>(
                '/missions/$id',
            );
            return response.data;
        } catch (_) {
            return null;
        }
    }
}
