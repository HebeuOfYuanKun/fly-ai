/// 应用全局配置。
class AppConfig {
    /// 应用名称
    static const String appName = 'FlyAI';

    /// API 地址，通过 --dart-define=API_BASE_URL=... 覆盖，默认使用本地开发地址。
    static const String apiBaseUrl = String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://localhost:8000/api/v1',
    );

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
