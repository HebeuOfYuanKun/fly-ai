from __future__ import annotations

from typing import Any, Generic, TypeVar

from pydantic import BaseModel

T = TypeVar("T")


class Result(BaseModel, Generic[T]):
    """统一接口响应格式。"""

    code: int = 0
    message: str = "success"
    data: T | None = None

    @staticmethod
    def success(data: Any = None, message: str = "success") -> Result:
        """构建成功响应。"""
        return Result(code=0, message=message, data=data)

    @staticmethod
    def error(code: int = -1, message: str = "error", data: Any = None) -> Result:
        """构建错误响应。"""
        return Result(code=code, message=message, data=data)


class PageResult(BaseModel, Generic[T]):
    """统一分页响应格式。"""

    records: list[T] = []
    total: int = 0
    page: int = 1
    size: int = 20
