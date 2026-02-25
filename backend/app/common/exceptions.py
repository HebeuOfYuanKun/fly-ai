from __future__ import annotations

import logging
from typing import TYPE_CHECKING

from fastapi import Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse

from app.common.error_codes import ErrorCode

if TYPE_CHECKING:
    from fastapi import FastAPI

logger = logging.getLogger(__name__)


class BusinessException(Exception):
    """业务异常，携带 ErrorCode 枚举信息。"""

    def __init__(self, error_code: ErrorCode, detail: str | None = None) -> None:
        self.error_code = error_code
        self.detail = detail or error_code.message
        super().__init__(self.detail)


async def business_exception_handler(
    request: Request,
    exc: BusinessException,
) -> JSONResponse:
    """处理业务异常，返回统一错误响应。"""
    logger.warning(
        "业务异常: code=%d, message=%s, path=%s",
        exc.error_code.code,
        exc.detail,
        request.url.path,
    )
    return JSONResponse(
        status_code=200,
        content={
            "code": exc.error_code.code,
            "message": exc.detail,
            "data": None,
        },
    )


async def validation_exception_handler(
    request: Request,
    exc: RequestValidationError,
) -> JSONResponse:
    """处理请求参数校验异常。"""
    errors = exc.errors()
    first_error = errors[0] if errors else {}
    field = " -> ".join(str(loc) for loc in first_error.get("loc", []))
    msg = first_error.get("msg", "参数校验失败")
    detail = f"{field}: {msg}" if field else msg

    logger.warning("参数校验失败: %s, path=%s", detail, request.url.path)
    return JSONResponse(
        status_code=422,
        content={
            "code": -1,
            "message": detail,
            "data": None,
        },
    )


async def generic_exception_handler(
    request: Request,
    exc: Exception,
) -> JSONResponse:
    """处理未捕获的全局异常。"""
    logger.exception("未处理异常: path=%s", request.url.path)
    return JSONResponse(
        status_code=500,
        content={
            "code": -1,
            "message": "服务器内部错误",
            "data": None,
        },
    )


def register_exception_handlers(app: FastAPI) -> None:
    """向 FastAPI 应用注册全局异常处理器。"""
    app.add_exception_handler(BusinessException, business_exception_handler)
    app.add_exception_handler(RequestValidationError, validation_exception_handler)
    app.add_exception_handler(Exception, generic_exception_handler)
