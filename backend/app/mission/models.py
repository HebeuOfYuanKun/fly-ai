from __future__ import annotations

import datetime

from sqlalchemy import BigInteger, DateTime, Integer, JSON
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base
from app.core.snowflake import generate_id


class FlightMission(Base):
    """飞行任务表。"""

    __tablename__ = "flight_mission"

    id: Mapped[int] = mapped_column(
        BigInteger, primary_key=True, default=generate_id, autoincrement=False
    )
    device_id: Mapped[int] = mapped_column(BigInteger, nullable=False, index=True)
    template_id: Mapped[int | None] = mapped_column(BigInteger, nullable=True)
    model_id: Mapped[int | None] = mapped_column(BigInteger, nullable=True)
    operator_id: Mapped[int] = mapped_column(BigInteger, nullable=False, index=True)
    status: Mapped[int] = mapped_column(
        Integer, default=0, nullable=False,
        comment="0=准备中, 1=进行中, 2=已完成, 3=异常",
    )
    start_time: Mapped[datetime.datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    end_time: Mapped[datetime.datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    flight_duration: Mapped[int | None] = mapped_column(
        Integer, nullable=True, comment="飞行时长（秒）"
    )
    route_data: Mapped[dict | None] = mapped_column(JSON, nullable=True)
    detection_count: Mapped[int] = mapped_column(
        Integer, default=0, nullable=False, comment="检测数量"
    )
    alert_count: Mapped[int] = mapped_column(
        Integer, default=0, nullable=False, comment="预警数量"
    )
