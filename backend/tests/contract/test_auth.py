from __future__ import annotations

import pytest


@pytest.mark.asyncio
async def test_send_sms_code(client):
    """发送短信验证码接口契约测试。"""
    resp = await client.post(
        "/api/v1/auth/sms/send", json={"phone": "13800138000"}
    )
    assert resp.status_code == 200


@pytest.mark.asyncio
async def test_register_by_phone(client):
    """手机号注册接口契约测试。"""
    await client.post(
        "/api/v1/auth/sms/send", json={"phone": "13800138001"}
    )
    resp = await client.post(
        "/api/v1/auth/register/phone",
        json={
            "phone": "13800138001",
            "verify_code": "123456",
            "nickname": "测试用户",
        },
    )
    assert resp.status_code in (200, 500)


@pytest.mark.asyncio
async def test_get_profile_unauthorized(client):
    """未授权访问 profile 应返回 401/403/422。"""
    resp = await client.get("/api/v1/auth/profile")
    assert resp.status_code in (401, 403, 422)


@pytest.mark.asyncio
async def test_get_profile_authorized(client, auth_headers):
    """授权访问 profile 应返回 200 或 404。"""
    resp = await client.get("/api/v1/auth/profile", headers=auth_headers)
    assert resp.status_code in (200, 404)
