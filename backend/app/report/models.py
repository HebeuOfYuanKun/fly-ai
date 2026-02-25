from __future__ import annotations

from sqlalchemy import BigInteger, JSON, String
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base
from app.core.snowflake import generate_id


class FlightReport(Base):
    """飞行报告表。"""

    __tablename__ = "flight_report"

    id: Mapped[int] = mapped_column(
        BigInteger, primary_key=True, default=generate_id, autoincrement=False
    )
    mission_id: Mapped[int] = mapped_column(
        BigInteger, unique=True, nullable=False, index=True
    )
    title: Mapped[str] = mapped_column(String(200), nullable=False)
    summary_json: Mapped[dict] = mapped_column(JSON, nullable=False)
    detection_stats_json: Mapped[dict | None] = mapped_column(JSON, nullable=True)
    report_file_url: Mapped[str | None] = mapped_column(
        String(500), nullable=True, comment="MinIO 报告文件路径"
    )
    generated_by: Mapped[int] = mapped_column(BigInteger, nullable=False, index=True)
