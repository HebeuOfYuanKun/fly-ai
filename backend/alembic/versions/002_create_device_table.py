"""create device table

Revision ID: 002_e5f6g7h8
Revises: 001_a1b2c3d4
Create Date: 2026-02-24

"""
from __future__ import annotations

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

revision: str = "002_e5f6g7h8"
down_revision: Union[str, None] = "001_a1b2c3d4"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """创建 device 表及索引。"""
    op.create_table(
        "device",
        sa.Column("id", sa.BigInteger(), nullable=False),
        sa.Column("user_id", sa.BigInteger(), nullable=False),
        sa.Column(
            "device_type", sa.Integer(), nullable=False,
            comment="1=无人机, 2=摄像头",
        ),
        sa.Column("name", sa.String(100), nullable=False),
        sa.Column("serial_number", sa.String(100), nullable=True),
        sa.Column("model", sa.String(100), nullable=True),
        sa.Column("stream_url", sa.String(500), nullable=True),
        sa.Column(
            "stream_protocol", sa.String(20), nullable=True,
            comment="RTSP/RTMP/GB28181/ONVIF",
        ),
        sa.Column(
            "status", sa.Integer(), nullable=False,
            server_default="0", comment="0=离线, 1=待命, 2=飞行中, 3=维护中",
        ),
        sa.Column(
            "total_flight_hours", sa.Numeric(10, 2), nullable=False,
            server_default="0.00",
        ),
        sa.Column("purchase_date", sa.Date(), nullable=True),
        sa.Column("last_online_time", sa.DateTime(), nullable=True),
        sa.Column(
            "created_at", sa.DateTime(timezone=True), nullable=False,
            server_default=sa.text("CURRENT_TIMESTAMP"),
        ),
        sa.Column(
            "updated_at", sa.DateTime(timezone=True), nullable=False,
            server_default=sa.text("CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"),
        ),
        sa.Column(
            "deleted", sa.Integer(), nullable=False,
            server_default="0", comment="0=未删除, 1=已删除",
        ),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index("idx_user_id", "device", ["user_id"])
    op.create_index("idx_device_type_status", "device", ["device_type", "status"])
    op.create_index("uk_serial_number", "device", ["serial_number"], unique=True)


def downgrade() -> None:
    """删除 device 表及索引。"""
    op.drop_index("uk_serial_number", table_name="device")
    op.drop_index("idx_device_type_status", table_name="device")
    op.drop_index("idx_user_id", table_name="device")
    op.drop_table("device")
