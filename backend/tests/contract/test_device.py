from __future__ import annotations

import pytest


@pytest.mark.asyncio
async def test_create_device(client, auth_headers):
    """创建设备接口契约测试。"""
    resp = await client.post(
        "/api/v1/devices",
        json={
            "device_type": 1,
            "name": "测试无人机",
            "serial_number": "SN-TEST-001",
        },
        headers=auth_headers,
    )
    assert resp.status_code == 200


@pytest.mark.asyncio
async def test_list_devices(client, auth_headers):
    """设备列表接口契约测试。"""
    resp = await client.get("/api/v1/devices", headers=auth_headers)
    assert resp.status_code == 200


@pytest.mark.asyncio
async def test_list_devices_unauthorized(client):
    """未授权访问设备列表应返回 401/403/422。"""
    resp = await client.get("/api/v1/devices")
    assert resp.status_code in (401, 403, 422)
