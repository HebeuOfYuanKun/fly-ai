# Client 重构设计：Flutter + TFLite 端侧 AI 推理

> 日期：2025-02-25
> 状态：已确认

## 1. 背景与动机

当前 Client 使用 Vue 3 + Electron（桌面端）+ Capacitor（移动端），AI 推理完全在后端执行（YOLO + ONNX Runtime），客户端仅展示视频流和接收 WebSocket 预警推送。

重构动机：

- **降低后端算力压力**：后端集中推理是性能瓶颈，将推理负载分散到终端设备
- **离线/弱网场景支持**：无人机/野外等场景网络不稳定，需要端侧独立完成检测
- **降低延迟**：视频流回传后端再推理再推送的链路太长，端侧实时检测可达毫秒级
- **技术栈统一**：Vue + Electron + Capacitor 维护成本高，Flutter 统一 iOS + Android

## 2. 方案选型

评估了三种方案，最终选择**方案一：Flutter + TFLite 统一推理**。

| 方案 | 描述 | 优势 | 劣势 |
|------|------|------|------|
| **方案一（选定）** | Flutter + `tflite_flutter`，两端统一用 TFLite 运行时 | 一套推理代码、维护成本最低、模型只转一次 | 后处理需 Dart 手写、iOS 硬件加速不如原生 CoreML |
| 方案二 | Flutter UI + Platform Channel 调原生推理引擎 | 各平台性能最优 | 维护两套推理代码（Kotlin + Swift），成本翻倍 |
| 方案三 | Flutter + Google ML Kit / MediaPipe | API 更高层、开箱即用 | 自定义 YOLO 模型灵活性不足 |

选择理由：核心诉求是统一技术栈和降低维护成本；TFLite 的 CoreML Delegate 已能在 iOS 获得不错的硬件加速；后处理瓶颈可通过 FFI 下沉到 C 层渐进优化。

## 3. 整体架构

### 3.1 架构总览

```
┌─────────────────────────────────────────────────┐
│                Flutter App (iOS/Android)          │
│                                                   │
│  ┌───────────┐  ┌──────────┐  ┌───────────────┐ │
│  │  UI 层     │  │ 状态管理  │  │  路由/导航     │ │
│  │ (Widgets)  │  │ (Riverpod)│  │  (GoRouter)   │ │
│  └─────┬─────┘  └────┬─────┘  └───────────────┘ │
│        │              │                           │
│  ┌─────┴──────────────┴──────────────────────┐   │
│  │           业务服务层 (Services)              │   │
│  │  设备管理 / 任务管理 / 预警记录               │   │
│  └───────────────────┬───────────────────────┘   │
│                      │                           │
│  ┌───────────────────┴───────────────────────┐   │
│  │           端侧推理引擎 (Core)               │   │
│  │  Camera 帧捕获 → TFLite 推理 → 后处理(NMS) │   │
│  │  模型管理(下载/缓存) / 预警判断 + 本地存储   │   │
│  └───────────────────────────────────────────┘   │
│                      │                           │
│  ┌───────────────────┴───────────────────────┐   │
│  │           数据同步层 (Sync)                 │   │
│  │  离线队列(SQLite) / REST API / WebSocket   │   │
│  └───────────────────────────────────────────┘   │
└─────────────────────────────────────────────────┘
                       │ 网络可用时同步
                       ▼
┌─────────────────────────────────────────────────┐
│              Backend (FastAPI) - 精简后           │
│  用户认证(JWT) / 数据存储(MySQL) / 模型版本管理    │
│  (MinIO 分发) / 预警归档 / 报告生成               │
└─────────────────────────────────────────────────┘
```

### 3.2 核心变化

| 维度 | 当前架构 | 重构后架构 |
|------|---------|-----------|
| 推理位置 | 后端 (ONNX Runtime) | 移动端 (TFLite) |
| 视频流处理 | 后端 OpenCV 拉帧 | 移动端 Camera 直接帧捕获 |
| 预警触发 | 后端检测 → WebSocket 推送 | 端侧检测 → 本地通知 + 异步上报 |
| 离线能力 | 无（完全依赖网络） | 完整离线检测 + 队列同步 |
| 后端职责 | 推理 + 流媒体 + 数据管理 | 仅数据管理 + 模型分发 |
| 流媒体服务器 | ZLMediaKit（核心依赖） | 不再需要 |

