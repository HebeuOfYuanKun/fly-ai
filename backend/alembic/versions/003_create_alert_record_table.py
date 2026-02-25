"""create alert_record table

Revision ID: 003_i9j0k1l2
Revises: 002_e5f6g7h8
Create Date: 2026-02-24

"""
from __future__ import annotations

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

revision: str = "003_i9j0k1l2"
down_revision: Union[str, None] = "002_e5f6g7h8"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """创建 alert_record 表及索引。"""
    op.create_table(
        "alert_record",
        sa.Column("id", sa.BigInteger(), nullable=False),
        sa.Column("mission_id", sa.BigInteger(), nullable=True),
        sa.Column("device_id", sa.BigInteger(), nullable=False),
        sa.Column(
            "alert_type", sa.String(50), nullable=False,
            comment="预警类型（目标类别名）",
        ),
        sa.Column(
            "alert_level", sa.Integer(), nullable=False,
            server_default="1", comment="1=普通, 2=重要, 3=紧急",
        ),
        sa.Column(
            "confidence", sa.Numeric(3, 2), nullable=False,
            comment="检测置信度",
        ),
        sa.Column("latitude", sa.Numeric(10, 7), nullable=True),
        sa.Column("longitude", sa.Numeric(10, 7), nullable=True),
        sa.Column(
            "altitude", sa.Numeric(7, 2), nullable=True,
            comment="高度（米）",
        ),
        sa.Column(
            "snapshot_url", sa.String(500), nullable=True,
            comment="预警截图 MinIO 路径",
        ),
        sa.Column(
            "video_clip_url", sa.String(500), nullable=True,
            comment="预警视频片段 MinIO 路径",
        ),
        sa.Column(
            "is_false_alarm", sa.Integer(), nullable=False,
            server_default="0", comment="0=否, 1=是",
        ),
        sa.Column(
            "false_alarm_by", sa.BigInteger(), nullable=True,
            comment="标记误报的用户",
        ),
        sa.Column(
            "synced", sa.Integer(), nullable=False,
            server_default="0", comment="0=未同步, 1=已同步",
        ),
        sa.Column(
            "alert_time", sa.DateTime(timezone=True), nullable=False,
            comment="预警时间",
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
    op.create_index("idx_device_alert_time", "alert_record", ["device_id", "alert_time"])
    op.create_index("idx_mission_id", "alert_record", ["mission_id"])
    op.create_index("idx_alert_type", "alert_record", ["alert_type"])
    op.create_index("idx_synced", "alert_record", ["synced"])


def downgrade() -> None:
    """删除 alert_record 表及索引。"""
    op.drop_index("idx_synced", table_name="alert_record")
    op.drop_index("idx_alert_type", table_name="alert_record")
    op.drop_index("idx_mission_id", table_name="alert_record")
    op.drop_index("idx_device_alert_time", table_name="alert_record")
    op.drop_table("alert_record")
