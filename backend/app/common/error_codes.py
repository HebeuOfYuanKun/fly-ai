from __future__ import annotations

from enum import Enum


class ErrorCode(Enum):
    """业务错误码枚举，按领域划分。

    编码规则：
    - 10xxx: 认证/授权
    - 20xxx: 设备管理
    - 30xxx: 视频流
    - 40xxx: AI 检测
    - 50xxx: 预警/告警
    - 60xxx: 任务模板
    - 70xxx: 报告
    - 80xxx: AI 模型
    - 90xxx: 通知
    """

    def __init__(self, code: int, message: str) -> None:
        self._code = code
        self._message = message

    @property
    def code(self) -> int:
        """获取错误码。"""
        return self._code

    @property
    def message(self) -> str:
        """获取错误描述。"""
        return self._message

    # ── 认证/授权 10xxx ──
    AUTH_INVALID_CREDENTIALS = (10001, "用户名或密码错误")
    AUTH_TOKEN_EXPIRED = (10002, "登录令牌已过期")
    AUTH_TOKEN_INVALID = (10003, "无效的访问令牌")
    AUTH_PERMISSION_DENIED = (10004, "无操作权限")
    AUTH_USER_DISABLED = (10005, "用户账号已被禁用")
    AUTH_USER_NOT_FOUND = (10006, "用户不存在")
    AUTH_USERNAME_EXISTS = (10007, "用户名已存在")
    AUTH_PHONE_EXISTS = (10008, "手机号已注册")
    AUTH_SMS_CODE_INVALID = (10009, "短信验证码无效或已过期")
    AUTH_ACCOUNT_LOCKED = (10010, "账号已锁定，请稍后重试")
    AUTH_EMAIL_EXISTS = (10011, "邮箱已注册")
    AUTH_RATE_LIMITED = (10012, "请求过于频繁，请稍后重试")
    AUTH_WECHAT_FAILED = (10013, "微信授权失败")

    # ── 设备管理 20xxx ──
    DEVICE_NOT_FOUND = (20001, "设备不存在")
    DEVICE_ALREADY_EXISTS = (20002, "设备序列号已存在")
    DEVICE_OFFLINE = (20003, "设备离线")
    DEVICE_BINDNG_FAILED = (20004, "设备绑定失败")
    DEVICE_QUOTA_EXCEEDED = (20005, "设备数量已达上限")
    DEVICE_STATUS_INVALID = (20006, "无效的状态变更")
    DEVICE_CAMERA_STREAM_INVALID = (20007, "摄像头视频流地址无效")

    # ── 视频流 30xxx ──
    STREAM_NOT_FOUND = (30001, "视频流不存在")
    STREAM_START_FAILED = (30002, "视频流启动失败")
    STREAM_STOP_FAILED = (30003, "视频流停止失败")
    STREAM_ALREADY_RUNNING = (30004, "视频流已在运行中")
    STREAM_PROTOCOL_UNSUPPORTED = (30005, "不支持的流协议")
    STREAM_SCREENSHOT_FAILED = (30006, "截图失败")

    # ── AI 检测 40xxx ──
    DETECTION_TASK_NOT_FOUND = (40001, "检测任务不存在")
    DETECTION_MODEL_LOAD_FAILED = (40002, "检测模型加载失败")
    DETECTION_IN_PROGRESS = (40003, "检测任务进行中，请勿重复提交")
    DETECTION_RESULT_EMPTY = (40004, "检测结果为空")
    DETECTION_CONFIG_INVALID = (40005, "检测配置参数无效")

    # ── 预警/告警 50xxx ──
    ALERT_NOT_FOUND = (50001, "预警记录不存在")
    ALERT_ALREADY_HANDLED = (50002, "预警已处理")
    ALERT_RULE_INVALID = (50003, "预警规则配置无效")
    ALERT_LEVEL_UNKNOWN = (50004, "未知预警级别")
    ALERT_SEND_FAILED = (50005, "预警通知发送失败")

    # ── 任务模板 60xxx ──
    TEMPLATE_NOT_FOUND = (60001, "检测模板不存在")
    TEMPLATE_NAME_EXISTS = (60002, "模板名称已存在")
    TEMPLATE_IN_USE = (60003, "模板使用中，无法删除")
    TEMPLATE_PARAM_INVALID = (60004, "模板参数配置无效")
    TEMPLATE_VERSION_CONFLICT = (60005, "模板已被其他用户修改，请刷新后重试")

    # ── 飞行任务 65xxx ──
    MISSION_NOT_FOUND = (65001, "飞行任务不存在")
    MISSION_STATUS_INVALID = (65002, "任务状态不允许此操作")

    # ── 报告 70xxx ──
    REPORT_NOT_FOUND = (70001, "报告不存在")
    REPORT_GENERATE_FAILED = (70002, "报告生成失败")
    REPORT_EXPORT_FAILED = (70003, "报告导出失败")
    REPORT_DATA_EMPTY = (70004, "报告数据为空")
    REPORT_TEMPLATE_MISSING = (70005, "报告模板缺失")

    # ── AI 模型 80xxx ──
    MODEL_NOT_FOUND = (80001, "模型不存在")
    MODEL_VERSION_CONFLICT = (80002, "模型版本冲突")
    MODEL_DEPLOY_FAILED = (80003, "模型部署失败")
    MODEL_FORMAT_UNSUPPORTED = (80004, "不支持的模型格式")
    MODEL_QUOTA_EXCEEDED = (80005, "模型数量已达上限")
    MODEL_REVIEW_STATUS_INVALID = (80006, "模型审核状态不允许此操作")
    MODEL_TFLITE_NOT_AVAILABLE = (80007, "模型 TFLite 文件不可用")

    # ── 通知 90xxx ──
    NOTIFICATION_SEND_FAILED = (90001, "通知发送失败")
    NOTIFICATION_CHANNEL_INVALID = (90002, "无效的通知渠道")
    NOTIFICATION_TEMPLATE_MISSING = (90003, "通知模板不存在")
    NOTIFICATION_RATE_LIMITED = (90004, "通知发送频率超限")
    NOTIFICATION_USER_UNSUBSCRIBED = (90005, "用户已取消订阅")
