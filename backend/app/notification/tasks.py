from __future__ import annotations

import asyncio
import logging

from app.core.celery_app import celery_app
from app.core.database import async_session_factory

logger = logging.getLogger(__name__)


@celery_app.task
def dispatch_notification_task(user_id: int, alert_data: dict) -> None:
    """异步分发预警通知到用户配置的所有渠道。"""
    asyncio.run(_dispatch(user_id, alert_data))


async def _dispatch(user_id: int, alert_data: dict) -> None:
    """执行异步通知分发逻辑。"""
    from app.notification.service import dispatch_alert

    async with async_session_factory() as db:
        results = await dispatch_alert(db, user_id, alert_data)
        await db.commit()
        logger.info("通知分发完成: user_id=%d, results=%s", user_id, results)
