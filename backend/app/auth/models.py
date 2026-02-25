from __future__ import annotations

import datetime

from sqlalchemy import BigInteger, DateTime, Integer, String
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base
from app.core.snowflake import generate_id


class User(Base):
    """用户表。"""

    __tablename__ = "user"

    id: Mapped[int] = mapped_column(
        BigInteger, primary_key=True, default=generate_id, autoincrement=False
    )
    nickname: Mapped[str] = mapped_column(String(50), default="")
    avatar_url: Mapped[str | None] = mapped_column(String(500), nullable=True)
    phone: Mapped[str | None] = mapped_column(
        String(20), unique=True, nullable=True
    )
    email: Mapped[str | None] = mapped_column(
        String(100), unique=True, nullable=True
    )
    password_hash: Mapped[str | None] = mapped_column(String(200), nullable=True)
    role: Mapped[int] = mapped_column(
        Integer, default=0, comment="0=操作员, 1=管理员"
    )
    status: Mapped[int] = mapped_column(
        Integer, default=1, comment="0=禁用, 1=启用"
    )
    last_login_time: Mapped[datetime.datetime | None] = mapped_column(
        DateTime, nullable=True
    )
    deleted: Mapped[int] = mapped_column(
        Integer, default=0, comment="0=未删除, 1=已删除"
    )


class UserAuth(Base):
    """用户认证方式关联表。"""

    __tablename__ = "user_auth"

    id: Mapped[int] = mapped_column(
        BigInteger, primary_key=True, default=generate_id, autoincrement=False
    )
    user_id: Mapped[int] = mapped_column(BigInteger, nullable=False, index=True)
    auth_type: Mapped[str] = mapped_column(
        String(20), nullable=False, comment="PHONE/WECHAT/EMAIL"
    )
    auth_id: Mapped[str] = mapped_column(String(200), nullable=False)
