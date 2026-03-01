import 'dart:io';

import 'package:flutter/foundation.dart';

/// 应用全局配置。
class AppConfig {
    /// 应用名称
    static const String appName = 'FlyAI';

    /// 生产环境 API 地址
    static const String apiBaseUrl = 'https://api.flyai.com/api/v1';

    /// 开发环境主机地址（可通过环境变量 API_HOST 覆盖，用于真机调试）
    ///
    /// 真机调试时，需要设置开发机器的 IP 地址，例如：
    /// ```bash
    /// flutter run --dart-define=API_HOST=192.168.1.100
    /// ```
    static String get _devHost {
        // 优先使用环境变量（用于真机调试）
        const host = String.fromEnvironment('API_HOST');
        if (host.isNotEmpty) {
            return host;
        }
        // 默认根据平台选择
        if (Platform.isAndroid) {
            // Android 模拟器需要使用 10.0.2.2 来访问主机的 localhost
            return '10.0.2.2';
        } else {
            // iOS 模拟器和其他平台可以直接使用 localhost
            return 'localhost';
        }
    }

    /// 开发环境 API 地址（Android 模拟器使用 10.0.2.2，iOS 模拟器使用 localhost）
    static String get devApiBaseUrl {
        return 'http://${_devHost}:8000/api/v1';
    }

    /// 获取当前使用的 API 基础地址。
    ///
    /// 在 debug 模式下使用开发环境地址，否则使用生产环境地址。
    static String get currentApiBaseUrl {
        if (kDebugMode) {
            return devApiBaseUrl;
        }
        return apiBaseUrl;
    }

    /// 数据同步间隔（秒）
    static const int syncIntervalSeconds = 30;

    /// 最大重试次数
    static const int maxRetryCount = 10;

    /// 本地存储上限（MB）
    static const int maxLocalStorageMB = 1024;

    /// 模型默认输入尺寸
    static const int defaultInputSize = 320;

    /// 默认置信度阈值
    static const double defaultConfidenceThreshold = 0.5;

    /// 默认 IoU 阈值
    static const double defaultIouThreshold = 0.45;

    /// 环形缓冲区时长（秒）
    static const int ringBufferSeconds = 5;

    /// 预警触发后继续录制时长（秒）
    static const int videoRecordAfterAlertSeconds = 10;

    /// 预警去抖时长（秒）
    static const int alertDebounceDurationSeconds = 30;
}
