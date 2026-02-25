# Tasks: 无人机 AI 智能管控平台

**Input**: Design documents from `/specs/001-drone-ai-platform/`
**Prerequisites**: plan.md (required), spec.md (required), research.md, data-model.md, contracts/

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

---

## Phase 1: Setup (项目初始化)

**Purpose**: 创建 4 个子项目的基础目录结构和依赖管理

- [x] T001 Create backend project structure with FastAPI skeleton in backend/app/main.py
- [x] T002 [P] Initialize Python virtual environment and create backend/requirements.txt with FastAPI, SQLAlchemy, uvicorn, pydantic, python-jose, passlib, celery, redis, minio, ultralytics, opencv-python, onnxruntime dependencies
- [x] T003 [P] Create Electron + Vue 3 project structure in client/ using electron-vite scaffold (package.json, vite.config.ts, electron-builder.yml)
- [x] T003b [P] Initialize Capacitor in client/ project (npx cap init, capacitor.config.ts, add android/ios platforms)
- [x] T004 [P] Create Vue 3 + Element Plus admin project in admin/ (package.json, vite.config.ts, router setup)
- [x] T005 [P] Create ZLMediaKit Docker Compose configuration in media-server/docker-compose.yml with GB28181/RTSP/WebRTC enabled
- [x] T006 [P] Create ZLMediaKit config file in media-server/config/config.ini with low-latency WebRTC settings

---

## Phase 2: Foundational (基础架构)

**Purpose**: 所有用户故事依赖的核心基础设施，MUST 全部完成后才能开始用户故事

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [x] T007 Implement application config using Pydantic Settings in backend/app/core/config.py (database URL, Redis, MinIO, JWT, media server, notification credentials)
- [x] T008 Implement SQLAlchemy async engine and session factory in backend/app/core/database.py
- [x] T009 [P] Implement Redis connection pool in backend/app/core/redis.py
- [x] T010 [P] Implement MinIO client wrapper in backend/app/core/minio_client.py (upload, download, delete, presigned URL)
- [x] T011 [P] Implement snowflake ID generator in backend/app/core/snowflake.py
- [x] T012 Implement unified API response model (Result with code/message/data) in backend/app/common/response.py
- [x] T013 [P] Implement error codes enum organized by business domain (10xxx~90xxx) in backend/app/common/error_codes.py
- [x] T014 [P] Implement global exception handler in backend/app/common/exceptions.py (BusinessException, catch-all handler)
- [x] T015 [P] Implement unified pagination model and utility in backend/app/common/pagination.py (max_size=200)
- [x] T016 [P] Implement FastAPI dependency injection utilities in backend/app/common/deps.py (get_db session, get_current_user)
- [x] T017 Implement JWT authentication core (create_token, verify_token, token blacklist via Redis) in backend/app/core/security.py
- [x] T018 Implement Celery app configuration with Redis broker in backend/app/core/celery_app.py
- [x] T019 Configure FastAPI app in backend/app/main.py (CORS middleware, exception handlers, router includes, JSON serialization with ISO 8601)
- [x] T019b Implement role-based access control decorator (require_role) in backend/app/common/deps.py (admin/operator permission check on JWT claims, reusable FastAPI Depends)
- [x] T020 Initialize Alembic migration environment in backend/alembic/ (alembic.ini, env.py with async support)
- [x] T021 [P] Create Electron main process entry in client/electron/main.ts (window creation, system tray, IPC setup)
- [x] T022 [P] Create Electron preload script in client/electron/preload.ts (expose IPC API to renderer)
- [x] T023 [P] Create Vue 3 app entry in client/src/main.ts with Vue Router, Pinia store, Element Plus
- [x] T024 [P] Create API request wrapper with axios interceptors (JWT token, error handling) in client/src/api/request.ts
- [x] T025 Create base layout component with sidebar navigation in client/src/components/Layout.vue (响应式布局，适配桌面端和移动端屏幕尺寸)
- [x] T025b [P] Create platform adapter modules in client/src/platform/desktop.ts (Electron IPC) and client/src/platform/mobile.ts (Capacitor plugins) for cross-platform native feature abstraction

