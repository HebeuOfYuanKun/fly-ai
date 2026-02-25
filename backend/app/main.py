from __future__ import annotations

import datetime
import logging
from contextlib import asynccontextmanager
from typing import Any, AsyncGenerator

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.common.exceptions import register_exception_handlers
from app.core.redis import close_redis, init_redis

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
)
logger = logging.getLogger(__name__)


def _default_json_serializer(obj: Any) -> str:
    """JSON 序列化扩展，处理 datetime 等非标准类型。"""
    if isinstance(obj, datetime.datetime):
        return obj.isoformat()
    if isinstance(obj, datetime.date):
        return obj.isoformat()
    raise TypeError(f"Object of type {type(obj).__name__} is not JSON serializable")


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncGenerator[None, None]:
    """应用生命周期管理：启动时初始化资源，关闭时释放连接。"""
    logger.info("正在初始化 Redis 连接...")
    await init_redis()
    logger.info("Redis 连接已就绪")
    yield
    logger.info("正在关闭 Redis 连接...")
    await close_redis()
    logger.info("Redis 连接已关闭")


app = FastAPI(
    title="Fly AI 无人机智能管控平台",
    description="无人机 AI 智能检测与预警管理平台后端服务",
    version="0.1.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    expose_headers=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

register_exception_handlers(app)

# ── 路由注册 ──
from app.auth.router import router as auth_router

from app.device.router import router as device_router
from app.stream.router import router as stream_router
from app.detection.router import router as detection_router
from app.alert.router import router as alert_router
from app.template.router import router as template_router
from app.report.router import router as report_router
from app.mission.router import router as mission_router
from app.auth.admin_router import router as admin_auth_router
from app.ai_model.admin_router import router as admin_model_router
from app.ai_model.router import router as ai_model_router
from app.notification.router import router as notification_router

app.include_router(auth_router, prefix="/api/v1/auth", tags=["认证"])
app.include_router(device_router, prefix="/api/v1/devices", tags=["设备管理"])
app.include_router(stream_router, prefix="/api/v1/streams", tags=["视频流"])
app.include_router(detection_router, prefix="/api/v1/detection", tags=["AI 检测"])
app.include_router(alert_router, prefix="/api/v1/alerts", tags=["预警告警"])
app.include_router(template_router, prefix="/api/v1/templates", tags=["检测模板"])
app.include_router(report_router, prefix="/api/v1/reports", tags=["报告"])
app.include_router(mission_router, prefix="/api/v1/missions", tags=["任务"])
app.include_router(admin_auth_router, prefix="/api/v1/admin", tags=["管理后台"])
app.include_router(admin_model_router, prefix="/api/v1/admin", tags=["管理后台-模型"])
app.include_router(ai_model_router, prefix="/api/v1/models", tags=["AI 模型"])
app.include_router(notification_router, prefix="/api/v1/notifications", tags=["通知配置"])


@app.get("/health")
async def health_check() -> dict[str, str]:
    """健康检查端点。"""
    return {"status": "ok"}
