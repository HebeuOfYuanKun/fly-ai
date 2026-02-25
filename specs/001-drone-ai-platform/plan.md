# Implementation Plan: 无人机 AI 智能管控平台

**Branch**: `001-drone-ai-platform` | **Date**: 2026-02-24 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-drone-ai-platform/spec.md`

## Summary

构建一个前后端分离的无人机 AI 智能管控平台。后端统一使用 Python 技术栈（业务服务 + AI 检测服务合一），消除跨语言通信开销。用户端使用 Electron + Vue 3 开发 PC 桌面客户端，同时通过 Capacitor 将同一套 Vue 3 代码打包为 Android/iOS 原生 App，实现三端统一体验。管理端为独立的 Vue 3 Web 页面，仅在 PC 浏览器使用。流媒体服务使用 ZLMediaKit 处理多协议视频流（GB/T 28181、RTSP、WebRTC）。核心能力是将多种视频源接入 YOLO 检测服务，识别目标绿色框、预警目标红色框，预警通知本地生成后上传服务端通过多渠道推送。

## Technical Context

**Language/Version**: Python 3.11 (后端统一) / TypeScript (前端 Electron + Capacitor + Vue 3)
**Primary Dependencies**: FastAPI, SQLAlchemy, Ultralytics YOLOv8, ONNX Runtime, OpenCV, Electron, Capacitor, Vue 3, Element Plus, ZLMediaKit
**Storage**: MySQL 8.0 (业务数据), Redis 7.0 (缓存/会话), MinIO (视频/图片/模型文件对象存储)
**Testing**: pytest + pytest-asyncio (后端), Vitest (前端), Playwright (E2E)
**Target Platform**: Linux 服务器 (后端), Windows/macOS/Linux (Electron 桌面端), Android 8.0+ / iOS 13+ (Capacitor App)
**Project Type**: 多端应用 + Web 服务 + 流媒体服务 + 管理后台 (desktop-app + mobile-app + web-service + media-server + admin-web)
**Performance Goals**: API P95 ≤200ms, 视频首帧 ≤3s, 预警生成 ≤2s, 10 并发用户无卡顿
**Constraints**: 视频低延迟优先 (WebRTC/WebSocket-FLV), 离线预警本地存储, 模型文件服务端校验
**Scale/Scope**: 10 并发用户, 10 万预警记录, 支持 GB/T 28181 + RTSP/RTMP/WebRTC 协议

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 宪法原则 | 检查项 | 状态 | 说明 |
|----------|--------|------|------|
| I. 代码质量 | ORM 类型安全查询 | ✅ 通过 | SQLAlchemy 使用 Column 对象而非字符串，等价于 Lambda 写法 |
| I. 代码质量 | 禁止 SELECT * | ✅ 通过 | SQLAlchemy `query.with_entities()` 明确列出字段 |
| I. 代码质量 | 雪花算法主键 | ✅ 通过 | Python snowflake-id 库生成 BIGINT 主键 |
| I. 代码质量 | 时间 API | ✅ 通过 | Python `datetime` + `pendulum`，禁止字符串拼接时间 |
| I. 代码质量 | 中文文档注释 | ✅ 通过 | 所有公开函数包含中文 docstring |
| II. 测试标准 | 单元覆盖 ≥80% | ✅ 通过 | pytest-cov 配置最低阈值 |
| II. 测试标准 | API 契约测试 | ✅ 通过 | 使用 httpx + pytest 为每个端点编写契约测试 |
| II. 测试标准 | Given-When-Then | ✅ 通过 | pytest-bdd 或注释标注 GWT 格式 |
| III. UX 一致性 | 统一响应格式 | ✅ 通过 | Pydantic BaseModel 封装 `{"code", "message", "data"}` |
| III. UX 一致性 | 统一分页结构 | ✅ 通过 | `{"records", "total", "page", "size"}` |
| III. UX 一致性 | ISO 8601 时间 | ✅ 通过 | FastAPI 全局 JSON 序列化配置 |
| III. UX 一致性 | 统一错误码 | ✅ 通过 | 按业务域分段定义 Enum |
| IV. 性能要求 | API ≤200ms P95 | ✅ 通过 | 索引策略 + Redis 缓存 + async IO |
| IV. 性能要求 | 强制分页 ≤200 | ✅ 通过 | 全局分页中间件，max_size=200 |
| IV. 性能要求 | 批量写入 | ✅ 通过 | SQLAlchemy `bulk_save_objects` / `bulk_insert_mappings` |
| IV. 性能要求 | 流式文件处理 | ✅ 通过 | FastAPI `StreamingResponse` + `UploadFile` 流式处理 |

**结果**: 全部通过，无违反项。

## Project Structure

### Documentation (this feature)

```text
specs/001-drone-ai-platform/
├── plan.md              # 本文件
├── research.md          # Phase 0: 技术研究
├── data-model.md        # Phase 1: 数据模型
├── quickstart.md        # Phase 1: 快速启动指南
├── contracts/           # Phase 1: API 契约
│   ├── auth.md          # 认证模块 API
│   ├── device.md        # 设备管理 API (无人机 + 摄像头)
│   ├── stream.md        # 视频流 API
│   ├── detection.md     # AI 检测 API
│   ├── alert.md         # 预警管理 API
│   ├── template.md      # 检测模板 API
│   ├── report.md        # 飞行报告 API
│   ├── model.md         # AI 模型管理 API
│   └── notification.md  # 通知配置 API
└── tasks.md             # Phase 2: 任务分解 (/speckit.tasks)
```

### Source Code (repository root)

```text
fly-ai/
├── backend/                              # Python 后端服务 (业务 + AI 检测统一)
│   ├── app/
│   │   ├── main.py                       # FastAPI 入口
│   │   ├── core/                         # 核心配置
│   │   │   ├── config.py                 # 应用配置 (Pydantic Settings)
│   │   │   ├── database.py               # SQLAlchemy 引擎 & 会话
│   │   │   ├── redis.py                  # Redis 连接池
│   │   │   ├── minio_client.py           # MinIO 客户端
│   │   │   ├── security.py               # JWT 认证
│   │   │   └── snowflake.py              # 雪花 ID 生成器
│   │   ├── common/                       # 公共模块
│   │   │   ├── response.py               # 统一响应封装 (Result)
│   │   │   ├── exceptions.py             # 全局异常处理
│   │   │   ├── error_codes.py            # 错误码定义 (按业务域分段)
│   │   │   ├── pagination.py             # 统一分页
│   │   │   └── deps.py                   # FastAPI 依赖注入
│   │   ├── auth/                         # 认证模块
│   │   │   ├── router.py                 # API 路由
│   │   │   ├── service.py                # 业务逻辑
│   │   │   ├── models.py                 # SQLAlchemy 模型
│   │   │   └── schemas.py                # Pydantic 请求/响应模型
│   │   ├── device/                       # 设备管理模块
│   │   │   ├── router.py
│   │   │   ├── service.py
│   │   │   ├── models.py
│   │   │   └── schemas.py
│   │   ├── detection/                    # AI 检测模块
│   │   │   ├── router.py
│   │   │   ├── service.py
│   │   │   ├── yolo_engine.py            # YOLO 模型推理引擎
│   │   │   ├── frame_processor.py        # 帧处理与标注 (绿色/红色框 + 时间戳)
│   │   │   ├── model_manager.py          # 模型版本热加载
│   │   │   └── stream_processor.py       # 视频流拉取与处理
│   │   ├── alert/                        # 预警管理模块
│   │   │   ├── router.py
│   │   │   ├── service.py
│   │   │   ├── models.py
│   │   │   └── schemas.py
│   │   ├── template/                     # 检测模板模块
│   │   │   ├── router.py
│   │   │   ├── service.py
│   │   │   ├── models.py
│   │   │   └── schemas.py
│   │   ├── mission/                      # 飞行任务模块
│   │   │   ├── router.py
│   │   │   ├── service.py
│   │   │   ├── models.py
│   │   │   └── schemas.py
│   │   ├── report/                       # 飞行报告模块
│   │   │   ├── router.py
│   │   │   ├── service.py
│   │   │   ├── models.py
│   │   │   └── schemas.py
│   │   ├── ai_model/                     # AI 模型管理模块
│   │   │   ├── router.py
│   │   │   ├── service.py
│   │   │   ├── models.py
│   │   │   ├── schemas.py
│   │   │   └── validator.py              # 模型文件校验 (格式/完整性/维度)
│   │   ├── notification/                 # 通知模块
│   │   │   ├── router.py
│   │   │   ├── service.py
│   │   │   ├── models.py
│   │   │   ├── schemas.py
│   │   │   ├── wechat.py                 # 微信通知
│   │   │   ├── sms.py                    # 短信通知 (阿里云)
│   │   │   └── email.py                  # 邮件通知
│   │   └── stream/                       # 视频流管理模块
│   │       ├── router.py
│   │       ├── service.py                # ZLMediaKit API 交互
│   │       └── schemas.py
│   ├── alembic/                          # 数据库迁移
│   │   ├── versions/
│   │   └── env.py
│   ├── tests/
│   │   ├── conftest.py                   # pytest fixtures
│   │   ├── contract/                     # 契约测试
│   │   ├── integration/                  # 集成测试
│   │   └── unit/                         # 单元测试
│   ├── requirements.txt
│   ├── alembic.ini
│   └── .env.example
│
├── media-server/                         # ZLMediaKit 流媒体服务 (Docker 部署)
│   ├── docker-compose.yml
│   └── config/
│       └── config.ini                    # ZLMediaKit 配置 (GB28181/RTSP/WebRTC)
│
├── client/                               # 用户端 (Electron 桌面 + Capacitor 移动 App, 共享 Vue 3)
│   ├── electron/                         # Electron 主进程 (PC 桌面端)
│   │   ├── main.ts                       # 主进程入口
│   │   ├── preload.ts                    # 预加载脚本
│   │   └── ipc/                          # IPC 通信处理
│   │       ├── notification.ts           # 本地通知 & 预警存储
│   │       └── screenshot.ts             # 截图功能
│   ├── src/                              # Vue 3 共享代码 (桌面端和移动端共用)
│   │   ├── App.vue
│   │   ├── main.ts
│   │   ├── views/                        # 页面
│   │   │   ├── login/                    # 登录页
│   │   │   ├── home/                     # 首页
│   │   │   ├── device/                   # 设备管理 (无人机 + 摄像头)
│   │   │   ├── stream/                   # 视频流查看
│   │   │   ├── alert/                    # 预警记录
│   │   │   ├── mission/                  # 飞行任务
│   │   │   ├── report/                   # 飞行报告
│   │   │   ├── template/                 # 检测模板
│   │   │   ├── model/                    # 模型管理
│   │   │   └── settings/                 # 通知设置
│   │   ├── components/                   # 公共组件
│   │   │   ├── VideoPlayer.vue           # 视频播放器 (WebRTC/FLV)
│   │   │   └── AlertBadge.vue            # 预警徽标
│   │   ├── store/                        # Pinia 状态管理
│   │   ├── api/                          # API 请求封装 (axios)
│   │   ├── router/                       # Vue Router
│   │   ├── utils/                        # 工具函数
│   │   └── platform/                     # 平台差异化适配
│   │       ├── desktop.ts                # Electron 专属能力 (系统托盘/IPC)
│   │       └── mobile.ts                 # Capacitor 专属能力 (推送/相机)
│   ├── android/                          # Capacitor Android 项目 (自动生成)
│   ├── ios/                              # Capacitor iOS 项目 (自动生成)
│   ├── capacitor.config.ts               # Capacitor 配置
│   ├── package.json
│   ├── electron-builder.yml              # Electron 打包配置 (Windows/macOS/Linux)
│   ├── vite.config.ts
│   └── tsconfig.json
│
└── admin/                                # Web 管理后台
    ├── src/
    │   ├── views/                        # 页面
    │   │   ├── dashboard/                # 仪表盘
    │   │   ├── user/                     # 用户管理
    │   │   ├── device/                   # 设备管理
    │   │   ├── model/                    # 模型审核
    │   │   ├── template/                 # 模板管理
    │   │   └── system/                   # 系统配置
    │   ├── components/
    │   ├── api/
    │   ├── router/
    │   └── store/
    ├── package.json
    └── vite.config.ts
