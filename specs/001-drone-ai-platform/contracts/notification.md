# 通知配置 API

## Endpoints

### GET /api/v1/notifications/config

**描述**: 获取当前用户的通知配置。

**认证**: 需要

**请求参数**: 无

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "channels": [
      {
        "channel": "sms",
        "enabled": true,
        "configJson": {
          "phone": "138****8888"
        }
      },
      {
        "channel": "wechat",
        "enabled": true,
        "configJson": {
          "openid": "xxx"
        }
      },
      {
        "channel": "email",
        "enabled": false,
        "configJson": {}
      }
    ],
    "updatedAt": "2025-02-24T10:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 90001 | 未登录或 token 已过期 | 需要重新登录 |

---

### PUT /api/v1/notifications/config

**描述**: 更新通知配置，支持多通道启用与配置。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| channels | array | 是 | 通道配置数组 |
| channels[].channel | string | 是 | 通道：sms/wechat/email/push |
| channels[].enabled | boolean | 是 | 是否启用 |
| channels[].configJson | object | 否 | 通道配置（如手机号、邮箱等） |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "channels": [
      {
        "channel": "sms",
        "enabled": true,
        "configJson": {"phone": "138****8888"}
      }
    ],
    "updatedAt": "2025-02-24T10:30:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 90001 | 未登录或 token 已过期 | 需要重新登录 |
| 90002 | 通道配置无效 | channel 或 configJson 格式错误 |
| 90003 | 至少保留一个通知通道 | 不能禁用所有通道 |

---

### POST /api/v1/notifications/test

**描述**: 发送测试通知，用于验证通道配置是否正确。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| channel | string | 是 | 通道：sms/wechat/email/push |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "channel": "sms",
    "sentAt": "2025-02-24T10:30:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 90001 | 未登录或 token 已过期 | 需要重新登录 |
| 90004 | 通道未配置 | 该通道未启用或未配置 |
| 90005 | 发送失败 | 测试通知发送失败，请检查配置 |
