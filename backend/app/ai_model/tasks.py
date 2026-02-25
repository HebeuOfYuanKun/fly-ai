from __future__ import annotations

import asyncio
import logging
import tempfile

from app.core.celery_app import celery_app
from app.core.database import async_session_factory

logger = logging.getLogger(__name__)


@celery_app.task
def validate_model_task(model_id: int) -> None:
    """异步校验上传的 AI 模型文件。"""
    asyncio.run(_validate(model_id))


async def _validate(model_id: int) -> None:
    """从 MinIO 下载模型文件到临时目录，执行校验并更新数据库状态。"""
    from sqlalchemy import select

    from app.ai_model.models import AiModel
    from app.ai_model.validator import validate_model
    from app.core.minio_client import download_file

    async with async_session_factory() as db:
        stmt = select(AiModel).where(AiModel.id == model_id)
        result = await db.execute(stmt)
        model = result.scalar_one_or_none()
        if model is None:
            logger.error("校验任务找不到模型记录: %d", model_id)
            return

        try:
            data = download_file(model.file_path)
            suffix = f".{model.format.lower()}"
            with tempfile.NamedTemporaryFile(suffix=suffix, delete=True) as tmp:
                tmp.write(data)
                tmp.flush()
                success, message, labels = validate_model(tmp.name, model.format)

            if success:
                model.status = 1
                model.validation_message = message
                if labels:
                    model.supported_labels = labels
            else:
                model.status = 3
                model.validation_message = message

        except Exception as exc:
            logger.exception("模型校验异常: model_id=%d", model_id)
            model.status = 3
            model.validation_message = f"校验过程异常: {exc}"

        await db.commit()