### 3.3 技术选型

| 组件 | 选型 | 理由 |
|------|------|------|
| UI 框架 | Flutter 3.x | 跨平台、性能好、生态成熟 |
| 状态管理 | Riverpod | 类型安全、支持异步 |
| 推理引擎 | tflite_flutter | 官方支持、CoreML/NNAPI Delegate |
| 摄像头 | camera 插件 | 官方维护、支持帧流 |
| 本地数据库 | SQLite (drift) | 离线存储、结构化查询 |
| 网络请求 | dio | 拦截器、重试 |
| 路由 | go_router | 声明式路由、深度链接 |

## 4. 模型转换与管理

### 4.1 模型转换链路

```
YOLO (.pt 权重)
    → Ultralytics export(format='tflite')
    → TFLite (.tflite)
        ├─ FP16 (精度略降，体积减半，推荐移动端)
        └─ INT8 量化 (精度有损，体积最小，推理最快)
```

- 建议使用 YOLOv8n/YOLOv8s 级别模型
- 输入尺寸降到 320 或 416，显著降低推理耗时
- INT8 量化需要校准数据集

### 4.2 模型管理体系（模型广场）

用户开启检测的链路：选择检测模板 → 模板绑定 AI 模型 → 检查本地是否已有该模型 → 有则直接加载 / 无则下载后加载。

**模型生命周期**：

```
用户上传模型
  ├─ 选择"私有" → 后端校验(Celery) → 校验通过 → 仅自己可见/使用
  └─ 选择"公开" → 后端校验(Celery) → 校验通过 → 待审核
                                                  → 管理后台审核
                                                    ├─ 通过 → 上架模型广场
                                                    └─ 拒绝 → 退回给用户
```

**模型广场功能**：

- 浏览公开模型（按类别/热度/评分排序）
- 查看模型详情（支持的目标类别、大小、精度指标）
- 下载到本地，可在自己的模板中使用
- 使用量统计（下载次数、使用次数）

### 4.3 AiModel 扩展字段

| 字段 | 类型 | 说明 |
|------|------|------|
| `visibility` | Integer | 0=私有, 1=公开 |
| `review_status` | Integer | 0=待审核, 1=审核通过, 2=审核拒绝 |
| `reviewed_by` | BigInteger | 审核人 |
| `review_message` | String | 审核意见 |
| `download_count` | Integer | 下载次数 |
| `tflite_file_path` | String | TFLite 格式文件路径 |
| `tflite_file_size` | BigInteger | TFLite 文件大小 |

### 4.4 DetectionTemplate 扩展

| 字段 | 类型 | 说明 |
|------|------|------|
| `model_id` | BigInteger | 关联的 AI 模型 ID |

### 4.5 模型格式自动转换

上传时支持 .pt / .onnx / .tflite 格式，后端 Celery 任务自动将非 TFLite 格式转换为 TFLite 并存储两份，同时校验模型可用性、提取 supported_labels。

### 4.6 端侧模型存储

```
App Sandbox/models/
├── manifest.json           # 已下载模型清单
├── {model_id_1}.tflite
├── {model_id_2}.tflite
└── {model_id_3}.tflite
```

下载时进行 MD5 校验完整性；仅保留使用中的模型 + 最近使用的 1 个历史版本。

## 5. 端侧推理管线

### 5.1 推理流程

```
Camera Stream (30fps)
  → 每 N 帧抽取 1 帧 (约 10fps 推理)
  → Isolate 中执行（避免阻塞 UI 线程）
    → 预处理: YUV→RGB / Resize / 归一化 / 构造 Tensor
    → TFLite Interpreter.run()
       Android: NNAPI Delegate / GPU Delegate
       iOS: CoreML Delegate / Metal Delegate
    → 后处理: 解码边界框 / 置信度过滤 / NMS / 类别映射
  → 检测结果 List<Detection>
    → UI 绘制检测框 (CustomPainter)
    → 预警判断引擎
       → 匹配模板目标类别
       → 触发本地通知
       → 截图保存 + 视频录制
       → 加入同步队列
```

### 5.2 性能预估（YOLOv8n + FP16 + 320×320）

