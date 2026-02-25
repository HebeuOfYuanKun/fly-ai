"""create user and user_auth tables

Revision ID: 001_a1b2c3d4
Revises:
Create Date: 2026-02-24

"""
from __future__ import annotations

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

revision: str = "001_a1b2c3d4"
down_revision: Union[str, None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """创建 user 和 user_auth 表。"""
    op.create_table(
        "user",
        sa.Column("id", sa.BigInteger(), nullable=False),
        sa.Column("nickname", sa.String(50), nullable=False, server_default=""),
        sa.Column("avatar_url", sa.String(500), nullable=True),
        sa.Column("phone", sa.String(20), nullable=True),
        sa.Column("email", sa.String(100), nullable=True),
        sa.Column("password_hash", sa.String(200), nullable=True),
        sa.Column(
            "role", sa.Integer(), nullable=False,
            server_default="0", comment="0=操作员, 1=管理员",
        ),
        sa.Column(
            "status", sa.Integer(), nullable=False,
            server_default="1", comment="0=禁用, 1=启用",
        ),
        sa.Column("last_login_time", sa.DateTime(), nullable=True),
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
    op.create_index("ix_user_phone", "user", ["phone"], unique=True)
    op.create_index("ix_user_email", "user", ["email"], unique=True)

    op.create_table(
        "user_auth",
        sa.Column("id", sa.BigInteger(), nullable=False),
        sa.Column("user_id", sa.BigInteger(), nullable=False),
        sa.Column(
            "auth_type", sa.String(20), nullable=False,
            comment="PHONE/WECHAT/EMAIL",
        ),
        sa.Column("auth_id", sa.String(200), nullable=False),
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
    op.create_index("ix_user_auth_user_id", "user_auth", ["user_id"])
    op.create_index(
        "ix_user_auth_type_id", "user_auth",
        ["auth_type", "auth_id"], unique=True,
    )


def downgrade() -> None:
    """删除 user_auth 和 user 表。"""
    op.drop_index("ix_user_auth_type_id", table_name="user_auth")
    op.drop_index("ix_user_auth_user_id", table_name="user_auth")
    op.drop_table("user_auth")
    op.drop_index("ix_user_email", table_name="user")
    op.drop_index("ix_user_phone", table_name="user")
    op.drop_table("user")
