from __future__ import annotations

import asyncio
import logging

from app.core.celery_app import celery_app
from app.core.database import async_session_factory

logger = logging.getLogger(__name__)

MAX_STORAGE_BYTES = 50 * 1024 * 1024 * 1024  # 50 GB


@celery_app.task
def cleanup_old_videos() -> None:
    """定时清理最早的视频存储数据，释放磁盘空间。"""
    asyncio.run(_cleanup())


async def _cleanup() -> None:
    """查询总存储量，超阈值时从最早记录开始删除。"""
    from sqlalchemy import func, select

    from app.core.minio_client import delete_file
    from app.stream.models import VideoStorage

    async with async_session_factory() as db:
        total_result = await db.execute(
            select(func.coalesce(func.sum(VideoStorage.file_size), 0))
        )
        total_size: int = total_result.scalar_one()

        if total_size <= MAX_STORAGE_BYTES:
            logger.info("视频存储未超阈值: %d / %d bytes", total_size, MAX_STORAGE_BYTES)
            return

        stmt = (
            select(VideoStorage)
            .order_by(VideoStorage.created_at.asc())
            .limit(100)
        )
        result = await db.execute(stmt)
        oldest_records = list(result.scalars().all())

        deleted_count = 0
        freed_bytes = 0
        for record in oldest_records:
            if total_size - freed_bytes <= MAX_STORAGE_BYTES:
                break
            try:
                delete_file(record.file_path)
            except Exception:
                logger.warning("删除 MinIO 文件失败: %s", record.file_path)
            freed_bytes += record.file_size
            await db.delete(record)
            deleted_count += 1

        await db.commit()
        logger.info(
            "视频清理完成: 删除 %d 条记录，释放 %d bytes",
            deleted_count, freed_bytes,
        )
