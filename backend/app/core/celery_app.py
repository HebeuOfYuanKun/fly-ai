from __future__ import annotations

from celery import Celery

from app.core.config import settings

celery_app = Celery(
    "fly_ai",
    broker=settings.CELERY_BROKER_URL,
    backend=settings.REDIS_URL,
)

celery_app.conf.update(
    task_serializer="json",
    accept_content=["json"],
    result_serializer="json",
    timezone="Asia/Shanghai",
    enable_utc=True,
    task_track_started=True,
    task_acks_late=True,
    worker_prefetch_multiplier=1,
)

celery_app.autodiscover_tasks([
    "app.notification",
    "app.ai_model",
    "app.report",
    "app.stream",
])
