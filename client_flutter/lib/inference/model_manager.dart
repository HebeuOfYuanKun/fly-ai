import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// 模型清单条目数据类。
///
/// 描述一个 TFLite 模型的元信息，包括版本、文件哈希、标签列表等。
class ModelManifestEntry {
    final int id;
    final String name;
    final String version;
    final String filePath;
    final int fileSize;
    final String fileMd5;
    final List<String> labels;
    final bool isActive;

    /// 创建模型清单条目。
    ///
    /// [id] 模型唯一标识。
    /// [name] 模型名称。
    /// [version] 模型版本号。
    /// [filePath] 模型文件本地路径。
    /// [fileSize] 模型文件大小（字节）。
    /// [fileMd5] 模型文件 MD5 校验值。
    /// [labels] 检测标签列表。
    /// [isActive] 是否为当前激活模型。
    const ModelManifestEntry({
        required this.id,
        required this.name,
        required this.version,
        required this.filePath,
        required this.fileSize,
        required this.fileMd5,
        required this.labels,
        required this.isActive,
    });

    /// 从 JSON Map 反序列化。
    ///
    /// [json] 包含模型元信息的 JSON 对象。
    factory ModelManifestEntry.fromJson(Map<String, dynamic> json) {
        return ModelManifestEntry(
            id: json['id'] as int,
            name: json['name'] as String,
            version: json['version'] as String,
            filePath: json['file_path'] as String,
            fileSize: json['file_size'] as int,
            fileMd5: json['file_md5'] as String,
            labels: (json['labels'] as List<dynamic>)
                .map((e) => e as String)
                .toList(),
            isActive: json['is_active'] as bool,
        );
    }

    /// 序列化为 JSON Map。
    Map<String, dynamic> toJson() {
        return {
            'id': id,
            'name': name,
            'version': version,
            'file_path': filePath,
            'file_size': fileSize,
            'file_md5': fileMd5,
            'labels': labels,
            'is_active': isActive,
        };
    }
}

/// 模型管理器。
///
/// 负责 TFLite 模型文件的下载、MD5 校验、本地缓存和删除。
class ModelManager {
    final Dio _dio;
    String? _cachedModelsDir;

    /// 创建模型管理器。
    ///
    /// [dio] 用于下载模型文件的 Dio 实例。
    ModelManager(this._dio);

    /// 获取模型存储目录路径，首次调用后缓存结果，目录不存在时自动创建。
    Future<String> get modelsDir async {
        if (_cachedModelsDir != null) return _cachedModelsDir!;
        final appDir = await getApplicationDocumentsDirectory();
        final dir = Directory(p.join(appDir.path, 'models'));
        if (!await dir.exists()) {
            await dir.create(recursive: true);
        }
        _cachedModelsDir = dir.path;
        return _cachedModelsDir!;
    }

    /// 检查指定模型是否已下载到本地。
    ///
    /// [modelId] 模型 ID。
    Future<bool> isModelDownloaded(int modelId) async {
        final path = await _modelFilePath(modelId);
        return File(path).exists();
    }

    /// 下载模型文件到本地，完成 MD5 校验。
    ///
    /// [downloadUrl] 模型文件下载地址。
    /// [modelId] 模型 ID，用于生成本地文件名。
    /// [expectedMd5] 预期的 MD5 校验值，校验失败时抛出异常。
    /// [onProgress] 下载进度回调，参数为已下载字节数和总字节数。
    Future<String> downloadModel({
        required String downloadUrl,
        required int modelId,
        required String expectedMd5,
        void Function(int received, int total)? onProgress,
    }) async {
        final dir = await modelsDir;
        final tempPath = p.join(dir, 'model_$modelId.tmp');
        final finalPath = p.join(dir, 'model_$modelId.tflite');

        await _dio.download(
            downloadUrl,
            tempPath,
            onReceiveProgress: onProgress,
        );

        final tempFile = File(tempPath);
        final bytes = await tempFile.readAsBytes();
        final actualMd5 = md5.convert(bytes).toString();

        if (actualMd5 != expectedMd5) {
            await tempFile.delete();
            throw Exception(
                'MD5 校验失败：期望 $expectedMd5，实际 $actualMd5',
            );
        }

        await tempFile.rename(finalPath);
        return finalPath;
    }

    /// 删除本地缓存的模型文件。
    ///
    /// [modelId] 模型 ID。
    Future<void> deleteModel(int modelId) async {
        final path = await _modelFilePath(modelId);
        final file = File(path);
        if (await file.exists()) {
            await file.delete();
        }
    }

    /// 获取模型文件的本地路径。
    ///
    /// [modelId] 模型 ID。
    /// 返回文件路径，若文件不存在则返回 null。
    Future<String?> getModelPath(int modelId) async {
        final path = await _modelFilePath(modelId);
        if (await File(path).exists()) {
            return path;
        }
        return null;
    }

    Future<String> _modelFilePath(int modelId) async {
        final dir = await modelsDir;
        return p.join(dir, 'model_$modelId.tflite');
    }
}
