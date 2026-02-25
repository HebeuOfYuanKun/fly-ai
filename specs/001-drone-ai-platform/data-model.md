# Data Model: 无人机 AI 智能管控平台

**Date**: 2026-02-24
**Branch**: `001-drone-ai-platform`

## ER 关系概览

```
User ─┬─< UserAuth (1:N, 多种登录方式)
      ├─< NotificationConfig (1:N, 通知渠道偏好)
      ├─< Device (1:N, 设备归属)
      └─< FlightMission (1:N, 任务发起人)

Device ─┬─< FlightMission (1:N)
        └─< AlertRecord (1:N)

DetectionTemplate ─┬─< TemplateTarget (1:N, 识别目标)
                   ├─< TemplateAlertRule (1:N, 预警规则)
                   └─< FlightMission (1:N)

FlightMission ─┬─< AlertRecord (1:N)
               └── FlightReport (1:1)

AiModel ──< FlightMission (1:N, 使用的模型)

AlertRecord ── AlertSnapshot (1:1, 预警截图/视频)
```

## 表结构

### user — 用户表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, 雪花算法 | 用户 ID |
| nickname | VARCHAR(50) | NOT NULL | 昵称 |
| avatar_url | VARCHAR(500) | | 头像地址 |
| phone | VARCHAR(20) | UNIQUE | 手机号 |
| email | VARCHAR(100) | UNIQUE | 邮箱 |
| password_hash | VARCHAR(200) | | 密码哈希 (BCrypt) |
| role | TINYINT | NOT NULL, DEFAULT 0 | 角色: 0=操作员, 1=管理员 |
| status | TINYINT | NOT NULL, DEFAULT 1 | 状态: 0=禁用, 1=启用 |
| last_login_time | DATETIME | | 最后登录时间 |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |
| deleted | TINYINT | NOT NULL, DEFAULT 0 | 逻辑删除 |

**索引**: `idx_phone` (phone), `idx_email` (email)

### user_auth — 用户认证方式关联表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, 雪花算法 | 主键 |
| user_id | BIGINT | NOT NULL, FK → user.id | 用户 ID |
| auth_type | VARCHAR(20) | NOT NULL | 认证类型: PHONE / WECHAT / EMAIL |
| auth_id | VARCHAR(200) | NOT NULL | 第三方标识 (微信 openid / 手机号 / 邮箱) |
| create_time | DATETIME | NOT NULL | 绑定时间 |

**索引**: `uk_auth_type_id` (auth_type, auth_id) UNIQUE

### notification_config — 通知配置表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, 雪花算法 | 主键 |
| user_id | BIGINT | NOT NULL, FK → user.id | 用户 ID |
| channel | VARCHAR(20) | NOT NULL | 渠道: WECHAT / SMS / EMAIL |
| enabled | TINYINT | NOT NULL, DEFAULT 1 | 是否启用: 0=关闭, 1=启用 |
| config_json | JSON | | 渠道配置 (如邮箱地址, 微信 openid 等) |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |

**索引**: `uk_user_channel` (user_id, channel) UNIQUE

### device — 设备表 (无人机 + 家庭摄像头统一管理)

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, 雪花算法 | 设备 ID |
| user_id | BIGINT | NOT NULL, FK → user.id | 所属用户 |
| device_type | TINYINT | NOT NULL | 设备类型: 1=无人机, 2=家庭摄像头 |
| name | VARCHAR(100) | NOT NULL | 设备名称 |
| serial_number | VARCHAR(100) | UNIQUE | 序列号 (无人机) |
| model | VARCHAR(100) | | 型号 (无人机) |
| stream_url | VARCHAR(500) | | 视频流地址 (摄像头) |
| stream_protocol | VARCHAR(20) | | 接入协议: RTSP / RTMP / GB28181 / ONVIF |
| status | TINYINT | NOT NULL, DEFAULT 0 | 状态: 0=离线, 1=待命, 2=飞行中, 3=维护中 |
| total_flight_hours | DECIMAL(10,2) | DEFAULT 0 | 累计飞行时长 (小时, 无人机) |
| purchase_date | DATE | | 购入日期 (无人机) |
| last_online_time | DATETIME | | 最后在线时间 |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |
| deleted | TINYINT | NOT NULL, DEFAULT 0 | 逻辑删除 |

