import 'package:flutter_test/flutter_test.dart';

import 'package:client_flutter/inference/model_manager.dart';

void main() {
    group('ModelManifestEntry', () {
        final sampleJson = {
            'id': 1,
            'name': 'pest_detector_v3',
            'version': '3.1.0',
            'file_path': '/models/pest_detector_v3.tflite',
            'file_size': 4096000,
            'file_md5': 'abc123def456',
            'labels': ['fly', 'mosquito', 'ant'],
            'is_active': true,
        };

        test('fromJson 正确解析所有字段', () {
            final entry = ModelManifestEntry.fromJson(sampleJson);

            expect(entry.id, 1);
            expect(entry.name, 'pest_detector_v3');
            expect(entry.version, '3.1.0');
            expect(entry.filePath, '/models/pest_detector_v3.tflite');
            expect(entry.fileSize, 4096000);
            expect(entry.fileMd5, 'abc123def456');
            expect(entry.labels, ['fly', 'mosquito', 'ant']);
            expect(entry.isActive, true);
        });

        test('toJson 与 fromJson 可逆转换', () {
            final entry = ModelManifestEntry.fromJson(sampleJson);
            final json = entry.toJson();
            final restored = ModelManifestEntry.fromJson(json);

            expect(restored.id, entry.id);
            expect(restored.name, entry.name);
            expect(restored.version, entry.version);
            expect(restored.filePath, entry.filePath);
            expect(restored.fileSize, entry.fileSize);
            expect(restored.fileMd5, entry.fileMd5);
            expect(restored.labels, entry.labels);
            expect(restored.isActive, entry.isActive);
        });

        test('fromJson 解析 isActive 为 false 的情况', () {
            final json = Map<String, dynamic>.from(sampleJson);
            json['is_active'] = false;
            final entry = ModelManifestEntry.fromJson(json);

            expect(entry.isActive, false);
        });

        test('fromJson 解析空标签列表', () {
            final json = Map<String, dynamic>.from(sampleJson);
            json['labels'] = <String>[];
            final entry = ModelManifestEntry.fromJson(json);

            expect(entry.labels, isEmpty);
        });
    });
}