**Checkpoint**: Foundation ready - user story implementation can now begin

---

## Phase 3: User Story 1 - 用户注册与多方式登录 (Priority: P1) 🎯 MVP

**Goal**: 用户通过手机号/微信/邮箱登录平台，三端数据一致

**Independent Test**: 用户可通过手机号验证码完成注册并登录，在 Electron 桌面端访问个人主页

### Implementation for User Story 1

- [x] T026 [P] [US1] Create User SQLAlchemy model in backend/app/auth/models.py (id, nickname, avatar_url, phone, email, password_hash, role, status, last_login_time, create_time, update_time, deleted)
- [x] T027 [P] [US1] Create UserAuth SQLAlchemy model in backend/app/auth/models.py (id, user_id, auth_type, auth_id, create_time)
- [x] T028 [US1] Create Alembic migration for user and user_auth tables in backend/alembic/versions/
- [x] T029 [P] [US1] Create auth Pydantic schemas in backend/app/auth/schemas.py (RegisterRequest, LoginPhoneRequest, LoginEmailRequest, LoginWechatRequest, SendSmsRequest, UserProfileResponse, TokenResponse)
- [x] T030 [US1] Implement auth service in backend/app/auth/service.py (register_by_phone, login_by_phone, login_by_email, login_by_wechat, send_sms_code, get_profile, update_profile, account lockout after 5 failures)
- [x] T031 [US1] Implement auth API router in backend/app/auth/router.py (POST register/phone, POST login/phone, POST login/email, POST login/wechat, POST sms/send, POST logout, GET profile, PUT profile)
- [x] T032 [P] [US1] Create login page in client/src/views/login/LoginView.vue (phone/wechat/email tabs, verification code input)
- [x] T033 [P] [US1] Create auth Pinia store in client/src/store/auth.ts (token management, user info, login/logout actions)
- [x] T034 [US1] Create Vue Router with auth guard in client/src/router/index.ts (redirect to login if not authenticated)
- [x] T035 [US1] Create home page with user profile display in client/src/views/home/HomeView.vue

**Checkpoint**: User Story 1 independently functional — users can register, login, and view home page

---

## Phase 4: User Story 2 - 无人机信息管理 (Priority: P1)

**Goal**: 运营人员可以在平台中增删改查无人机信息，按型号/状态筛选

**Independent Test**: 在桌面端添加一架无人机，筛选验证正确，状态变更正常

### Implementation for User Story 2

- [x] T036 [P] [US2] Create Device SQLAlchemy model in backend/app/device/models.py (id, user_id, device_type, name, serial_number, model, stream_url, stream_protocol, status, total_flight_hours, purchase_date, last_online_time, create_time, update_time, deleted)
- [x] T037 [US2] Create Alembic migration for device table in backend/alembic/versions/
- [x] T038 [P] [US2] Create device Pydantic schemas in backend/app/device/schemas.py (DeviceCreateRequest, DeviceUpdateRequest, DeviceResponse, DeviceListQuery)
- [x] T039 [US2] Implement device service in backend/app/device/service.py (create, get_by_id, list with filters, update, delete, update_status with state machine validation)
- [x] T040 [US2] Implement device API router in backend/app/device/router.py (POST, GET list, GET detail, PUT, DELETE, PUT status)
- [x] T041 [P] [US2] Create device list page in client/src/views/device/DeviceListView.vue (table with filters: device_type, status, keyword; pagination)
- [x] T042 [P] [US2] Create device detail/edit page in client/src/views/device/DeviceDetailView.vue (form with all fields, status badge)
- [x] T043 [US2] Create device API module in client/src/api/device.ts

**Checkpoint**: User Story 2 independently functional — full device CRUD with filtering

---

## Phase 5: User Story 3 - 视频流接入与实时查看 (Priority: P1)

**Goal**: 操作员可查看经过 AI 标注的实时视频流（绿色识别框/红色预警框 + 时间戳），支持多种视频源和截图

