"""create mission and report tables

Revision ID: 005_q1r2s3t4
Revises: 004_m3n4o5p6
Create Date: 2026-02-24

"""
from __future__ import annotations

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

revision: str = "005_q1r2s3t4"
down_revision: Union[str, None] = "004_m3n4o5p6"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """创建 flight_mission 和 flight_report 表及索引。"""
    op.create_table(
        "flight_mission",
        sa.Column("id", sa.BigInteger(), nullable=False),
        sa.Column("device_id", sa.BigInteger(), nullable=False),
        sa.Column("template_id", sa.BigInteger(), nullable=True),
        sa.Column("model_id", sa.BigInteger(), nullable=True),
        sa.Column("operator_id", sa.BigInteger(), nullable=False),
        sa.Column(
            "status", sa.Integer(), nullable=False,
            server_default="0",
            comment="0=准备中, 1=进行中, 2=已完成, 3=异常",
        ),
        sa.Column("start_time", sa.DateTime(timezone=True), nullable=True),
        sa.Column("end_time", sa.DateTime(timezone=True), nullable=True),
        sa.Column("flight_duration", sa.Integer(), nullable=True, comment="飞行时长（秒）"),
        sa.Column("route_data", sa.JSON(), nullable=True),
        sa.Column(
            "detection_count", sa.Integer(), nullable=False,
            server_default="0", comment="检测数量",
        ),
        sa.Column(
            "alert_count", sa.Integer(), nullable=False,
            server_default="0", comment="预警数量",
        ),
        sa.Column(
            "created_at", sa.DateTime(timezone=True), nullable=False,
            server_default=sa.text("CURRENT_TIMESTAMP"),
        ),
        sa.Column(
            "updated_at", sa.DateTime(timezone=True), nullable=False,
            server_default=sa.text("CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"),
        ),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index("idx_fm_device_id", "flight_mission", ["device_id"])
    op.create_index("idx_fm_operator_id", "flight_mission", ["operator_id"])
    op.create_index("idx_fm_status", "flight_mission", ["status"])

    op.create_table(
        "flight_report",
        sa.Column("id", sa.BigInteger(), nullable=False),
        sa.Column("mission_id", sa.BigInteger(), nullable=False),
        sa.Column("title", sa.String(200), nullable=False),
        sa.Column("summary_json", sa.JSON(), nullable=False),
        sa.Column("detection_stats_json", sa.JSON(), nullable=True),
        sa.Column(
            "report_file_url", sa.String(500), nullable=True,
            comment="MinIO 报告文件路径",
        ),
        sa.Column("generated_by", sa.BigInteger(), nullable=False),
        sa.Column(
            "created_at", sa.DateTime(timezone=True), nullable=False,
            server_default=sa.text("CURRENT_TIMESTAMP"),
        ),
        sa.Column(
            "updated_at", sa.DateTime(timezone=True), nullable=False,
            server_default=sa.text("CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"),
        ),
        sa.PrimaryKeyConstraint("id"),
        sa.UniqueConstraint("mission_id", name="uq_flight_report_mission_id"),
    )
    op.create_index("idx_fr_mission_id", "flight_report", ["mission_id"])
    op.create_index("idx_fr_generated_by", "flight_report", ["generated_by"])


def downgrade() -> None:
    """删除 flight_report 和 flight_mission 表及索引。"""
    op.drop_index("idx_fr_generated_by", table_name="flight_report")
    op.drop_index("idx_fr_mission_id", table_name="flight_report")
    op.drop_table("flight_report")

    op.drop_index("idx_fm_status", table_name="flight_mission")
    op.drop_index("idx_fm_operator_id", table_name="flight_mission")
    op.drop_index("idx_fm_device_id", table_name="flight_mission")
    op.drop_table("flight_mission")
