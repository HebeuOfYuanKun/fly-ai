from __future__ import annotations

import datetime
from decimal import Decimal

from sqlalchemy import BigInteger, DateTime, Index, Integer, Numeric, String
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base
from app.core.snowflake import generate_id


class AlertRecord(Base):
    """预警记录表。"""

    __tablename__ = "alert_record"

    id: Mapped[int] = mapped_column(
        BigInteger, primary_key=True, default=generate_id, autoincrement=False
    )
    mission_id: Mapped[int | None] = mapped_column(BigInteger, nullable=True)
    device_id: Mapped[int] = mapped_column(BigInteger, nullable=False)
    alert_type: Mapped[str] = mapped_column(
        String(50), nullable=False, comment="预警类型（目标类别名）"
    )
    alert_level: Mapped[int] = mapped_column(
        Integer, default=1, nullable=False, comment="1=普通, 2=重要, 3=紧急"
    )
    confidence: Mapped[Decimal] = mapped_column(
        Numeric(3, 2), nullable=False, comment="检测置信度"
    )
    latitude: Mapped[Decimal | None] = mapped_column(
        Numeric(10, 7), nullable=True
    )
    longitude: Mapped[Decimal | None] = mapped_column(
        Numeric(10, 7), nullable=True
    )
    altitude: Mapped[Decimal | None] = mapped_column(
        Numeric(7, 2), nullable=True, comment="高度（米）"
    )
    snapshot_url: Mapped[str | None] = mapped_column(
        String(500), nullable=True, comment="预警截图 MinIO 路径"
    )
    video_clip_url: Mapped[str | None] = mapped_column(
        String(500), nullable=True, comment="预警视频片段 MinIO 路径"
    )
    is_false_alarm: Mapped[int] = mapped_column(
        Integer, default=0, nullable=False, comment="0=否, 1=是"
    )
    false_alarm_by: Mapped[int | None] = mapped_column(
        BigInteger, nullable=True, comment="标记误报的用户"
    )
    synced: Mapped[int] = mapped_column(
        Integer, default=0, nullable=False, comment="0=未同步, 1=已同步"
    )
    alert_time: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, comment="预警时间"
    )

    __table_args__ = (
        Index("idx_device_alert_time", "device_id", "alert_time"),
        Index("idx_mission_id", "mission_id"),
        Index("idx_alert_type", "alert_type"),
        Index("idx_synced", "synced"),
    )
