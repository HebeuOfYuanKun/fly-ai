"""create ai_model, video_storage, and notification_config tables

Revision ID: 006_u5v6w7x8
Revises: 005_q1r2s3t4
Create Date: 2026-02-24

"""
from __future__ import annotations

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

revision: str = "006_u5v6w7x8"
down_revision: Union[str, None] = "005_q1r2s3t4"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """创建 ai_model、video_storage 和 notification_config 表及索引。"""
    op.create_table(
        "ai_model",
        sa.Column("id", sa.BigInteger(), nullable=False),
        sa.Column("name", sa.String(100), nullable=False),
        sa.Column("version", sa.String(50), nullable=False),
        sa.Column("description", sa.String(500), nullable=True),
        sa.Column("file_path", sa.String(500), nullable=False),
        sa.Column("file_size", sa.BigInteger(), nullable=False),
        sa.Column("file_md5", sa.String(32), nullable=False),
        sa.Column("supported_labels", sa.JSON(), nullable=True),
        sa.Column(
            "format", sa.String(20), nullable=False,
            comment="ONNX/PT/ENGINE",
        ),
        sa.Column(
            "status", sa.Integer(), nullable=False,
            server_default="0",
            comment="0=待校验, 1=活跃, 2=归档, 3=校验失败",
        ),
        sa.Column("validation_message", sa.String(500), nullable=True),
        sa.Column("uploaded_by", sa.BigInteger(), nullable=False),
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
    op.create_index("idx_am_uploaded_by", "ai_model", ["uploaded_by"])
    op.create_index("idx_am_status", "ai_model", ["status"])

    op.create_table(
        "video_storage",
        sa.Column("id", sa.BigInteger(), nullable=False),
        sa.Column("device_id", sa.BigInteger(), nullable=False),
        sa.Column("mission_id", sa.BigInteger(), nullable=True),
        sa.Column("file_path", sa.String(500), nullable=False),
        sa.Column("file_size", sa.BigInteger(), nullable=False),
        sa.Column("duration", sa.Integer(), nullable=True, comment="时长（秒）"),
        sa.Column("start_time", sa.DateTime(timezone=True), nullable=False),
        sa.Column("end_time", sa.DateTime(timezone=True), nullable=True),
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
    op.create_index("idx_vs_device_id", "video_storage", ["device_id"])
    op.create_index("idx_vs_mission_id", "video_storage", ["mission_id"])
    op.create_index("idx_vs_created_at", "video_storage", ["created_at"])

    op.create_table(
        "notification_config",
        sa.Column("id", sa.BigInteger(), nullable=False),
        sa.Column("user_id", sa.BigInteger(), nullable=False),
        sa.Column(
            "channel", sa.String(20), nullable=False,
            comment="WECHAT/SMS/EMAIL",
        ),
        sa.Column(
            "enabled", sa.Integer(), nullable=False,
            server_default="1", comment="0=禁用, 1=启用",
        ),
        sa.Column("config_json", sa.JSON(), nullable=True),
        sa.Column(
            "created_at", sa.DateTime(timezone=True), nullable=False,
            server_default=sa.text("CURRENT_TIMESTAMP"),
        ),
        sa.Column(
            "updated_at", sa.DateTime(timezone=True), nullable=False,
            server_default=sa.text("CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"),
        ),
        sa.PrimaryKeyConstraint("id"),
        sa.UniqueConstraint("user_id", "channel", name="uq_notification_config_user_channel"),
    )
    op.create_index("idx_nc_user_id", "notification_config", ["user_id"])


def downgrade() -> None:
    """删除 notification_config、video_storage 和 ai_model 表及索引。"""
    op.drop_index("idx_nc_user_id", table_name="notification_config")
    op.drop_table("notification_config")

    op.drop_index("idx_vs_created_at", table_name="video_storage")
    op.drop_index("idx_vs_mission_id", table_name="video_storage")
    op.drop_index("idx_vs_device_id", table_name="video_storage")
    op.drop_table("video_storage")

    op.drop_index("idx_am_status", table_name="ai_model")
    op.drop_index("idx_am_uploaded_by", table_name="ai_model")
    op.drop_table("ai_model")
