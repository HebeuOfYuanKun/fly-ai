from __future__ import annotations

import datetime

from sqlalchemy import BigInteger, DateTime, Integer, JSON, String, func
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base
from app.core.snowflake import generate_id


class AiModel(Base):
    """AI 模型表。"""

    __tablename__ = "ai_model"

    id: Mapped[int] = mapped_column(
        BigInteger, primary_key=True, default=generate_id, autoincrement=False
    )
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    version: Mapped[str] = mapped_column(String(50), nullable=False)
    description: Mapped[str | None] = mapped_column(String(500), nullable=True)
    file_path: Mapped[str] = mapped_column(String(500), nullable=False)
    file_size: Mapped[int] = mapped_column(BigInteger, nullable=False)
    file_md5: Mapped[str] = mapped_column(String(32), nullable=False)
    supported_labels: Mapped[dict | None] = mapped_column(JSON, nullable=True)
    format: Mapped[str] = mapped_column(
        String(20), nullable=False, comment="ONNX/PT/ENGINE"
    )
    status: Mapped[int] = mapped_column(
        Integer, default=0,
        comment="0=待校验, 1=活跃, 2=归档, 3=校验失败",
    )
    validation_message: Mapped[str | None] = mapped_column(String(500), nullable=True)
    uploaded_by: Mapped[int] = mapped_column(BigInteger, nullable=False, index=True)
    visibility: Mapped[int] = mapped_column(
        Integer, default=0, nullable=False, comment="0=私有, 1=公开"
    )
    review_status: Mapped[int] = mapped_column(
        Integer, default=0, nullable=False, comment="0=待审核, 1=审核通过, 2=审核拒绝"
    )
    reviewed_by: Mapped[int | None] = mapped_column(
        BigInteger, nullable=True, comment="审核人"
    )
    review_message: Mapped[str | None] = mapped_column(
        String(500), nullable=True, comment="审核意见"
    )
    download_count: Mapped[int] = mapped_column(
        Integer, default=0, nullable=False, comment="下载次数"
    )
    tflite_file_path: Mapped[str | None] = mapped_column(
        String(500), nullable=True, comment="TFLite 格式文件路径"
    )
    tflite_file_size: Mapped[int | None] = mapped_column(
        BigInteger, nullable=True, comment="TFLite 文件大小"
    )
    created_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )
    updated_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(),
        onupdate=func.now(), nullable=False
    )
