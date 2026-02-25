# Technical Research: 无人机 AI 智能管控平台

**Date**: 2026-02-24
**Branch**: `001-drone-ai-platform`

## 1. 后端统一 Python 技术栈

**Decision**: Python 3.11 + FastAPI + SQLAlchemy（业务逻辑和 AI 检测合一）

**Rationale**:
- 统一语言消除 Java ↔ Python 跨语言通信的复杂度（无需维护两套序列化、两套部署、两套日志体系）
- Python 是 AI/CV 领域的事实标准，YOLO、OpenCV、PyTorch 等核心库原生支持
- FastAPI 性能优秀（基于 Starlette/uvicorn，异步 IO），满足 API P95 ≤200ms 目标
- SQLAlchemy 2.0 提供类型安全的 ORM 查询，等价于 MyBatis Plus 的 Lambda 写法
- AI 检测模块与业务模块同进程通信，避免网络延迟和序列化开销
- Pydantic v2 提供严格的数据校验和自动 API 文档生成

**Alternatives considered**:
- Java Spring Boot (业务) + Python (AI): 两套技术栈维护成本高，跨语言 RPC 引入额外延迟和复杂度
- Go + Python: Go 性能更高但 ORM 生态不如 Python，且团队仍需维护两种语言
- Node.js + Python: 类似问题，且 Node.js ORM 成熟度不及 SQLAlchemy

## 2. 用户端框架选型

**Decision**: Electron (PC 桌面) + Capacitor (Android/iOS App) + Vue 3，共享渲染代码

**Rationale**:
- 一套 Vue 3 代码同时服务桌面端和移动端，最大化代码复用
- **Electron** (PC 桌面端): 构建 Windows/macOS/Linux 桌面应用，提供系统托盘、本地通知、IPC 等原生能力
- **Capacitor** (移动端): 将同一套 Vue 3 Web 代码打包为 Android/iOS 原生 App，提供推送通知、相机访问、本地存储等移动端原生能力
- 内置 Chromium/WebView 引擎，WebRTC 视频播放在两端均原生支持
- Vue 3 + Composition API 开发效率高，Vite 构建速度极快
- 平台差异通过 `platform/desktop.ts` 和 `platform/mobile.ts` 适配层抹平，组件层代码完全共享
- Capacitor 插件生态丰富：@capacitor/push-notifications (移动推送)、@capacitor/filesystem (本地存储)、@capacitor/camera (截图)

**架构示意**:
```
client/src/          ← Vue 3 共享代码 (views, components, store, api)
    ├── platform/desktop.ts   ← Electron IPC 适配
    └── platform/mobile.ts    ← Capacitor Plugin 适配

Electron 打包 → Windows/macOS/Linux 桌面安装包
Capacitor 打包 → Android APK / iOS IPA
```

**Alternatives considered**:
- uni-app (Vue 3): 天然支持 Android/iOS/H5，但桌面端体验不如 Electron 原生，视频流组件受限
- Flutter: 支持全平台但 Dart 语言学习成本高，无法与 Vue 3 Web 生态复用
- React Native: 移动端成熟但桌面端需额外方案，且无法与 Vue 3 复用
- 仅 Electron: 不支持移动端原生 App，用户需要真正的 App 安装体验

## 3. 流媒体服务器

**Decision**: ZLMediaKit（保持不变）

**Rationale**:
- C++ 开发，高性能低延迟，单机支持数千路并发
- 原生支持 GB/T 28181 协议（SIP 信令 + RTP 流媒体），满足国标设备接入需求
- 支持 RTSP/RTMP/HTTP-FLV/HLS/WebRTC 多协议转换
- 支持 H.264/H.265 编解码透传和转码
- WebRTC 推拉流支持亚秒级延迟（~200-500ms）
- 提供 RESTful API 便于与 Python 后端集成
- Docker 一键部署，运维简单

## 4. 低延迟视频传输协议策略

**Decision**: WebRTC 优先 → WebSocket-FLV 降级 → HLS 兜底

**Protocol matrix**:

| 场景 | 推流协议 | 播放协议 | 预期延迟 |
|------|---------|---------|---------|
| 无人机实时监控 | RTMP/RTSP | WebRTC | 200-500ms |
| 家庭摄像头 | RTSP/ONVIF | WebRTC | 200-500ms |
| 国标设备 | GB/T 28181 (RTP) | WebRTC | 300-800ms |
| 拉流地址 | RTSP/RTMP/HTTP-FLV | WebRTC | 200-500ms |
| 弱网降级 | 同上 | WebSocket-FLV | 1-2s |
| 录像回放 | N/A | HLS/HTTP-FLV | N/A |

**Electron 端播放**:
- WebRTC: Electron 内置 Chromium 原生支持，零额外依赖
- HTTP-FLV: 使用 flv.js 在 Electron 中播放
- HLS: 使用 hls.js 作为兜底方案

