# Flutter + TFLite Phase 2: 完整功能 — 实施计划

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** 将 Flutter 版本功能与当前 Vue 版本完全对齐，包含模型广场、飞行任务、报告、通知、设备管理模块，并完善后端 API。

**Architecture:** 延续 Phase 1 架构（Riverpod + GoRouter + drift + dio），新增 feature 模块采用相同分层模式（data/presentation）。后端新增模型广场、审核 API，移除推理相关接口。

**Tech Stack:** Flutter 3.x, Dart, Riverpod, drift, dio, GoRouter (客户端); FastAPI, SQLAlchemy, Celery (后端)

**Depends on:** Phase 1 完成（45 tests passing, 0 issues）

---

## Task 15: 后端 — AiModel 表扩展 + 模型广场 API

**Files:**
- Modify: `backend/app/ai_model/models.py`
- Modify: `backend/app/ai_model/schemas.py`
- Modify: `backend/app/ai_model/router.py`
- Modify: `backend/app/ai_model/service.py`
- Create: `backend/alembic/versions/xxxx_add_model_marketplace_fields.py`

**Step 1: 扩展 AiModel 表**

在 `AiModel` 模型中新增字段：

```python
visibility: Mapped[int] = mapped_column(Integer, default=0, comment="0=私有, 1=公开")
review_status: Mapped[int] = mapped_column(Integer, default=0, comment="0=待审核, 1=通过, 2=拒绝")
reviewed_by: Mapped[int | None] = mapped_column(BigInteger, nullable=True)
review_message: Mapped[str | None] = mapped_column(String(500), nullable=True)
download_count: Mapped[int] = mapped_column(Integer, default=0)
tflite_file_path: Mapped[str | None] = mapped_column(String(500), nullable=True)
tflite_file_size: Mapped[int | None] = mapped_column(BigInteger, nullable=True)
```

**Step 2: 扩展 DetectionTemplate 表**

在 `DetectionTemplate` 模型中新增：

```python
model_id: Mapped[int | None] = mapped_column(BigInteger, nullable=True)
```

**Step 3: 生成 Alembic 迁移**

```bash
cd backend
alembic revision --autogenerate -m "add model marketplace and template model_id fields"
alembic upgrade head
```

**Step 4: 新增 API 端点**

```python
# GET /models/marketplace — 模型广场列表（公开+审核通过）
# GET /models/my — 我上传的模型
# POST /models/{id}/review — 管理员审核
# GET /models/{id}/download — 获取 TFLite 下载链接
```

**Step 5: 新增 Schemas**

```python
class MarketplaceListResponse(BaseModel):
    id: str
    name: str
    version: str
    description: str | None
    supported_labels: dict | None
    file_size: int
    tflite_file_size: int | None
    download_count: int
    uploaded_by: str
    created_at: datetime

class ModelReviewRequest(BaseModel):
    review_status: int = Field(..., ge=1, le=2)
    review_message: str | None = Field(None, max_length=500)
```

**Step 6: 编写测试**

```bash
pytest tests/unit/test_ai_model.py -v
```

**Step 7: Commit**

```bash
git commit -m "feat: extend AiModel with marketplace fields and add marketplace API endpoints"
```

---

## Task 16: 后端 — 预警批量上报 + 文件上传 API

**Files:**
- Modify: `backend/app/alert/router.py`
- Modify: `backend/app/alert/schemas.py`
- Modify: `backend/app/alert/service.py`

**Step 1: 新增批量上报 API**

```python
# POST /alerts/batch — 批量上报预警记录
class AlertBatchRequest(BaseModel):
    alerts: list[AlertCreateRequest]

@router.post("/batch")
async def batch_create_alerts(request: AlertBatchRequest, ...):
    # 批量插入，返回成功/失败数量
```

**Step 2: 新增文件上传 API**

```python
# PUT /upload/snapshot — 上传预警截图
# PUT /upload/video-clip — 上传预警视频（支持大文件）
@router.put("/upload/snapshot")
async def upload_snapshot(alert_id: int, file: UploadFile, ...):
    # 上传到 MinIO，更新 alert_record.snapshot_url

@router.put("/upload/video-clip")
async def upload_video_clip(alert_id: int, file: UploadFile, ...):
    # 上传到 MinIO，更新 alert_record.video_clip_url
```

**Step 3: Commit**

```bash
git commit -m "feat: add batch alert upload and file upload API endpoints"
```

---

## Task 17: 后端 — 移除推理相关代码

**Files:**
- Delete: `backend/app/detection/yolo_engine.py`
- Delete: `backend/app/detection/stream_processor.py`
- Delete: `backend/app/detection/model_manager.py`
- Modify: `backend/app/detection/router.py` — 移除 start/stop/ws 端点
- Modify: `backend/app/stream/router.py` — 移除或标记弃用
- Modify: `docker-compose.yml` — 移除 ZLMediaKit 服务（可选，保留注释）

