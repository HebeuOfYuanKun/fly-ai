import 'package:drift/drift.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/database.dart';

/// 设备仓库，优先从后端拉取，离线时读本地缓存。
class DeviceRepository {
    final ApiClient _apiClient;
    final AppDatabase _db;

    /// 创建设备仓库。
    ///
    /// [apiClient] 网络请求客户端。
    /// [db] 本地数据库实例。
    DeviceRepository({required ApiClient apiClient, required AppDatabase db})
        : _apiClient = apiClient,
          _db = db;

    /// 获取设备列表，优先从 API 拉取并缓存到本地；网络异常时降级读取本地数据。
    ///
    /// 返回设备列表。
    Future<List<Device>> getDevices() async {
        try {
            final response = await _apiClient.get<Map<String, dynamic>>(
                '/devices',
            );
            final data = response.data;
            if (data != null && data['items'] is List) {
                final items = data['items'] as List<dynamic>;
                for (final item in items) {
                    final map = item as Map<String, dynamic>;
                    await _db.into(_db.devices).insertOnConflictUpdate(
                        DevicesCompanion(
                            id: Value(map['id'] as int),
                            name: Value(map['name'] as String),
                            deviceType: Value(map['device_type'] as String),
                            status: Value(map['status'] as int),
                            updatedAt: Value(DateTime.now()),
                        ),
                    );
                }
            }
        } catch (_) {
            // 网络异常，降级读本地缓存
        }
        return _getLocalDevices();
    }

    Future<List<Device>> _getLocalDevices() {
        return (_db.select(_db.devices)
                ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
            .get();
    }
}
