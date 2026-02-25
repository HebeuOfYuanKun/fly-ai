"""数据库索引定义文档（参考 data-model.md）。

索引已在各 Alembic 迁移文件和 SQLAlchemy 模型中定义：
- user: idx_phone (phone), idx_email (email)
- user_auth: uk_auth_type_id (auth_type, auth_id) UNIQUE
- notification_config: uk_user_channel (user_id, channel) UNIQUE
- device: idx_user_id, idx_device_type_status, uk_serial_number UNIQUE
- detection_template: idx_created_by
- template_target: idx_template_id
- template_alert_rule: idx_template_id
- ai_model: idx_name_version, idx_status
- flight_mission: idx_device_id, idx_operator_start, idx_status
- alert_record: idx_device_alert_time, idx_mission_id, idx_alert_type, idx_synced
- flight_report: uk_mission_id UNIQUE
- video_storage: idx_device_start, idx_create_time
"""