**Step 1: 移除推理引擎相关文件**

删除后端推理代码，保留 detection 模块目录（未来可能用于其他用途）。

**Step 2: 清理路由**

从 detection router 中移除：
- `POST /detection/start`
- `POST /detection/stop`
- `GET /detection/status/{session_id}`
- `WS /detection/ws/alerts`

**Step 3: 清理依赖（可选）**

从 requirements.txt 中移除不再需要的包（推理完全在端侧）：
- `ultralytics` (保留，用于模型转换 Celery 任务)
- `opencv-python-headless` (如果仅用于推理则移除)

**Step 4: Commit**

```bash
git commit -m "refactor: remove backend inference code, detection now runs on-device"
```

---

## Task 18: Flutter — 设备管理模块

**Files:**
- Create: `client_flutter/lib/features/device/data/device_repository.dart`
- Create: `client_flutter/lib/features/device/presentation/device_list_page.dart`
- Create: `client_flutter/lib/features/device/presentation/device_detail_page.dart`
- Modify: `client_flutter/lib/core/router/app_router.dart`

**Step 1: DeviceRepository**

```dart
class DeviceRepository {
  final ApiClient _apiClient;
  final AppDatabase _db;

  Future<List<Device>> getDevices() async {
    // 优先从后端拉取，缓存到本地
    // 离线时从本地读取
  }
}
```

**Step 2: DeviceListPage**

- 卡片列表展示设备（名称、类型图标、在线状态指示灯）
- 设备类型区分：无人机(Icons.flight) / 摄像头(Icons.videocam)
- 下拉刷新

**Step 3: DeviceDetailPage**

- 设备详情：名称、类型、状态、创建时间
- "开始检测" 按钮（导航到检测页面）

**Step 4: 注册路由**

```dart
GoRoute(path: '/devices', builder: (_, __) => const DeviceListPage()),
GoRoute(path: '/devices/:id', builder: (_, state) => DeviceDetailPage(id: state.pathParameters['id']!)),
```

**Step 5: Commit**

```bash
git commit -m "feat: implement device management module"
```

---

## Task 19: Flutter — 模型广场模块

**Files:**
- Create: `client_flutter/lib/features/model_marketplace/data/model_repository.dart`
- Create: `client_flutter/lib/features/model_marketplace/presentation/marketplace_page.dart`
- Create: `client_flutter/lib/features/model_marketplace/presentation/model_detail_page.dart`
- Create: `client_flutter/lib/features/model_marketplace/presentation/model_upload_page.dart`
- Create: `client_flutter/lib/features/model_marketplace/presentation/my_models_page.dart`

**Step 1: ModelRepository**

```dart
class ModelRepository {
  final ApiClient _apiClient;
  final ModelManager _modelManager;

  Future<List<MarketplaceModel>> getMarketplace({int page, String? category});
  Future<List<MyModel>> getMyModels();
  Future<void> downloadModel(int modelId, String downloadUrl, String md5);
  Future<void> uploadModel(String filePath, String name, String version, int visibility);
}
```

**Step 2: MarketplacePage**

- 网格/列表切换展示公开模型
- 搜索/筛选（按类别、排序）
- 每个模型卡片：名称、版本、大小、下载次数、支持标签 Chips
- 点击进入详情 → 下载

**Step 3: ModelDetailPage**

- 模型详情：名称、版本、描述、大小、支持的标签列表
- 下载按钮 + 下载进度条
- 已下载状态显示

**Step 4: ModelUploadPage**

- 文件选择器（.tflite / .pt / .onnx）
- 名称、版本、描述输入
- 公开/私有选择（Switch）
- 上传进度

**Step 5: MyModelsPage**

- 我上传的模型列表
- 状态显示（待校验/活跃/归档/校验失败）
- 公开模型显示审核状态

**Step 6: Commit**

```bash
git commit -m "feat: implement model marketplace with browse, download, and upload"
```

---

## Task 20: Flutter — 检测模板管理（绑定模型）

**Files:**
- Create: `client_flutter/lib/features/template/data/template_repository.dart`
- Create: `client_flutter/lib/features/template/presentation/template_list_page.dart`
- Create: `client_flutter/lib/features/template/presentation/template_edit_page.dart`
- Modify: `client_flutter/lib/features/detection/presentation/detection_page.dart`

**Step 1: TemplateRepository**

```dart
class TemplateRepository {
  final ApiClient _apiClient;
  final AppDatabase _db;

  Future<List<DetectionTemplate>> getTemplates();
  Future<void> syncTemplates(); // 从后端同步到本地
}
```

