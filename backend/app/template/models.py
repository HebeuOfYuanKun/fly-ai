from __future__ import annotations

import datetime

from sqlalchemy import BigInteger, DateTime, Integer, JSON, Numeric, String, func
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base
from app.core.snowflake import generate_id


class DetectionTemplate(Base):
    """检测模板表。"""

    __tablename__ = "detection_template"

    id: Mapped[int] = mapped_column(
        BigInteger, primary_key=True, default=generate_id, autoincrement=False
    )
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    description: Mapped[str | None] = mapped_column(String(500), nullable=True)
    created_by: Mapped[int] = mapped_column(BigInteger, nullable=False)
    version: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    status: Mapped[int] = mapped_column(
        Integer, default=1, nullable=False, comment="0=禁用, 1=启用"
    )
    deleted: Mapped[int] = mapped_column(
        Integer, default=0, nullable=False, comment="0=未删除, 1=已删除"
    )
    model_id: Mapped[int | None] = mapped_column(
        BigInteger, nullable=True, comment="关联的 AI 模型 ID"
    )


class TemplateTarget(Base):
    """模板识别目标表。"""

    __tablename__ = "template_target"

    id: Mapped[int] = mapped_column(
        BigInteger, primary_key=True, default=generate_id, autoincrement=False
    )
    template_id: Mapped[int] = mapped_column(BigInteger, nullable=False, index=True)
    target_label: Mapped[str] = mapped_column(String(50), nullable=False)
    confidence_threshold: Mapped[float] = mapped_column(
        Numeric(3, 2), default=0.50, nullable=False
    )
    is_alert_target: Mapped[int] = mapped_column(
        Integer, default=0, nullable=False, comment="0=仅识别, 1=触发预警"
    )


class TemplateAlertRule(Base):
    """模板预警规则表。"""

    __tablename__ = "template_alert_rule"

    id: Mapped[int] = mapped_column(
        BigInteger, primary_key=True, default=generate_id, autoincrement=False
    )
    template_id: Mapped[int] = mapped_column(BigInteger, nullable=False, index=True)
    rule_name: Mapped[str] = mapped_column(String(100), nullable=False)
    rule_condition: Mapped[dict] = mapped_column(JSON, nullable=False)
    alert_level: Mapped[int] = mapped_column(
        Integer, default=1, nullable=False, comment="1=普通, 2=重要, 3=紧急"
    )