**Independent Test**: 输入视频流地址进行拉流，在桌面端看到带标注的实时画面，可截图保存

### Implementation for User Story 3

- [x] T044 [P] [US3] Implement ZLMediaKit API client in backend/app/stream/service.py (addStreamProxy for pull, getMediaList, close_stream, get WebRTC/FLV/HLS play URLs)
- [x] T045 [P] [US3] Create stream Pydantic schemas in backend/app/stream/schemas.py (StartStreamRequest, PlayUrlResponse, ScreenshotRequest)
- [x] T046 [US3] Implement stream API router in backend/app/stream/router.py (POST start, POST stop, GET play-url, POST screenshot, GET active)
- [x] T047 [P] [US3] Create VideoPlayer Vue component in client/src/components/VideoPlayer.vue (WebRTC player with flv.js fallback, fullscreen toggle)
- [x] T048 [US3] Create stream viewing page in client/src/views/stream/StreamView.vue (device selector, stream URL input, VideoPlayer integration, screenshot button)
- [x] T049 [P] [US3] Implement screenshot IPC handler in client/electron/ipc/screenshot.ts (capture current frame, save to local file)
- [x] T050 [US3] Create stream API module in client/src/api/stream.ts

**Checkpoint**: User Story 3 independently functional — video streams viewable with multi-protocol support and screenshots

---

## Phase 6: User Story 4 - AI 智能检测与实时预警 (Priority: P1)

**Goal**: 对视频流实时 AI 分析，绿色框标注识别目标、红色框标注预警目标，预警通知本地生成后上传

**Independent Test**: 视频流中出现预警目标时红色框标注，生成预警通知本地存储；识别目标绿色框标注不触发预警

### Implementation for User Story 4

- [x] T051 [P] [US4] Implement YOLO inference engine in backend/app/detection/yolo_engine.py (load ONNX model, predict on frame, return detections with bbox/class/confidence)
- [x] T052 [P] [US4] Implement frame processor with annotations in backend/app/detection/frame_processor.py (draw green boxes for recognition targets, red boxes for alert targets, overlay timestamp yyyy-MM-dd HH:mm:ss)
- [x] T053 [US4] Implement model manager with hot-reload in backend/app/detection/model_manager.py (load/switch model versions at runtime without restart)
- [x] T054 [US4] Implement stream processor pipeline in backend/app/detection/stream_processor.py (pull frames from ZLMediaKit → YOLO inference → annotate → push annotated stream back)
- [x] T055 [P] [US4] Create AlertRecord SQLAlchemy model in backend/app/alert/models.py (id, mission_id, device_id, alert_type, alert_level, confidence, latitude, longitude, altitude, snapshot_url, video_clip_url, is_false_alarm, false_alarm_by, synced, alert_time, create_time)
- [x] T056 [US4] Create Alembic migration for alert_record table in backend/alembic/versions/
- [x] T057 [US4] Implement alert generator in backend/app/detection/service.py (detect alert targets → capture screenshot → save to MinIO → create AlertRecord → push via WebSocket)
- [x] T058 [US4] Implement detection API router in backend/app/detection/router.py (POST start, POST stop, GET status, POST feedback for false alarm)
- [x] T059 [P] [US4] Create detection Pydantic schemas in backend/app/detection/schemas.py (StartDetectionRequest, DetectionStatusResponse, FeedbackRequest)
- [x] T060 [US4] Implement WebSocket endpoint for real-time alert push in backend/app/detection/router.py (/ws/alerts)
- [x] T061 [P] [US4] Implement local alert storage and sync in client/electron/ipc/notification.ts (SQLite/electron-store for offline alerts, auto-upload on reconnect)
- [x] T062 [US4] Create alert sync API in backend/app/alert/router.py (POST /alerts/sync for batch upload)
- [x] T063 [US4] Integrate detection controls into stream view in client/src/views/stream/StreamView.vue (start/stop detection button, template selector, real-time alert popup)
- [x] T063b [US4] Implement device disconnect detection and graceful degradation in backend/app/detection/stream_processor.py (on disconnect: continue AI detection on cached frames, stop generating incomplete alert video clips, mark mission as abnormally terminated)
- [x] T064 [US4] Create detection API module in client/src/api/detection.ts