**Step 2: TemplateListPage**

- 列表展示模板（名称、描述、绑定模型名称、状态）
- 创建/编辑入口

**Step 3: TemplateEditPage**

- 编辑模板名称、描述
- 选择关联模型（从已下载模型列表选）
- 配置识别目标和预警规则

**Step 4: 完善 DetectionPage**

- 开始检测前：选择检测模板
- 检查模板绑定的模型是否已下载
- 未下载则提示并跳转到模型详情下载
- 已下载则加载模型开始检测

**Step 5: Commit**

```bash
git commit -m "feat: implement detection template management with model binding"
```

---

## Task 21: Flutter — 飞行任务模块

**Files:**
- Create: `client_flutter/lib/features/mission/data/mission_repository.dart`
- Create: `client_flutter/lib/features/mission/presentation/mission_list_page.dart`
- Create: `client_flutter/lib/features/mission/presentation/mission_detail_page.dart`

**Step 1: MissionRepository**

```dart
class MissionRepository {
  final ApiClient _apiClient;

  Future<List<Mission>> getMissions({int page});
  Future<Mission> getMissionDetail(int id);
}
```

**Step 2: MissionListPage**

- 列表展示任务（名称、状态、创建时间）
- 状态颜色标识

**Step 3: MissionDetailPage**

- 任务详情
- 关联的预警记录

**Step 4: Commit**

```bash
git commit -m "feat: implement flight mission module"
```

---

## Task 22: Flutter — 报告模块 + 通知设置

**Files:**
- Create: `client_flutter/lib/features/report/data/report_repository.dart`
- Create: `client_flutter/lib/features/report/presentation/report_list_page.dart`
- Create: `client_flutter/lib/features/settings/presentation/settings_page.dart`
- Create: `client_flutter/lib/features/settings/presentation/notification_settings_page.dart`

**Step 1: 报告模块**

- ReportRepository: 从后端获取报告列表和详情
- ReportListPage: 列表展示报告

**Step 2: 设置页面**

- SettingsPage: 通知设置、存储管理、关于
- NotificationSettingsPage: 预警通知开关、通知级别筛选

**Step 3: Commit**

```bash
git commit -m "feat: implement report module and notification settings"
```

---

## Task 23: Flutter — 同步完善（断点续传 + 存储清理）

**Files:**
- Modify: `client_flutter/lib/sync/sync_engine.dart`
- Create: `client_flutter/lib/sync/storage_cleaner.dart`
- Create: `client_flutter/test/sync/storage_cleaner_test.dart`

**Step 1: 断点续传（视频上传）**

完善 SyncEngine 中的 `_uploadVideo` 方法：
- 使用 Dio 的分块上传
- 记录已上传字节数到 SyncQueue payload
- 失败后从断点恢复

**Step 2: StorageCleaner**

```dart
class StorageCleaner {
  static const maxStorageMB = 1024;

  Future<void> cleanSyncedFiles();
  Future<int> getStorageUsageMB();
  Future<void> cleanIfOverLimit();
}
```

清理规则：
- 已同步截图 24 小时后删除
- 已同步视频 6 小时后删除
- 超过 1GB 上限时优先清理已同步视频 → 截图 → 告警

**Step 3: Tests**

```dart
test('已同步文件超过时限应被标记为可清理', () { ... });
test('未同步文件不应被清理', () { ... });
test('超过存储上限时按优先级清理', () { ... });
```

**Step 4: Commit**

```bash
git commit -m "feat: add resumable upload and storage cleanup with tests"
```

---

## Task 24: Flutter — 路由整合 + 导航完善

**Files:**
- Modify: `client_flutter/lib/core/router/app_router.dart`
- Modify: `client_flutter/lib/features/home/presentation/home_page.dart`

**Step 1: 完善路由**

注册所有新页面路由：devices, marketplace, templates, missions, reports, settings

**Step 2: 完善 HomePage**

- BottomNavigationBar 或 NavigationRail
- Tab: 首页概览 / 设备 / 预警 / 我的
- 首页概览：最近预警摘要、活跃检测状态、快捷操作入口

**Step 3: Commit**

```bash
git commit -m "feat: integrate all routes and finalize home page navigation"
```

---

## Phase 2 验收检查清单

- [ ] `flutter analyze` 0 issues
- [ ] 所有单元测试通过
- [ ] 后端 API 迁移：新增模型广场/批量上报/文件上传 API
- [ ] 后端清理：推理相关代码已移除
- [ ] 设备管理模块完整
- [ ] 模型广场：浏览/下载/上传/审核流程通
- [ ] 检测模板绑定模型
- [ ] 飞行任务 + 报告模块
- [ ] 同步完善：断点续传 + 存储清理
- [ ] 导航整合：所有页面可达
