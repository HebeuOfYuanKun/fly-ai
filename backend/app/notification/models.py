from __future__ import annotations

import datetime

from sqlalchemy import BigInteger, DateTime, Integer, JSON, String, UniqueConstraint, func
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base
from app.core.snowflake import generate_id


class NotificationConfig(Base):
    """用户通知配置表。"""

    __tablename__ = "notification_config"
    __table_args__ = (
        UniqueConstraint("user_id", "channel", name="uq_notification_config_user_channel"),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, primary_key=True, default=generate_id, autoincrement=False
    )
    user_id: Mapped[int] = mapped_column(BigInteger, nullable=False, index=True)
    channel: Mapped[str] = mapped_column(
        String(20), nullable=False, comment="WECHAT/SMS/EMAIL"
    )
    enabled: Mapped[int] = mapped_column(
        Integer, default=1, comment="0=禁用, 1=启用"
    )
    config_json: Mapped[dict | None] = mapped_column(JSON, nullable=True)
    created_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )
    updated_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(),
        onupdate=func.now(), nullable=False
    )
