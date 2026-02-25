from __future__ import annotations

import datetime

from pydantic import BaseModel


class RegisterPhoneRequest(BaseModel):
    """手机号注册请求。"""

    phone: str
    verify_code: str
    nickname: str | None = None


class LoginPhoneRequest(BaseModel):
    """手机号登录请求。"""

    phone: str
    verify_code: str


class LoginEmailRequest(BaseModel):
    """邮箱密码登录请求。"""

    email: str
    password: str


class LoginWechatRequest(BaseModel):
    """微信登录请求。"""

    code: str


class SendSmsRequest(BaseModel):
    """发送短信验证码请求。"""

    phone: str


class TokenResponse(BaseModel):
    """令牌响应。"""

    access_token: str
    token_type: str = "bearer"


class UserProfileResponse(BaseModel):
    """用户信息响应。"""

    id: str
    nickname: str
    avatar_url: str | None
    phone: str | None
    email: str | None
    role: int
    status: int
    last_login_time: datetime.datetime | None
    created_at: datetime.datetime

    model_config = {"from_attributes": True}


class UpdateProfileRequest(BaseModel):
    """更新用户信息请求。"""

    nickname: str | None = None
    avatar_url: str | None = None
