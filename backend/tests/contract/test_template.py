from __future__ import annotations

import pytest


@pytest.mark.asyncio
async def test_list_templates(client, auth_headers):
    """检测模板列表接口契约测试。"""
    resp = await client.get("/api/v1/templates", headers=auth_headers)
    assert resp.status_code == 200


@pytest.mark.asyncio
async def test_create_template(client, auth_headers):
    """创建检测模板接口契约测试。"""
    resp = await client.post(
        "/api/v1/templates",
        json={"name": "测试模板", "description": "用于测试"},
        headers=auth_headers,
    )
    assert resp.status_code == 200