| 设备 | 推理耗时 | 帧率 |
|------|---------|------|
| iPhone 13+ (CoreML Delegate) | ~15-25ms | 40-60fps |
| iPhone 11 (CoreML Delegate) | ~30-50ms | 20-30fps |
| 中端 Android (NNAPI) | ~30-60ms | 15-30fps |
| 低端 Android (CPU) | ~80-150ms | 7-12fps |

### 5.3 优化手段

- **Isolate 隔离**：推理在独立 Isolate 中运行，不阻塞 UI 线程
- **帧跳过策略**：根据设备性能动态调整抽帧比例
- **NMS 用 FFI 下沉**：Dart 层 NMS 成为瓶颈时，通过 `dart:ffi` 调用 C 实现

## 6. 预警视频录制

### 6.1 录制策略

端侧维护环形帧缓冲区（Ring Buffer），持续缓存最近 5 秒摄像头帧。

预警触发时：
1. 取出缓冲区中前 5 秒（预警前画面）
2. 继续录制 10 秒（预警后画面）
3. 合并为 15 秒视频片段
4. 编码为 H.264 MP4，保存到本地沙盒

防抖机制：
- 同一类别 30 秒内不重复录制
- 多目标同帧检测合并为一条记录

### 6.2 技术实现

| 环节 | 方案 | 说明 |
|------|------|------|
| 帧缓冲 | Dart `ListQueue` 环形缓冲 | Isolate 中维护最近 N 秒帧数据 |
| 视频编码 | Platform Channel + 原生编码器 | iOS: AVAssetWriter / Android: MediaCodec |
| 文件大小 | 720p + 中等码率 | 约 2-5MB / 15秒 |

## 7. 数据同步与离线策略

### 7.1 本地数据库（SQLite / drift）

核心表：
- `alert_records`：预警记录，含 `snapshot_path`、`video_clip_path`、`sync_status`、`sync_detail`（截图/视频独立同步状态）
- `detection_templates`：检测模板（从后端同步的配置）
- `devices`：设备列表缓存
- `model_manifest`：模型版本记录
- `sync_queue`：通用同步队列（action / payload / retry_count / status）

### 7.2 同步策略

触发条件：网络状态变化（离线→在线）/ 定时轮询（在线时每 30s）/ 新预警产生时 / App 启动时。

重试策略：指数退避 5s → 15s → 45s → 2min → 5min，最大重试 10 次，超限标记 failed 待人工处理。

### 7.3 截图与视频分离上传

截图和视频独立同步，避免因视频上传失败卡住整条预警记录：

- 截图优先上传（体积小 ~100-300KB，priority: HIGH）
- 视频后续上传（体积大 ~2-5MB，priority: NORMAL）
  - 支持断点续传（MinIO multipart upload）
  - 可配置仅 WiFi 下上传视频

### 7.4 存储空间管理

| 类型 | 单个大小 | 清理规则 |
|------|---------|---------|
| 截图 | ~100-300KB | 同步成功后 24 小时删除 |
| 视频片段 | ~2-5MB | 同步成功后 6 小时删除 |
| 未同步文件 | - | 保留直到同步完成 |
| 总空间上限 | 1GB | 超出后优先清理已同步视频 → 已同步截图 → 告警提示 |

## 8. 后端 API 调整

### 保留

| 端点 | 说明 |
|------|------|
| `POST /auth/login` | 用户认证 |
| `GET /devices` | 设备列表 |
| `GET /templates` | 检测模板配置 |
| `GET /alerts` | 预警记录查询 |
| `GET /missions` | 任务管理 |
| `GET /reports` | 报告查看 |

### 新增

| 端点 | 说明 |
|------|------|
| `GET /models/marketplace` | 模型广场列表 |
| `GET /models/{id}/download` | 获取 TFLite 下载链接 |
| `POST /models/upload` | 上传模型（支持 visibility） |
| `POST /models/{id}/review` | 管理员审核公开模型 |
| `GET /models/my` | 我上传的模型列表 |
| `POST /alerts/batch` | 批量上报预警记录 |
| `PUT /upload/snapshot` | 上传预警截图 |
| `PUT /upload/video-clip` | 上传预警视频（支持 multipart） |
| `POST /upload/init-multipart` | 初始化断点续传 |
| `PUT /upload/complete-multipart` | 完成断点续传 |

