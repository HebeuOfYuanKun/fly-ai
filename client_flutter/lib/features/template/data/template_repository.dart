import 'package:drift/drift.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/database.dart';

/// 检测模板仓库，从后端同步模板到本地。
///
/// 提供模板列表查询和远端同步功能，离线时降级读取本地缓存。
class TemplateRepository {
    final ApiClient _apiClient;
    final AppDatabase _db;

    /// 创建检测模板仓库。
    ///
    /// [apiClient] 网络请求客户端。
    /// [db] 本地数据库实例。
    TemplateRepository({required ApiClient apiClient, required AppDatabase db})
        : _apiClient = apiClient,
          _db = db;

    /// 获取激活状态的检测模板列表。
    ///
    /// 返回本地缓存的激活模板。
    Future<List<DetectionTemplate>> getTemplates() {
        return _db.getActiveTemplates();
    }

    /// 从后端同步模板数据到本地。
    ///
    /// 拉取远端模板列表后逐条写入本地数据库，冲突时更新。
    Future<void> syncTemplates() async {
        try {
            final response = await _apiClient.get<Map<String, dynamic>>(
                '/detection-templates',
            );
            final data = response.data;
            if (data != null && data['items'] is List) {
                final items = data['items'] as List<dynamic>;
                for (final item in items) {
                    final map = item as Map<String, dynamic>;
                    await _db.into(_db.detectionTemplates)
                        .insertOnConflictUpdate(
                            DetectionTemplatesCompanion(
                                id: Value(map['id'] as int),
                                name: Value(map['name'] as String),
                                description: Value(
                                    map['description'] as String?,
                                ),
                                modelId: Value(map['model_id'] as int?),
                                status: Value(map['status'] as int? ?? 1),
                                targetsJson: Value(
                                    map['targets_json'] as String? ?? '[]',
                                ),
                                rulesJson: Value(
                                    map['rules_json'] as String? ?? '[]',
                                ),
                                updatedAt: Value(DateTime.now()),
                            ),
                        );
                }
            }
        } catch (_) {
            // 网络异常，跳过同步
        }
    }
}
