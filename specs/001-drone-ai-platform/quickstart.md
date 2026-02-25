# Quick Start: 无人机 AI 智能管控平台

**Date**: 2026-02-24
**Branch**: `001-drone-ai-platform`

## 前置依赖

| 依赖 | 版本 | 用途 |
|------|------|------|
| Python | 3.11+ | 后端服务 (业务 + AI 检测统一) |
| Node.js | 18+ | Electron 桌面端 + Capacitor 移动端 + 管理后台构建 |
| Android Studio | latest | Capacitor Android 构建 (可选) |
| Xcode | 15+ | Capacitor iOS 构建 (可选, 需 macOS) |
| MySQL | 8.0+ | 业务数据库 |
| Redis | 7.0+ | 缓存/会话/任务队列 |
| MinIO | latest | 对象存储 (视频/图片/模型) |
| Docker | 24+ | ZLMediaKit 部署 |

## 1. 基础设施启动

```bash
# 启动 MySQL / Redis / MinIO / ZLMediaKit (Docker Compose)
docker compose -f media-server/docker-compose.yml up -d

# 创建数据库
mysql -u root -p -e "CREATE DATABASE fly_ai DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
```

## 2. 后端服务启动

```bash
cd backend

# 创建虚拟环境
python -m venv venv
source venv/bin/activate  # macOS/Linux
# venv\Scripts\activate   # Windows

# 安装依赖
pip install -r requirements.txt

# 复制配置文件
cp .env.example .env
# 编辑 .env 填写数据库/Redis/MinIO 连接信息

# 执行数据库迁移
alembic upgrade head

# 下载默认 YOLO 模型 (首次运行)
python -c "from ultralytics import YOLO; YOLO('yolov8n.pt')"

# 启动后端服务
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

# 后端服务默认端口: 8000
# API 文档: http://localhost:8000/docs (Swagger UI)
# 备用文档: http://localhost:8000/redoc (ReDoc)
```

```bash
# 另开终端，启动 Celery 异步任务 (通知推送/模型校验/报告生成)
cd backend && source venv/bin/activate
celery -A app.core.celery_app worker --loglevel=info
```

## 3. 用户端启动 (Electron 桌面 + Capacitor 移动)

```bash
cd client

# 安装依赖
npm install

# 桌面端开发模式 (Electron, 热更新)
npm run dev

# 构建桌面安装包
npm run build:win    # Windows
npm run build:mac    # macOS
npm run build:linux  # Linux

# 移动端 (需先安装 Capacitor CLI)
npx cap sync         # 同步 Web 构建产物到 Android/iOS 项目

# Android (需 Android Studio)
npx cap open android  # 打开 Android Studio, 然后 Run

# iOS (需 Xcode, macOS)
npx cap open ios      # 打开 Xcode, 然后 Run
```

## 4. 管理后台启动

```bash
cd admin

# 安装依赖
npm install

# 开发模式
npm run dev

# 管理后台默认端口: 5174
```

## 5. 验证流程

1. 启动后端服务，访问 `http://localhost:8000/docs` 确认 API 文档正常
2. 启动用户端 (Electron 桌面端或 Capacitor 移动端)，使用手机号 + 验证码注册账户
3. 登录后进入设备管理，添加一架测试无人机
4. 进入视频流页面，输入测试视频流地址
5. 启动 AI 检测，确认画面出现绿色/红色标注框和时间戳
6. 访问 `http://localhost:5174` (管理后台)，使用管理员账号登录

## 服务端口汇总

| 服务 | 端口 | 说明 |
|------|------|------|
| Python 后端 | 8000 | REST API + WebSocket |
| Celery Worker | - | 异步任务 (无端口) |
| ZLMediaKit | 80/443/554/1935/8554/10000 | HTTP/HTTPS/RTSP/RTMP/WebRTC |
| MySQL | 3306 | 数据库 |
| Redis | 6379 | 缓存/任务队列 |
| MinIO | 9000/9001 | 对象存储 API/控制台 |
| 用户端 (Electron/Web) | 5173 (dev) | 桌面客户端 (开发模式) / Capacitor 移动端通过 Android Studio 或 Xcode 运行 |
| 管理后台 | 5174 | 管理后台 (开发模式) |

## 环境变量

```bash
# backend/.env 关键配置
DATABASE_URL=mysql+aiomysql://root:password@localhost:3306/fly_ai
REDIS_URL=redis://localhost:6379/0
MINIO_ENDPOINT=localhost:9000
MINIO_ACCESS_KEY=minioadmin
MINIO_SECRET_KEY=minioadmin
MINIO_BUCKET=fly-ai
JWT_SECRET_KEY=your-secret-key-change-in-production
JWT_ALGORITHM=HS256
JWT_EXPIRE_MINUTES=1440
MEDIA_SERVER_URL=http://localhost:80
MEDIA_SERVER_SECRET=your_zlmediakit_secret
SMS_ACCESS_KEY_ID=your_aliyun_key
SMS_ACCESS_KEY_SECRET=your_aliyun_secret
WECHAT_APP_ID=your_wechat_appid
WECHAT_APP_SECRET=your_wechat_secret
EMAIL_HOST=smtp.example.com
EMAIL_USERNAME=alert@example.com
EMAIL_PASSWORD=your_email_password
CELERY_BROKER_URL=redis://localhost:6379/1
```