## 5. AI 检测架构（统一后端）

**Decision**: FastAPI 内嵌 YOLO 推理引擎，同进程调用

**Rationale**:
- 后端统一 Python 后，AI 检测模块直接作为后端的子模块存在
- YOLO 推理引擎通过 ONNX Runtime 加载模型，支持 CPU/GPU
- 视频帧处理流水线在后端进程内完成，无需跨服务网络通信
- 通过 Python `asyncio` + 线程池隔离推理计算，不阻塞 API 请求

**AI 处理流水线**:
```
视频流 (ZLMediaKit RTSP 输出)
    ↓
Python 后端拉取帧 (OpenCV VideoCapture)
    ↓
YOLO 推理 (ONNX Runtime, 线程池异步)
    ↓
帧标注渲染 (OpenCV: 绿色/红色框 + 类别 + 置信度 + 时间戳)
    ↓
推回 ZLMediaKit (RTMP/RTSP) → Electron 客户端 WebRTC 播放
    ↓ (预警目标检出时)
生成预警事件 → WebSocket 推送至客户端 → 本地存储 → 上传服务端 → 多渠道通知
```

**标注规则**:
- 识别目标: 绿色 (RGB: 0, 255, 0) 矩形框，显示 `{类别名} {置信度%}`
- 预警目标: 红色 (RGB: 255, 0, 0) 矩形框，显示 `⚠ {类别名} {置信度%}`
- 时间戳: 画面左上角，白色文字黑色背景，格式 `yyyy-MM-dd HH:mm:ss`

## 6. 预警通知架构

**Decision**: Electron 本地生成 + 服务端多渠道分发

**通知流水线**:
```
AI 检测 → 预警事件 → WebSocket 推送至 Electron 客户端
                                    ↓
                        Electron 本地通知 (系统通知 API)
                        + SQLite 本地持久化存储
                                    ↓ (上线后)
                        上传至 Python 后端
                                    ↓
                        Celery 异步任务队列 (Redis broker)
                        ↓         ↓        ↓
                  微信通知   短信通知   邮件通知
                (按用户配置选择性发送)
```

**Electron 本地存储**:
- 使用 electron-store 或 SQLite (better-sqlite3) 持久化预警数据
- 应用启动时自动检查未同步的预警记录并上传
- 上传成功后标记为已同步

## 7. 认证方案

**Decision**: JWT + OAuth2 (微信) + 短信验证码

**Rationale**:
- JWT: 无状态 Token，FastAPI 内置 OAuth2PasswordBearer 支持
- Redis 存储 Token 黑名单，支持主动失效
- 微信登录: OAuth2 授权码模式，Electron 端通过内嵌 WebView 完成授权
- 手机号登录: 短信验证码（阿里云 SMS），验证码存入 Redis 设置 5 分钟过期
- 邮箱登录: 密码使用 bcrypt / passlib 加密存储
- 三种方式通过 `user_auth` 关联表绑定同一用户

## 8. 模型文件管理与校验

**Decision**: MinIO 对象存储 + Python 服务端校验

**Rationale**:
- 模型文件（.onnx/.pt/.engine）存储在 MinIO 对象存储中
- 上传流程：客户端上传 → FastAPI 流式接收 → 转存 MinIO → 后台任务校验
- 服务端校验（Celery 后台任务）：文件完整性（MD5）、格式兼容性（尝试加载模型）、输入输出维度检查
- 统一 Python 后，校验逻辑直接使用 ONNX Runtime / PyTorch 加载验证，无需跨服务调用

## 9. 数据库与缓存策略

**Decision**: MySQL 8.0 + Redis 7.0 + SQLAlchemy 2.0

**Rationale**:
- MySQL: 业务数据主存储，InnoDB 引擎，UTF8MB4 字符集
- SQLAlchemy 2.0: 类型安全 ORM，支持异步查询 (asyncio + aiomysql)
- Alembic: 数据库迁移工具，版本化管理表结构变更
- Redis: 会话缓存（JWT Token 黑名单）、短信验证码、热点数据缓存
- Celery + Redis: 异步任务队列（通知推送、模型校验、报告生成）
- 索引策略：预警记录表按 `(device_id, alert_time)` 联合索引，支持 10 万级筛选 ≤2 秒

## 10. 家庭摄像头接入方案

**Decision**: ONVIF 发现 + RTSP 拉流 + GB/T 28181 注册

**Rationale**:
- 家庭摄像头主流协议为 RTSP（海康/大华/萤石等），通过 ONVIF 协议自动发现
- 用户手动输入摄像头的 RTSP 地址或 GB/T 28181 设备编号
- ZLMediaKit 拉取摄像头视频流，Python 后端从 ZLMediaKit 获取帧进行 AI 检测
- 与无人机共享同一套 AI 检测和预警机制
- 设备表通过 `device_type` 字段区分无人机和摄像头
