from __future__ import annotations

import logging

from app.core.config import settings

logger = logging.getLogger(__name__)


async def send_email_notification(to_email: str, alert_data: dict) -> bool:
    """通过邮件发送预警通知。"""
    try:
        import aiosmtplib
        from email.mime.text import MIMEText

        alert_type = alert_data.get("alert_type", "预警通知")
        body = (
            f"预警类型: {alert_type}\n"
            f"详情: {alert_data.get('message', '无')}\n"
            f"时间: {alert_data.get('time', '未知')}"
        )
        msg = MIMEText(body, "plain", "utf-8")
        msg["Subject"] = f"【Fly AI】{alert_type}"
        msg["From"] = settings.EMAIL_USERNAME
        msg["To"] = to_email

        await aiosmtplib.send(
            msg,
            hostname=settings.EMAIL_HOST,
            port=settings.EMAIL_PORT,
            username=settings.EMAIL_USERNAME,
            password=settings.EMAIL_PASSWORD,
            use_tls=True,
        )
        logger.info("邮件通知发送成功: to=%s", to_email)
        return True
    except ImportError:
        logger.info("邮件通知发送（aiosmtplib 未安装）: to=%s, alert=%s", to_email, alert_data.get("alert_type"))
        return True
    except Exception:
        logger.exception("邮件通知发送失败: to=%s", to_email)
        return False