### 移除

| 端点 | 说明 |
|------|------|
| `POST /streams/start\|stop` | 不再需要后端拉流 |
| `POST /detection/start\|stop` | 不再需要后端推理 |
| `WS /detection/ws/alerts` | 不再需要 WebSocket 推送 |
| ZLMediaKit 整体依赖 | 不再需要流媒体服务器 |

## 9. 优缺点总结

### 优点

| 优点 | 说明 |
|------|------|
| 完全离线检测 | 弱网场景下端侧独立完成推理和预警 |
| 极低延迟 | 检测延迟从秒级降到毫秒级（15-60ms） |
| 后端大幅减负 | 从"计算中心"变为"数据中心"，降低服务器成本 |
| 移除流媒体依赖 | 不再需要 ZLMediaKit |
| 技术栈统一 | Flutter 一套代码覆盖 iOS + Android |
| 原生体验 | Flutter 渲染性能优于 Capacitor WebView |
| 模型生态 | 模型广场形成社区效应 |
| 隐私性 | 视频数据不离开设备 |
| 弹性扩展 | 用户量增长不线性增加后端负载 |

### 困难点与风险

| 困难点 | 等级 | 说明 | 缓解措施 |
|--------|------|------|---------|
| 模型精度损失 | 高 | TFLite 量化后精度下降，尤其小目标 | 对比 mAP，精度不达标用 FP16 |
| YOLO 后处理复杂 | 高 | NMS/锚框解码需 Dart 手写 | 封装统一模块，预留 FFI 下沉 |
| 设备碎片化 | 高 | Android 设备能力参差不齐 | 启动 benchmark 自动分档 |
| 视频录制内存压力 | 中 | 帧缓冲 + 推理同时运行 | 压缩格式存储，限制缓冲时长 |
| TFLite Flutter 插件成熟度 | 中 | 非官方 Google 维护 | 必要时 Platform Channel 调原生 SDK |
| 模型文件体积 | 中 | 弱网下载 10-50MB 体验差 | 断点续传，内置默认小模型 |
| 视频编码性能 | 中 | 帧编码为 MP4 是 CPU 密集操作 | 使用原生编码器 |
| 全量 UI 重写 | 中 | 所有 Vue 页面需用 Flutter 重写 | 分阶段迁移 |
| 团队学习成本 | 中 | Vue/JS → Dart/Flutter | Flutter 学习曲线相对平缓 |
| iOS 审核风险 | 低 | App 内下载模型文件 | TFLite 模型是数据文件非可执行代码 |

## 10. 迁移路线

### Phase 0 - 模型验证（2 周）

- YOLO → TFLite 转换验证
- 精度对比测试（mAP 对比）
- 端侧推理原型（Flutter Demo）
- 后处理算法 NMS 验证
- 各机型性能摸底测试

**通过标准**：TFLite 模型 mAP 下降不超过 5%，主流机型推理延迟 < 100ms。

### Phase 1 - 核心功能（6-8 周）

- Flutter 项目骨架搭建
- 登录认证模块（JWT + 微信）
- 摄像头 + TFLite 实时推理管线
- 检测模板选择 + 模型加载
- 预警检测 + 截图 + 视频录制
- 本地存储（SQLite/drift）
- 离线队列 + 在线同步引擎
- 预警记录列表/详情页

**通过标准**：断网状态下完成检测 → 预警 → 截图/视频 → 本地存储 → 恢复网络后同步成功。

### Phase 2 - 完整功能（4-6 周）

- 模型广场 UI（浏览/下载/上传）
- 飞行任务模块
- 报告模块
- 通知设置模块
- 管理后台审核功能对接
- 数据同步完善（断点续传/冲突处理）
- 后端 API 精简（移除推理相关接口）
- 设备管理模块

**通过标准**：Flutter 版本功能与当前 Vue 版本完全对齐。

### Phase 3 - 上线优化（2-4 周）

- 性能调优 Benchmark + 各机型适配
- 离线压力测试
- 存储清理策略验证
- App Store / Play Store 提审准备
- 灰度发布 + 监控

### 并行保留

- Admin 管理后台（Vue 3 独立项目）继续使用，新增模型审核页面
- 后端 FastAPI 保留并精简
- MySQL / Redis / MinIO 基础设施不变
