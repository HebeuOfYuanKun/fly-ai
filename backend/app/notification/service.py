from __future__ import annotations

import logging
from typing import Any

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.error_codes import ErrorCode
from app.common.exceptions import BusinessException
from app.notification.email import send_email_notification
from app.notification.models import NotificationConfig
from app.notification.schemas import (
    ChannelConfig,
    NotificationConfigResponse,
    UpdateConfigRequest,
)
from app.notification.sms import send_sms_notification
from app.notification.wechat import send_wechat_notification

logger = logging.getLogger(__name__)

DEFAULT_CHANNELS = ["WECHAT", "SMS", "EMAIL"]


async def get_config(db: AsyncSession, user_id: int) -> NotificationConfigResponse:
    """获取用户通知配置，不存在时创建默认配置。"""
    stmt = select(NotificationConfig).where(NotificationConfig.user_id == user_id)
    result = await db.execute(stmt)
    configs = list(result.scalars().all())

    existing_channels = {c.channel for c in configs}
    for channel in DEFAULT_CHANNELS:
        if channel not in existing_channels:
            nc = NotificationConfig(
                user_id=user_id,
                channel=channel,
                enabled=1,
            )
            db.add(nc)
            configs.append(nc)

    await db.flush()

    return NotificationConfigResponse(
        channels=[
            ChannelConfig(
                channel=c.channel,
                enabled=c.enabled == 1,
                config_json=c.config_json,
            )
            for c in configs
        ]
    )


async def update_config(
    db: AsyncSession,
    user_id: int,
    data: UpdateConfigRequest,
) -> NotificationConfigResponse:
    """更新用户通知配置（upsert）。"""
    for item in data.channels:
        stmt = select(NotificationConfig).where(
            NotificationConfig.user_id == user_id,
            NotificationConfig.channel == item.channel,
        )
        result = await db.execute(stmt)
        config = result.scalar_one_or_none()

        if config is None:
            config = NotificationConfig(
                user_id=user_id,
                channel=item.channel,
            )
            db.add(config)

        config.enabled = 1 if item.enabled else 0
        config.config_json = item.config_json

    await db.flush()
    return await get_config(db, user_id)


async def dispatch_alert(
    db: AsyncSession,
    user_id: int,
    alert_data: dict[str, Any],
) -> dict[str, bool]:
    """根据用户配置将预警分发到各已启用渠道。"""
    stmt = select(NotificationConfig).where(
        NotificationConfig.user_id == user_id,
        NotificationConfig.enabled == 1,
    )
    result = await db.execute(stmt)
    configs = list(result.scalars().all())

    results: dict[str, bool] = {}
    for config in configs:
        try:
            success = await _send_to_channel(config, alert_data)
            results[config.channel] = success
        except Exception:
            logger.exception("通知发送失败: channel=%s, user_id=%d", config.channel, user_id)
            results[config.channel] = False

    return results


async def send_test_notification(
    db: AsyncSession,
    user_id: int,
    channel: str,
) -> bool:
    """发送测试通知到指定渠道。"""
    stmt = select(NotificationConfig).where(
        NotificationConfig.user_id == user_id,
        NotificationConfig.channel == channel,
    )
    result = await db.execute(stmt)
    config = result.scalar_one_or_none()

    if config is None:
        raise BusinessException(ErrorCode.NOTIFICATION_CHANNEL_INVALID)

    test_data = {
        "alert_type": "测试通知",
        "message": "这是一条测试通知，请确认您已收到。",
        "time": "now",
    }
    return await _send_to_channel(config, test_data)


async def _send_to_channel(
    config: NotificationConfig,
    alert_data: dict[str, Any],
) -> bool:
    """根据渠道类型分发通知。"""
    cfg = config.config_json or {}

    if config.channel == "WECHAT":
        openid = cfg.get("openid", "")
        return await send_wechat_notification(openid, alert_data)
    elif config.channel == "SMS":
        phone = cfg.get("phone", "")
        return await send_sms_notification(phone, alert_data)
    elif config.channel == "EMAIL":
        email = cfg.get("email", "")
        return await send_email_notification(email, alert_data)
    else:
        logger.warning("未知通知渠道: %s", config.channel)
        return False
