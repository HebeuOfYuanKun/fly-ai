"""add marketplace fields to ai_model and model_id to detection_template

Revision ID: 007_y1z2a3b4
Revises: 006_u5v6w7x8
Create Date: 2026-02-25

"""
from __future__ import annotations

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

revision: str = "007_y1z2a3b4"
down_revision: Union[str, None] = "006_u5v6w7x8"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """为 ai_model 添加市场、审核、TFLite 字段；为 detection_template 添加 model_id。"""
    op.add_column(
        "ai_model",
        sa.Column(
            "visibility", sa.Integer(), nullable=False,
            server_default="0", comment="0=私有, 1=公开",
        ),
    )
    op.add_column(
        "ai_model",
        sa.Column(
            "review_status", sa.Integer(), nullable=False,
            server_default="0", comment="0=待审核, 1=审核通过, 2=审核拒绝",
        ),
    )
    op.add_column(
        "ai_model",
        sa.Column(
            "reviewed_by", sa.BigInteger(), nullable=True,
            comment="审核人",
        ),
    )
    op.add_column(
        "ai_model",
        sa.Column(
            "review_message", sa.String(500), nullable=True,
            comment="审核意见",
        ),
    )
    op.add_column(
        "ai_model",
        sa.Column(
            "download_count", sa.Integer(), nullable=False,
            server_default="0", comment="下载次数",
        ),
    )
    op.add_column(
        "ai_model",
        sa.Column(
            "tflite_file_path", sa.String(500), nullable=True,
            comment="TFLite 格式文件路径",
        ),
    )
    op.add_column(
        "ai_model",
        sa.Column(
            "tflite_file_size", sa.BigInteger(), nullable=True,
            comment="TFLite 文件大小",
        ),
    )
    op.create_index("idx_am_visibility", "ai_model", ["visibility"])
    op.create_index("idx_am_review_status", "ai_model", ["review_status"])

    op.add_column(
        "detection_template",
        sa.Column(
            "model_id", sa.BigInteger(), nullable=True,
            comment="关联的 AI 模型 ID",
        ),
    )
    op.create_index("idx_dt_model_id", "detection_template", ["model_id"])


def downgrade() -> None:
    """移除 ai_model 市场字段和 detection_template 的 model_id。"""
    op.drop_index("idx_dt_model_id", table_name="detection_template")
    op.drop_column("detection_template", "model_id")

    op.drop_index("idx_am_review_status", table_name="ai_model")
    op.drop_index("idx_am_visibility", table_name="ai_model")
    op.drop_column("ai_model", "tflite_file_size")
    op.drop_column("ai_model", "tflite_file_path")
    op.drop_column("ai_model", "download_count")
    op.drop_column("ai_model", "review_message")
    op.drop_column("ai_model", "reviewed_by")
    op.drop_column("ai_model", "review_status")
    op.drop_column("ai_model", "visibility")