**Checkpoint**: User Story 4 independently functional — full AI detection pipeline with real-time annotations and local alert storage

---

## Phase 7: User Story 5 - 家庭摄像头接入与 AI 预警 (Priority: P2)

**Goal**: 用户将家庭摄像头接入平台，共享 AI 检测和预警能力

**Independent Test**: 添加一台摄像头（填写 RTSP 地址），平台拉流检测，预警正常触发

### Implementation for User Story 5

- [x] T065 [US5] Add camera-specific fields handling in device service in backend/app/device/service.py (validate stream_url for camera type, test connectivity)
- [x] T066 [US5] Create camera add/edit form in client/src/views/device/DeviceDetailView.vue (stream URL input, protocol selector, connection test button)
- [x] T067 [US5] Add camera device type filter option in device list page in client/src/views/device/DeviceListView.vue

**Checkpoint**: User Story 5 independently functional — cameras added and share detection pipeline with drones

---

## Phase 8: User Story 6 - 检测模板配置 (Priority: P2)

**Goal**: 管理员创建检测模板，定义识别目标和预警规则，可应用到飞行任务

**Independent Test**: 创建"工地巡检"模板，配置识别目标和预警规则，应用到设备任务

### Implementation for User Story 6

- [x] T068 [P] [US6] Create DetectionTemplate SQLAlchemy model in backend/app/template/models.py (id, name, description, created_by, version, status, create_time, update_time, deleted)
- [x] T069 [P] [US6] Create TemplateTarget SQLAlchemy model in backend/app/template/models.py (id, template_id, target_label, confidence_threshold, is_alert_target, create_time)
- [x] T070 [P] [US6] Create TemplateAlertRule SQLAlchemy model in backend/app/template/models.py (id, template_id, rule_name, rule_condition, alert_level, create_time)
- [x] T071 [US6] Create Alembic migration for detection_template, template_target, template_alert_rule tables in backend/alembic/versions/
- [x] T072 [P] [US6] Create template Pydantic schemas in backend/app/template/schemas.py (TemplateCreateRequest, TemplateUpdateRequest with version field, TargetRequest, AlertRuleRequest, TemplateDetailResponse)
- [x] T073 [US6] Implement template service in backend/app/template/service.py (CRUD with optimistic locking on update using version check, add targets, add alert rules)
- [x] T074 [US6] Implement template API router in backend/app/template/router.py (POST, GET list, GET detail, PUT with version, DELETE, POST targets, POST alert-rules)
- [x] T075 [P] [US6] Create template list page in client/src/views/template/TemplateListView.vue (table with status filter, create button)
- [x] T076 [US6] Create template editor page in client/src/views/template/TemplateEditorView.vue (name/description form, target list with add/remove, alert rule config, version conflict warning)
- [x] T077 [US6] Create template API module in client/src/api/template.ts

**Checkpoint**: User Story 6 independently functional — templates configurable with optimistic locking protection

---

## Phase 9: User Story 7 - 预警记录管理 (Priority: P2)

**Goal**: 操作员查看和管理历史预警记录，支持筛选和导出

**Independent Test**: 预警列表按时间/设备/类型筛选正确，详情页展示截图和视频片段

### Implementation for User Story 7

- [x] T078 [P] [US7] Create alert Pydantic schemas in backend/app/alert/schemas.py (AlertListQuery, AlertDetailResponse, AlertSyncRequest, AlertExportQuery, AlertStatsResponse)
- [x] T079 [US7] Implement alert query service in backend/app/alert/service.py (list with filters by device_id/alert_type/time_range/alert_level, get detail, export to CSV/Excel, statistics aggregation)
- [x] T080 [US7] Implement alert API router in backend/app/alert/router.py (GET list, GET detail, GET export, GET statistics)
- [x] T081 [P] [US7] Create alert list page in client/src/views/alert/AlertListView.vue (table with time range picker, device filter, alert type filter, level filter, pagination)
- [x] T082 [US7] Create alert detail page in client/src/views/alert/AlertDetailView.vue (screenshot display, video clip playback, GPS location map, confidence, false alarm button)
- [x] T083 [US7] Create alert API module in client/src/api/alert.ts

