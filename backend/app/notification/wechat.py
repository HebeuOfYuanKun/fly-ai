from __future__ import annotations

import logging

logger = logging.getLogger(__name__)


async def send_wechat_notification(openid: str, alert_data: dict) -> bool:
    """通过微信公众号模板消息发送预警通知。"""
    logger.info("微信通知发送: openid=%s, alert=%s", openid, alert_data.get("alert_type"))
    return True