**索引**: `idx_user_id` (user_id), `idx_device_type_status` (device_type, status), `uk_serial_number` (serial_number) UNIQUE

**状态转换**:
```
离线 ←→ 待命 → 飞行中 → 待命
              → 维护中 → 待命
```

### detection_template — 检测模板表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, 雪花算法 | 模板 ID |
| name | VARCHAR(100) | NOT NULL | 模板名称 |
| description | VARCHAR(500) | | 模板描述 |
| created_by | BIGINT | NOT NULL, FK → user.id | 创建人 |
| version | INT | NOT NULL, DEFAULT 1 | 乐观锁版本号 |
| status | TINYINT | NOT NULL, DEFAULT 1 | 状态: 0=禁用, 1=启用 |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |
| deleted | TINYINT | NOT NULL, DEFAULT 0 | 逻辑删除 |

**索引**: `idx_created_by` (created_by)

### template_target — 模板识别目标表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, 雪花算法 | 主键 |
| template_id | BIGINT | NOT NULL, FK → detection_template.id | 模板 ID |
| target_label | VARCHAR(50) | NOT NULL | 目标类别名称 (如 "人员", "车辆") |
| confidence_threshold | DECIMAL(3,2) | NOT NULL, DEFAULT 0.50 | 识别置信度阈值 |
| is_alert_target | TINYINT | NOT NULL, DEFAULT 0 | 是否为预警目标: 0=仅识别, 1=触发预警 |
| create_time | DATETIME | NOT NULL | 创建时间 |

**索引**: `idx_template_id` (template_id)

### template_alert_rule — 模板预警规则表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, 雪花算法 | 主键 |
| template_id | BIGINT | NOT NULL, FK → detection_template.id | 模板 ID |
| rule_name | VARCHAR(100) | NOT NULL | 规则名称 |
| rule_condition | JSON | NOT NULL | 规则条件 (JSON 结构化) |
| alert_level | TINYINT | NOT NULL, DEFAULT 1 | 预警等级: 1=普通, 2=重要, 3=紧急 |
| create_time | DATETIME | NOT NULL | 创建时间 |

**索引**: `idx_template_id` (template_id)

### ai_model — AI 模型表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, 雪花算法 | 模型 ID |
| name | VARCHAR(100) | NOT NULL | 模型名称 |
| version | VARCHAR(50) | NOT NULL | 版本号 |
| description | VARCHAR(500) | | 版本说明 |
| file_path | VARCHAR(500) | NOT NULL | MinIO 存储路径 |
| file_size | BIGINT | NOT NULL | 文件大小 (字节) |
| file_md5 | VARCHAR(32) | NOT NULL | 文件 MD5 校验码 |
| supported_labels | JSON | | 支持的识别类别列表 |
| format | VARCHAR(20) | NOT NULL | 模型格式: ONNX / PT / ENGINE |
| status | TINYINT | NOT NULL, DEFAULT 0 | 状态: 0=待校验, 1=活跃, 2=归档, 3=校验失败 |
| validation_message | VARCHAR(500) | | 校验结果说明 |
| uploaded_by | BIGINT | NOT NULL, FK → user.id | 上传人 |
| create_time | DATETIME | NOT NULL | 上传时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |

**索引**: `idx_name_version` (name, version), `idx_status` (status)

**状态转换**:
```
待校验 → 活跃 (校验通过)
待校验 → 校验失败 (校验不通过)
活跃 → 归档
```

### flight_mission — 飞行任务表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, 雪花算法 | 任务 ID |
| device_id | BIGINT | NOT NULL, FK → device.id | 设备 ID |
| template_id | BIGINT | FK → detection_template.id | 使用的检测模板 |
| model_id | BIGINT | FK → ai_model.id | 使用的 AI 模型 |
| operator_id | BIGINT | NOT NULL, FK → user.id | 操作员 |
| status | TINYINT | NOT NULL, DEFAULT 0 | 状态: 0=准备中, 1=进行中, 2=已完成, 3=异常终止 |
| start_time | DATETIME | | 开始时间 |
| end_time | DATETIME | | 结束时间 |
| flight_duration | INT | | 飞行时长 (秒) |
| route_data | JSON | | 航线数据 (GPS 轨迹) |
| detection_count | INT | DEFAULT 0 | 检测到的目标总数 |
| alert_count | INT | DEFAULT 0 | 预警总数 |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |

**索引**: `idx_device_id` (device_id), `idx_operator_start` (operator_id, start_time), `idx_status` (status)

### alert_record — 预警记录表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, 雪花算法 | 预警 ID |
| mission_id | BIGINT | FK → flight_mission.id | 关联任务 |
| device_id | BIGINT | NOT NULL, FK → device.id | 设备 ID |
| alert_type | VARCHAR(50) | NOT NULL | 预警类型 (目标类别名) |
| alert_level | TINYINT | NOT NULL, DEFAULT 1 | 预警等级: 1=普通, 2=重要, 3=紧急 |
| confidence | DECIMAL(3,2) | NOT NULL | 检测置信度 |
| latitude | DECIMAL(10,7) | | GPS 纬度 |
| longitude | DECIMAL(10,7) | | GPS 经度 |
| altitude | DECIMAL(7,2) | | 高度 (米) |
| snapshot_url | VARCHAR(500) | | 预警截图 MinIO 路径 |
| video_clip_url | VARCHAR(500) | | 预警视频片段 MinIO 路径 (前后各 15 秒) |
| is_false_alarm | TINYINT | NOT NULL, DEFAULT 0 | 是否误报: 0=否, 1=是 |
| false_alarm_by | BIGINT | FK → user.id | 标记误报的用户 |
| synced | TINYINT | NOT NULL, DEFAULT 0 | 是否已同步至服务端: 0=未同步, 1=已同步 |
| alert_time | DATETIME | NOT NULL | 预警时间 |
| create_time | DATETIME | NOT NULL | 创建时间 |

**索引**: `idx_device_alert_time` (device_id, alert_time), `idx_mission_id` (mission_id), `idx_alert_type` (alert_type), `idx_synced` (synced)

### flight_report — 飞行报告表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, 雪花算法 | 报告 ID |
| mission_id | BIGINT | NOT NULL, UNIQUE, FK → flight_mission.id | 关联任务 |
| title | VARCHAR(200) | NOT NULL | 报告标题 |
| summary_json | JSON | NOT NULL | 飞行概要 (时长/航线/高度等结构化数据) |
| detection_stats_json | JSON | | 检测统计 (目标数/预警数/类型分布) |
| report_file_url | VARCHAR(500) | | 生成的 PDF 文件路径 |
| generated_by | BIGINT | NOT NULL, FK → user.id | 生成人 |
| create_time | DATETIME | NOT NULL | 生成时间 |

**索引**: `uk_mission_id` (mission_id) UNIQUE

### video_storage — 视频存储记录表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, 雪花算法 | 主键 |
| device_id | BIGINT | NOT NULL, FK → device.id | 设备 ID |
| mission_id | BIGINT | FK → flight_mission.id | 关联任务 |
| file_path | VARCHAR(500) | NOT NULL | MinIO 存储路径 |
| file_size | BIGINT | NOT NULL | 文件大小 (字节) |
| duration | INT | | 视频时长 (秒) |
| start_time | DATETIME | NOT NULL | 录制开始时间 |
| end_time | DATETIME | | 录制结束时间 |
| create_time | DATETIME | NOT NULL | 创建时间 |

**索引**: `idx_device_start` (device_id, start_time), `idx_create_time` (create_time) — 用于按时间清理

## 全局约定

- 所有主键使用雪花算法生成 (BIGINT)，通过 `snowflake-id` 库在 Python 中生成
- 所有表包含 `create_time` 和 `update_time` 字段，通过 SQLAlchemy `default`/`onupdate` 自动填充
- 逻辑删除使用 `deleted` 字段 (TINYINT: 0=未删除, 1=已删除)
- 乐观锁使用 `version` 字段 (INT)，通过 SQLAlchemy `with_for_update()` 或手动版本检查实现
- 时间字段统一 DATETIME 类型，Python 使用 `datetime.datetime`（UTC 存储，接口层 ISO 8601 输出）
- 布尔字段统一 TINYINT 类型，Python 使用 `bool`（Pydantic 自动转换，接口层和数据库层类型一致）
- ORM 查询使用 SQLAlchemy Column 对象（`User.phone == phone`），禁止字符串拼接 SQL
- 禁止 `SELECT *`，使用 `query.with_entities(User.id, User.nickname)` 明确列出字段
- 数据库迁移使用 Alembic，每次表结构变更生成迁移版本文件
- 字符集 UTF8MB4，排序规则 utf8mb4_general_ci