**Checkpoint**: User Story 7 independently functional — full alert history browsing with filters and export

---

## Phase 10: User Story 10 - Web 管理后台 (Priority: P2)

**Goal**: 管理员通过独立 Web 后台管理用户、设备、模型、模板和系统配置

**Independent Test**: 管理员登录后台，查看用户列表、审核模型、管理设备

### Implementation for User Story 10

- [x] T084 [P] [US10] Create admin layout with sidebar menu in admin/src/components/AdminLayout.vue
- [x] T085 [P] [US10] Create admin login page in admin/src/views/login/LoginView.vue (admin-only authentication)
- [x] T086 [P] [US10] Create admin API request wrapper in admin/src/api/request.ts (axios with JWT interceptor, pointing to same backend)
- [x] T087 [P] [US10] Create admin router with auth guard in admin/src/router/index.ts
- [x] T088 [US10] Create dashboard page with overview statistics in admin/src/views/dashboard/DashboardView.vue (total users, devices, alerts count, recent activity)
- [x] T089 [US10] Create user management page in admin/src/views/user/UserListView.vue (user list with role/status filters, enable/disable actions)
- [x] T090 [US10] Create device management page in admin/src/views/device/DeviceListView.vue (all devices by type/status, management operations)
- [x] T091 [US10] Create model audit page in admin/src/views/model/ModelAuditView.vue (pending models list, approve/reject with reason)
- [x] T092 [US10] Create template management page in admin/src/views/template/TemplateListView.vue (all templates, edit/delete)
- [x] T093 [US10] Create system settings page in admin/src/views/system/SystemSettingsView.vue (storage cleanup policy, default notification channels, global configs)

**Checkpoint**: User Story 10 independently functional — admin backend fully operational

---

## Phase 11: User Story 8 - 飞行报告生成 (Priority: P3)

**Goal**: 飞行任务完成后生成汇总报告，支持在线预览和 PDF 下载

**Independent Test**: 任务完成后点击"生成报告"，30 秒内可预览并下载 PDF

### Implementation for User Story 8

- [x] T094 [P] [US8] Create FlightMission SQLAlchemy model in backend/app/mission/models.py (id, device_id, template_id, model_id, operator_id, status, start_time, end_time, flight_duration, route_data, detection_count, alert_count, create_time, update_time)
- [x] T095 [P] [US8] Create FlightReport SQLAlchemy model in backend/app/report/models.py (id, mission_id, title, summary_json, detection_stats_json, report_file_url, generated_by, create_time)
- [x] T096 [US8] Create Alembic migration for flight_mission and flight_report tables in backend/alembic/versions/
- [x] T097 [P] [US8] Create mission and report Pydantic schemas in backend/app/mission/schemas.py and backend/app/report/schemas.py
- [x] T098 [US8] Implement mission service in backend/app/mission/service.py (create, start, complete, list, get detail)
- [x] T099 [US8] Implement report generation service in backend/app/report/service.py (aggregate flight data + detection stats + alert list → generate PDF via reportlab/weasyprint → upload to MinIO)
- [x] T100 [US8] Implement report generation as Celery async task in backend/app/report/tasks.py
- [x] T101 [US8] Implement mission and report API routers in backend/app/mission/router.py and backend/app/report/router.py
- [x] T102 [P] [US8] Create mission list page in client/src/views/mission/MissionListView.vue
- [x] T103 [US8] Create report preview and download page in client/src/views/report/ReportView.vue (inline PDF preview, download button)
- [x] T104 [US8] Create mission and report API modules in client/src/api/mission.ts and client/src/api/report.ts

**Checkpoint**: User Story 8 independently functional — reports generated asynchronously with PDF download

---

## Phase 12: User Story 9 - AI 模型管理 (Priority: P3)

