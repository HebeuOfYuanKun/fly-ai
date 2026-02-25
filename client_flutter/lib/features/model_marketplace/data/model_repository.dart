import '../../../core/network/api_client.dart';
import '../../../inference/model_manager.dart';

/// 模型仓库，封装模型广场和本地模型管理。
///
/// 提供广场浏览、个人模型查询、模型下载和模型上传功能。
class ModelMarketplaceRepository {
    final ApiClient _apiClient;
    final ModelManager _modelManager;

    /// 创建模型仓库。
    ///
    /// [apiClient] 网络请求客户端。
    /// [modelManager] 本地模型管理器。
    ModelMarketplaceRepository({
        required ApiClient apiClient,
        required ModelManager modelManager,
    })  : _apiClient = apiClient,
          _modelManager = modelManager;

    /// 获取模型广场列表（公开模型），支持分页。
    ///
    /// [page] 页码，默认 1。
    /// 返回模型信息列表。
    Future<List<Map<String, dynamic>>> getMarketplace({int page = 1}) async {
        try {
            final response = await _apiClient.get<Map<String, dynamic>>(
                '/models/marketplace',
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

    /// 获取当前用户上传的模型列表，支持分页。
    ///
    /// [page] 页码，默认 1。
    /// 返回模型信息列表。
    Future<List<Map<String, dynamic>>> getMyModels({int page = 1}) async {
        try {
            final response = await _apiClient.get<Map<String, dynamic>>(
                '/models/mine',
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

    /// 下载指定模型到本地。
    ///
    /// [modelId] 模型 ID。
    /// [downloadUrl] 下载地址。
    /// [md5] 文件 MD5 校验值。
    /// [onProgress] 下载进度回调。
    Future<String> downloadModel(
        int modelId,
        String downloadUrl,
        String md5, {
        void Function(int received, int total)? onProgress,
    }) {
        return _modelManager.downloadModel(
            downloadUrl: downloadUrl,
            modelId: modelId,
            expectedMd5: md5,
            onProgress: onProgress,
        );
    }

    /// 检查模型是否已下载到本地。
    ///
    /// [modelId] 模型 ID。
    Future<bool> isDownloaded(int modelId) {
        return _modelManager.isModelDownloaded(modelId);
    }

    /// 删除本地缓存的模型文件。
    ///
    /// [modelId] 模型 ID。
    Future<void> deleteLocalModel(int modelId) {
        return _modelManager.deleteModel(modelId);
    }

    /// 上传模型文件到服务端。
    ///
    /// [filePath] 模型文件路径。
    /// [name] 模型名称。
    /// [version] 版本号。
    /// [description] 模型描述。
    /// [visibility] 可见性：0=私有, 1=公开。
    Future<void> uploadModel(
        String filePath,
        String name,
        String version,
        String description,
        int visibility,
    ) async {
        await _apiClient.uploadFile<Map<String, dynamic>>(
            '/models/upload',
            filePath: filePath,
        );
    }
}
