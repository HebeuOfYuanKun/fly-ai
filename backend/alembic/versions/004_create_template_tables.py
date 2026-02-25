"""create template tables

Revision ID: 004_m3n4o5p6
Revises: 003_i9j0k1l2
Create Date: 2026-02-24

"""
from __future__ import annotations

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

revision: str = "004_m3n4o5p6"
down_revision: Union[str, None] = "003_i9j0k1l2"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """创建 detection_template / template_target / template_alert_rule 表及索引。"""
    op.create_table(
        "detection_template",
        sa.Column("id", sa.BigInteger(), nullable=False),
        sa.Column("name", sa.String(100), nullable=False),
        sa.Column("description", sa.String(500), nullable=True),
        sa.Column("created_by", sa.BigInteger(), nullable=False),
        sa.Column(
            "version", sa.Integer(), nullable=False, server_default="1",
        ),
        sa.Column(
            "status", sa.Integer(), nullable=False,
            server_default="1", comment="0=禁用, 1=启用",
        ),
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
    op.create_index("idx_dt_created_by", "detection_template", ["created_by"])
    op.create_index("idx_dt_status", "detection_template", ["status"])

    op.create_table(
        "template_target",
        sa.Column("id", sa.BigInteger(), nullable=False),
        sa.Column("template_id", sa.BigInteger(), nullable=False),
        sa.Column("target_label", sa.String(50), nullable=False),
        sa.Column(
            "confidence_threshold", sa.Numeric(3, 2), nullable=False,
            server_default="0.50",
        ),
        sa.Column(
            "is_alert_target", sa.Integer(), nullable=False,
            server_default="0", comment="0=仅识别, 1=触发预警",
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
    op.create_index("idx_tt_template_id", "template_target", ["template_id"])

    op.create_table(
        "template_alert_rule",
        sa.Column("id", sa.BigInteger(), nullable=False),
        sa.Column("template_id", sa.BigInteger(), nullable=False),
        sa.Column("rule_name", sa.String(100), nullable=False),
        sa.Column("rule_condition", sa.JSON(), nullable=False),
        sa.Column(
            "alert_level", sa.Integer(), nullable=False,
            server_default="1", comment="1=普通, 2=重要, 3=紧急",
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
    op.create_index("idx_tar_template_id", "template_alert_rule", ["template_id"])


def downgrade() -> None:
    """删除 template_alert_rule / template_target / detection_template 表及索引。"""
    op.drop_index("idx_tar_template_id", table_name="template_alert_rule")
    op.drop_table("template_alert_rule")

    op.drop_index("idx_tt_template_id", table_name="template_target")
    op.drop_table("template_target")

    op.drop_index("idx_dt_status", table_name="detection_template")
    op.drop_index("idx_dt_created_by", table_name="detection_template")
    op.drop_table("detection_template")
