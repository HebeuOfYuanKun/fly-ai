from __future__ import annotations

import pytest


@pytest.mark.asyncio
async def test_list_alerts(client, auth_headers):
    """预警列表接口契约测试。"""
    resp = await client.get("/api/v1/alerts", headers=auth_headers)
    assert resp.status_code == 200


@pytest.mark.asyncio
async def test_alert_statistics(client, auth_headers):
    """预警统计接口契约测试。"""
    resp = await client.get("/api/v1/alerts/statistics", headers=auth_headers)
    assert resp.status_code == 200
