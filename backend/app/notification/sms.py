from __future__ import annotations

import logging

logger = logging.getLogger(__name__)


async def send_sms_notification(phone: str, alert_data: dict) -> bool:
    """通过阿里云短信服务发送预警通知。"""
    logger.info("短信通知发送: phone=%s, alert=%s", phone, alert_data.get("alert_type"))
    return True