**Goal**: 管理员上传/管理 AI 模型版本，服务端校验，支持热切换

**Independent Test**: 上传模型文件，服务端校验通过后启用，切换到新版本检测正常

### Implementation for User Story 9

- [x] T105 [P] [US9] Create AiModel SQLAlchemy model in backend/app/ai_model/models.py (id, name, version, description, file_path, file_size, file_md5, supported_labels, format, status, validation_message, uploaded_by, create_time, update_time)
- [x] T106 [P] [US9] Create VideoStorage SQLAlchemy model in backend/app/stream/models.py (id, device_id, mission_id, file_path, file_size, duration, start_time, end_time, create_time)
- [x] T107 [US9] Create Alembic migration for ai_model and video_storage tables in backend/alembic/versions/
- [x] T108 [P] [US9] Create model Pydantic schemas in backend/app/ai_model/schemas.py (ModelUploadRequest, ModelDetailResponse, ModelListQuery)
- [x] T109 [US9] Implement model file validator in backend/app/ai_model/validator.py (MD5 checksum, ONNX/PT format check, attempt model load, verify input/output dimensions)
- [x] T110 [US9] Implement model validation as Celery async task in backend/app/ai_model/tasks.py
- [x] T111 [US9] Implement model service in backend/app/ai_model/service.py (upload with streaming, list, get detail, activate, archive, get validation status)
- [x] T112 [US9] Implement model API router in backend/app/ai_model/router.py (POST upload, GET list, GET detail, PUT activate, PUT archive, GET validation-status)
- [x] T113 [P] [US9] Create model list page in client/src/views/model/ModelListView.vue (version list, status badges, activate/archive buttons)
- [x] T114 [US9] Create model upload page in client/src/views/model/ModelUploadView.vue (file picker, version/description form, upload progress, validation status polling)
- [x] T115 [US9] Create model API module in client/src/api/model.ts

**Checkpoint**: User Story 9 independently functional — full model lifecycle management with server-side validation

---

## Phase 13: User Story (附加) - 通知配置与视频存储 (Priority: P2)

**Goal**: 用户自定义预警通知渠道，系统自动管理视频存储

**Independent Test**: 用户配置启用微信+邮件通知，预警推送正确；存储满时自动清理最早视频

### Implementation

- [x] T116 [P] Create NotificationConfig SQLAlchemy model in backend/app/notification/models.py (id, user_id, channel, enabled, config_json, create_time, update_time)
- [x] T117 Create Alembic migration for notification_config table in backend/alembic/versions/
- [x] T118 [P] Create notification Pydantic schemas in backend/app/notification/schemas.py (NotificationConfigResponse, UpdateConfigRequest, TestNotificationRequest)
- [x] T119 Implement notification service in backend/app/notification/service.py (get_config, update_config, dispatch_alert based on user channels)
- [x] T120 [P] Implement WeChat notifier in backend/app/notification/wechat.py (template message via WeChat Official Account API)
- [x] T121 [P] Implement SMS notifier in backend/app/notification/sms.py (Aliyun SMS API)
- [x] T122 [P] Implement email notifier in backend/app/notification/email.py (aiosmtplib async email)
- [x] T123 Implement notification dispatch as Celery task in backend/app/notification/tasks.py (receive alert → fan out to enabled channels)
- [x] T124 Implement notification API router in backend/app/notification/router.py (GET config, PUT config, POST test)
- [x] T125 Implement video storage cleanup scheduler in backend/app/stream/cleanup.py (Celery beat task, delete oldest by create_time when storage threshold exceeded)
- [x] T126 Create notification settings page in client/src/views/settings/NotificationSettingsView.vue (channel toggles, test notification button)
- [x] T127 Create notification API module in client/src/api/notification.ts
- [x] T127b Implement mobile push notification via Capacitor PushNotifications plugin in client/src/platform/mobile.ts (register device token, handle foreground/background notifications)

**Checkpoint**: Notification channels and storage management operational

---

## Phase 14: Polish & Cross-Cutting Concerns

