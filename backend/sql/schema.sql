-- ============================================================
-- Fly AI 无人机智能管控平台 - 全量建表 SQL
-- 数据库: fly_ai
-- 字符集: utf8mb4
-- 引擎: InnoDB
-- 生成日期: 2026-02-24
-- ============================================================

CREATE DATABASE IF NOT EXISTS `fly_ai`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

USE `fly_ai`;

-- -----------------------------------------------------------
-- 1. 用户表
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS `user` (
    `id`              BIGINT       NOT NULL COMMENT '雪花算法主键',
    `nickname`        VARCHAR(50)  NOT NULL DEFAULT '' COMMENT '昵称',
    `avatar_url`      VARCHAR(500) NULL COMMENT '头像地址',
    `phone`           VARCHAR(20)  NULL COMMENT '手机号',
    `email`           VARCHAR(100) NULL COMMENT '邮箱',
    `password_hash`   VARCHAR(200) NULL COMMENT '密码哈希(BCrypt)',
    `role`            INT          NOT NULL DEFAULT 0 COMMENT '角色: 0=操作员, 1=管理员',
    `status`          INT          NOT NULL DEFAULT 1 COMMENT '状态: 0=禁用, 1=启用',
    `last_login_time` DATETIME     NULL COMMENT '最后登录时间',
    `deleted`         INT          NOT NULL DEFAULT 0 COMMENT '逻辑删除: 0=未删除, 1=已删除',
    `created_at`      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_phone` (`phone`),
    UNIQUE KEY `uk_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='用户表';

-- -----------------------------------------------------------
-- 2. 用户认证方式关联表
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS `user_auth` (
    `id`         BIGINT       NOT NULL COMMENT '雪花算法主键',
    `user_id`    BIGINT       NOT NULL COMMENT '用户ID',
    `auth_type`  VARCHAR(20)  NOT NULL COMMENT '认证类型: PHONE/WECHAT/EMAIL',
    `auth_id`    VARCHAR(200) NOT NULL COMMENT '第三方标识(openid/手机号/邮箱)',
    `created_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_auth_type_id` (`auth_type`, `auth_id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='用户认证方式关联表';

-- -----------------------------------------------------------
-- 3. 设备表 (无人机 + 家庭摄像头统一管理)
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS `device` (
    `id`                 BIGINT        NOT NULL COMMENT '雪花算法主键',
    `user_id`            BIGINT        NOT NULL COMMENT '所属用户',
    `device_type`        INT           NOT NULL COMMENT '设备类型: 1=无人机, 2=摄像头',
    `name`               VARCHAR(100)  NOT NULL COMMENT '设备名称',
    `serial_number`      VARCHAR(100)  NULL COMMENT '序列号(无人机)',
    `model`              VARCHAR(100)  NULL COMMENT '型号(无人机)',
    `stream_url`         VARCHAR(500)  NULL COMMENT '视频流地址(摄像头)',
    `stream_protocol`    VARCHAR(20)   NULL COMMENT '接入协议: RTSP/RTMP/GB28181/ONVIF',
    `status`             INT           NOT NULL DEFAULT 0 COMMENT '状态: 0=离线, 1=待命, 2=飞行中, 3=维护中',
    `total_flight_hours` DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '累计飞行时长(小时)',
    `purchase_date`      DATE          NULL COMMENT '购入日期',
    `last_online_time`   DATETIME      NULL COMMENT '最后在线时间',
    `deleted`            INT           NOT NULL DEFAULT 0 COMMENT '逻辑删除: 0=未删除, 1=已删除',
    `created_at`         DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`         DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_serial_number` (`serial_number`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_device_type_status` (`device_type`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='设备表';

-- -----------------------------------------------------------
-- 4. 检测模板表
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS `detection_template` (
    `id`          BIGINT       NOT NULL COMMENT '雪花算法主键',
    `name`        VARCHAR(100) NOT NULL COMMENT '模板名称',
    `description` VARCHAR(500) NULL COMMENT '模板描述',
    `created_by`  BIGINT       NOT NULL COMMENT '创建人',
    `version`     INT          NOT NULL DEFAULT 1 COMMENT '乐观锁版本号',
    `status`      INT          NOT NULL DEFAULT 1 COMMENT '状态: 0=禁用, 1=启用',
    `deleted`     INT          NOT NULL DEFAULT 0 COMMENT '逻辑删除: 0=未删除, 1=已删除',
    `created_at`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_created_by` (`created_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='检测模板表';

-- -----------------------------------------------------------
-- 5. 模板识别目标表
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS `template_target` (
    `id`                   BIGINT       NOT NULL COMMENT '雪花算法主键',
    `template_id`          BIGINT       NOT NULL COMMENT '模板ID',
    `target_label`         VARCHAR(50)  NOT NULL COMMENT '目标类别名称',
    `confidence_threshold` DECIMAL(3,2) NOT NULL DEFAULT 0.50 COMMENT '识别置信度阈值',
    `is_alert_target`      INT          NOT NULL DEFAULT 0 COMMENT '是否预警目标: 0=仅识别, 1=触发预警',
    `created_at`           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_template_id` (`template_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='模板识别目标表';

-- -----------------------------------------------------------
-- 6. 模板预警规则表
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS `template_alert_rule` (
    `id`             BIGINT       NOT NULL COMMENT '雪花算法主键',
    `template_id`    BIGINT       NOT NULL COMMENT '模板ID',
    `rule_name`      VARCHAR(100) NOT NULL COMMENT '规则名称',
    `rule_condition`  JSON         NOT NULL COMMENT '规则条件(JSON)',
    `alert_level`    INT          NOT NULL DEFAULT 1 COMMENT '预警等级: 1=普通, 2=重要, 3=紧急',
    `created_at`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_template_id` (`template_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='模板预警规则表';

-- -----------------------------------------------------------
-- 7. AI 模型表
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ai_model` (
    `id`                 BIGINT       NOT NULL COMMENT '雪花算法主键',
    `name`               VARCHAR(100) NOT NULL COMMENT '模型名称',
    `version`            VARCHAR(50)  NOT NULL COMMENT '版本号',
    `description`        VARCHAR(500) NULL COMMENT '版本说明',
    `file_path`          VARCHAR(500) NOT NULL COMMENT 'MinIO 存储路径',
    `file_size`          BIGINT       NOT NULL COMMENT '文件大小(字节)',
    `file_md5`           VARCHAR(32)  NOT NULL COMMENT '文件MD5校验码',
    `supported_labels`   JSON         NULL COMMENT '支持的识别类别列表',
    `format`             VARCHAR(20)  NOT NULL COMMENT '模型格式: ONNX/PT/ENGINE',
    `status`             INT          NOT NULL DEFAULT 0 COMMENT '状态: 0=待校验, 1=活跃, 2=归档, 3=校验失败',
    `validation_message` VARCHAR(500) NULL COMMENT '校验结果说明',
    `uploaded_by`        BIGINT       NOT NULL COMMENT '上传人',
    `created_at`         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_name_version` (`name`, `version`),
    KEY `idx_status` (`status`),
    KEY `idx_uploaded_by` (`uploaded_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='AI模型表';

-- -----------------------------------------------------------
-- 8. 飞行任务表
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS `flight_mission` (
    `id`               BIGINT   NOT NULL COMMENT '雪花算法主键',
    `device_id`        BIGINT   NOT NULL COMMENT '设备ID',
    `template_id`      BIGINT   NULL COMMENT '使用的检测模板',
    `model_id`         BIGINT   NULL COMMENT '使用的AI模型',
    `operator_id`      BIGINT   NOT NULL COMMENT '操作员',
    `status`           INT      NOT NULL DEFAULT 0 COMMENT '状态: 0=准备中, 1=进行中, 2=已完成, 3=异常终止',
    `start_time`       DATETIME NULL COMMENT '开始时间',
    `end_time`         DATETIME NULL COMMENT '结束时间',
    `flight_duration`  INT      NULL COMMENT '飞行时长(秒)',
    `route_data`       JSON     NULL COMMENT '航线数据(GPS轨迹)',
    `detection_count`  INT      NOT NULL DEFAULT 0 COMMENT '检测到的目标总数',
    `alert_count`      INT      NOT NULL DEFAULT 0 COMMENT '预警总数',
    `created_at`       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_device_id` (`device_id`),
    KEY `idx_operator_id` (`operator_id`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='飞行任务表';

-- -----------------------------------------------------------
-- 9. 预警记录表
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS `alert_record` (
    `id`             BIGINT        NOT NULL COMMENT '雪花算法主键',
    `mission_id`     BIGINT        NULL COMMENT '关联任务',
    `device_id`      BIGINT        NOT NULL COMMENT '设备ID',
    `alert_type`     VARCHAR(50)   NOT NULL COMMENT '预警类型(目标类别名)',
    `alert_level`    INT           NOT NULL DEFAULT 1 COMMENT '预警等级: 1=普通, 2=重要, 3=紧急',
    `confidence`     DECIMAL(3,2)  NOT NULL COMMENT '检测置信度',
    `latitude`       DECIMAL(10,7) NULL COMMENT 'GPS纬度',
    `longitude`      DECIMAL(10,7) NULL COMMENT 'GPS经度',
    `altitude`       DECIMAL(7,2)  NULL COMMENT '高度(米)',
    `snapshot_url`   VARCHAR(500)  NULL COMMENT '预警截图MinIO路径',
    `video_clip_url` VARCHAR(500)  NULL COMMENT '预警视频片段MinIO路径',
    `is_false_alarm` INT           NOT NULL DEFAULT 0 COMMENT '是否误报: 0=否, 1=是',
    `false_alarm_by` BIGINT        NULL COMMENT '标记误报的用户',
    `synced`         INT           NOT NULL DEFAULT 0 COMMENT '同步状态: 0=未同步, 1=已同步',
    `alert_time`     DATETIME      NOT NULL COMMENT '预警时间',
    `created_at`     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_device_alert_time` (`device_id`, `alert_time`),
    KEY `idx_mission_id` (`mission_id`),
    KEY `idx_alert_type` (`alert_type`),
    KEY `idx_synced` (`synced`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='预警记录表';

-- -----------------------------------------------------------
-- 10. 飞行报告表
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS `flight_report` (
    `id`                   BIGINT       NOT NULL COMMENT '雪花算法主键',
    `mission_id`           BIGINT       NOT NULL COMMENT '关联任务',
    `title`                VARCHAR(200) NOT NULL COMMENT '报告标题',
    `summary_json`         JSON         NOT NULL COMMENT '飞行概要(结构化数据)',
    `detection_stats_json` JSON         NULL COMMENT '检测统计(目标数/预警数/分布)',
    `report_file_url`      VARCHAR(500) NULL COMMENT 'MinIO报告文件路径',
    `generated_by`         BIGINT       NOT NULL COMMENT '生成人',
    `created_at`           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_mission_id` (`mission_id`),
    KEY `idx_generated_by` (`generated_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='飞行报告表';

-- -----------------------------------------------------------
-- 11. 视频存储记录表
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS `video_storage` (
    `id`         BIGINT       NOT NULL COMMENT '雪花算法主键',
    `device_id`  BIGINT       NOT NULL COMMENT '设备ID',
    `mission_id` BIGINT       NULL COMMENT '关联任务',
    `file_path`  VARCHAR(500) NOT NULL COMMENT 'MinIO存储路径',
    `file_size`  BIGINT       NOT NULL COMMENT '文件大小(字节)',
    `duration`   INT          NULL COMMENT '视频时长(秒)',
    `start_time` DATETIME     NOT NULL COMMENT '录制开始时间',
    `end_time`   DATETIME     NULL COMMENT '录制结束时间',
    `created_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_device_id` (`device_id`),
    KEY `idx_mission_id` (`mission_id`),
    KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='视频存储记录表';

-- -----------------------------------------------------------
-- 12. 用户通知配置表
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS `notification_config` (
    `id`          BIGINT      NOT NULL COMMENT '雪花算法主键',
    `user_id`     BIGINT      NOT NULL COMMENT '用户ID',
    `channel`     VARCHAR(20) NOT NULL COMMENT '通知渠道: WECHAT/SMS/EMAIL',
    `enabled`     INT         NOT NULL DEFAULT 1 COMMENT '是否启用: 0=禁用, 1=启用',
    `config_json` JSON        NULL COMMENT '渠道配置(邮箱地址/openid等)',
    `created_at`  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_user_channel` (`user_id`, `channel`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='用户通知配置表';
