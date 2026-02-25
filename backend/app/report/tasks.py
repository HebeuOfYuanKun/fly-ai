from __future__ import annotations

import asyncio

from app.core.celery_app import celery_app
from app.core.database import async_session_factory
from app.report.service import generate_report


@celery_app.task
def generate_report_task(mission_id: int, user_id: int) -> None:
    """异步生成飞行报告任务。"""
    async def _run() -> None:
        async with async_session_factory() as db:
            await generate_report(db, mission_id, user_id)
            await db.commit()

    asyncio.run(_run())