```

**Structure Decision**: 采用 4 个子项目结构，后端统一为 Python：
1. `backend/` — Python FastAPI 后端，业务逻辑 + AI 检测统一服务，消除跨语言通信
2. `media-server/` — ZLMediaKit 流媒体服务（Docker 部署），负责协议转换和视频流转发
3. `client/` — 用户端，Electron (PC 桌面) + Capacitor (Android/iOS App) 共享同一套 Vue 3 代码
4. `admin/` — Vue 3 + Element Plus 独立 Web 管理后台（仅 PC 浏览器）

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| 4 个子项目 | 视频流处理需要 C++ 级性能 (ZLMediaKit)；桌面端需要 Electron；移动端需要 Capacitor；管理后台独立部署 | 单体无法兼容 Python 后端 + C++ 流媒体 + Electron/Capacitor 三种运行时 |
| Electron + Capacitor 双打包 | PC 桌面端需要系统托盘/IPC 等原生能力 (Electron)；移动端需要原生 App 安装体验 (Capacitor) | Electron 不支持移动端，Capacitor 不支持桌面端，但两者共享同一套 Vue 3 渲染代码 |
| 独立管理后台 | 管理后台与用户端的角色、交互模式、部署策略完全不同 | 嵌入用户端会增加包体积，且管理功能不应暴露给普通操作员 |
