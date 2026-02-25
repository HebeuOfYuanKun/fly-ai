from __future__ import annotations

import datetime
from decimal import Decimal

from sqlalchemy import BigInteger, Date, DateTime, Integer, Numeric, String
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base
from app.core.snowflake import generate_id


class Device(Base):
    """设备表。"""

    __tablename__ = "device"

    id: Mapped[int] = mapped_column(
        BigInteger, primary_key=True, default=generate_id, autoincrement=False
    )
    user_id: Mapped[int] = mapped_column(BigInteger, nullable=False, index=True)
    device_type: Mapped[int] = mapped_column(
        Integer, nullable=False, comment="1=无人机, 2=摄像头"
    )
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    serial_number: Mapped[str | None] = mapped_column(
        String(100), unique=True, nullable=True
    )
    model: Mapped[str | None] = mapped_column(String(100), nullable=True)
    stream_url: Mapped[str | None] = mapped_column(String(500), nullable=True)
    stream_protocol: Mapped[str | None] = mapped_column(
        String(20), nullable=True, comment="RTSP/RTMP/GB28181/ONVIF"
    )
    status: Mapped[int] = mapped_column(
        Integer, default=0, comment="0=离线, 1=待命, 2=飞行中, 3=维护中"
    )
    total_flight_hours: Mapped[Decimal] = mapped_column(
        Numeric(10, 2), default=0, nullable=False
    )
    purchase_date: Mapped[datetime.date | None] = mapped_column(
        Date, nullable=True
    )
    last_online_time: Mapped[datetime.datetime | None] = mapped_column(
        DateTime, nullable=True
    )
    deleted: Mapped[int] = mapped_column(
        Integer, default=0, comment="0=未删除, 1=已删除"
    )
