from __future__ import annotations

from typing import Any, Sequence, TypeVar

from fastapi import Query
from sqlalchemy import Select, func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.response import PageResult

T = TypeVar("T")

MAX_PAGE_SIZE = 200


class PaginationParams:
    """分页参数，用于 FastAPI 依赖注入。"""

    def __init__(
        self,
        page: int = Query(1, ge=1, description="页码"),
        size: int = Query(20, ge=1, description="每页条数"),
    ) -> None:
        self.page = page
        self.size = min(size, MAX_PAGE_SIZE)

    @property
    def offset(self) -> int:
        """计算偏移量。"""
        return (self.page - 1) * self.size


async def paginate(
    session: AsyncSession,
    query: Select,
    params: PaginationParams,
) -> PageResult:
    """执行分页查询，返回统一分页结果。

    Args:
        session: 异步数据库会话。
        query: SQLAlchemy Select 查询语句。
        params: 分页参数。

    Returns:
        包含 records、total、page、size 的分页结果。
    """
    count_query = select(func.count()).select_from(query.subquery())
    total_result = await session.execute(count_query)
    total: int = total_result.scalar_one()

    paginated_query = query.offset(params.offset).limit(params.size)
    result = await session.execute(paginated_query)
    records: Sequence[Any] = result.scalars().all()

    return PageResult(
        records=list(records),
        total=total,
        page=params.page,
        size=params.size,
    )