**Purpose**: 跨用户故事的质量改进和完善

- [x] T128 [P] Implement Alembic migration for all remaining tables and verify full schema in backend/alembic/versions/
- [x] T129 [P] Add CORS configuration for admin frontend origin in backend/app/main.py
- [x] T130 Create backend pytest conftest.py with test database and fixtures in backend/tests/conftest.py
- [x] T131 [P] Write contract tests for auth API endpoints in backend/tests/contract/test_auth.py
- [x] T132 [P] Write contract tests for device API endpoints in backend/tests/contract/test_device.py
- [x] T133 [P] Write contract tests for alert API endpoints in backend/tests/contract/test_alert.py
- [x] T134 [P] Write contract tests for template API endpoints in backend/tests/contract/test_template.py
- [x] T135 Code cleanup and linting pass across backend/ (ruff format + ruff check)
- [x] T136 [P] Code cleanup and linting pass across client/ (eslint + prettier)
- [x] T136b [P] Build and test Capacitor Android APK (npx cap sync android, Android Studio build)
- [x] T136c [P] Build and test Capacitor iOS IPA (npx cap sync ios, Xcode build, requires macOS)
- [x] T137 [P] Code cleanup and linting pass across admin/ (eslint + prettier)
- [x] T138 Performance optimization: add database indexes per data-model.md index definitions
- [x] T139 Security hardening: rate limiting on auth endpoints, input sanitization
- [x] T140 Run quickstart.md validation end-to-end

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup (Phase 1) completion - BLOCKS all user stories
- **US1 (Phase 3)**: Depends on Foundational - auth is required before any other story
- **US2 (Phase 4)**: Depends on US1 (needs auth for API access)
- **US3 (Phase 5)**: Depends on US2 (needs device entity to associate streams)
- **US4 (Phase 6)**: Depends on US3 (needs video stream pipeline to apply AI detection)
- **US5 (Phase 7)**: Depends on US2 + US4 (device model + detection pipeline)
- **US6 (Phase 8)**: Depends on US4 (templates configure detection behavior)
- **US7 (Phase 9)**: Depends on US4 (alert records generated by detection)
- **US10 (Phase 10)**: Depends on US1 (needs auth system, can parallel with US5-US7)
- **US8 (Phase 11)**: Depends on US2 + US4 (needs device + detection data)
- **US9 (Phase 12)**: Depends on US4 (model management serves detection engine)
- **Notification (Phase 13)**: Depends on US4 (notification channels serve alert dispatch)
- **Polish (Phase 14)**: Depends on all desired user stories being complete

### Parallel Opportunities

Within each phase, tasks marked [P] can run concurrently:
- **Phase 1**: T002~T006 (5 tasks parallel)
- **Phase 2**: T009~T011, T013~T016, T021~T025 (12 tasks parallel across backend + frontend)
- **Phase 3**: T026~T027, T029, T032~T033 (5 tasks parallel)
- **Phase 6**: T051~T052, T055, T059, T061 (5 tasks parallel)
- **Phase 10**: T084~T087 (4 tasks parallel)

---

## Implementation Strategy

### MVP First (User Stories 1-4 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: US1 - 用户登录
4. Complete Phase 4: US2 - 设备管理
5. Complete Phase 5: US3 - 视频流查看
6. Complete Phase 6: US4 - AI 检测与预警
7. **STOP and VALIDATE**: 核心 AI 检测能力端到端验证
8. Deploy/demo if ready — 此时平台已具备核心价值

### Incremental Delivery

1. Setup + Foundational → Foundation ready
2. US1 → 登录可用
3. US2 → 设备管理可用
4. US3 → 视频流可看
5. US4 → AI 检测核心能力完成 (**MVP!**)
6. US5 + US6 + US7 + US10 → 家庭摄像头 + 模板配置 + 预警记录 + 管理后台
7. US8 + US9 → 飞行报告 + 模型管理
8. Notification + Polish → 通知渠道 + 质量完善

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- Backend tasks and desktop tasks within the same story can often be parallelized by different developers
