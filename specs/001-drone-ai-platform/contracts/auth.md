# 认证模块 API

## Endpoints

### POST /api/v1/auth/register/phone

**描述**: 使用手机号和验证码注册新用户。

**认证**: 不需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| phone | string | 是 | 手机号 |
| verifyCode | string | 是 | 短信验证码 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "userId": "1234567890123456789",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expireAt": "2025-02-24T12:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 10001 | 验证码错误 | 验证码不正确或已过期 |
| 10002 | 手机号已注册 | 该手机号已被注册 |
| 10003 | 验证码发送过于频繁 | 请稍后再试 |

---

### POST /api/v1/auth/login/phone

**描述**: 使用手机号和验证码登录。

**认证**: 不需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| phone | string | 是 | 手机号 |
| verifyCode | string | 是 | 短信验证码 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "userId": "1234567890123456789",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expireAt": "2025-02-24T12:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 10001 | 验证码错误 | 验证码不正确或已过期 |
| 10004 | 用户不存在 | 请先注册 |

---

### POST /api/v1/auth/login/wechat

**描述**: 使用微信授权码登录。

**认证**: 不需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| code | string | 是 | 微信授权码 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "userId": "1234567890123456789",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expireAt": "2025-02-24T12:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 10005 | 微信授权失败 | code 无效或已过期 |

---

### POST /api/v1/auth/login/email

**描述**: 使用邮箱和密码登录。

**认证**: 不需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| email | string | 是 | 邮箱地址 |
| password | string | 是 | 密码 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "userId": "1234567890123456789",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expireAt": "2025-02-24T12:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 10006 | 账号或密码错误 | 邮箱或密码不正确 |
| 10004 | 用户不存在 | 请先注册 |

---

### POST /api/v1/auth/sms/send

**描述**: 发送短信验证码。

**认证**: 不需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| phone | string | 是 | 手机号 |
| scene | string | 否 | 场景：register/login，默认 login |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "expireIn": 300
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 10003 | 验证码发送过于频繁 | 请 60 秒后再试 |
| 10007 | 手机号格式错误 | 手机号格式不正确 |

---

### POST /api/v1/auth/logout

**描述**: 退出登录，使当前 token 失效。

**认证**: 需要

**请求参数**: 无

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": null
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 10008 | 未登录或 token 已过期 | 需要重新登录 |

---

### GET /api/v1/auth/profile

**描述**: 获取当前登录用户信息。

**认证**: 需要

**请求参数**: 无

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "userId": "1234567890123456789",
    "nickname": "用户昵称",
    "avatar": "https://example.com/avatar.jpg",
    "phone": "138****8888",
    "email": "user@example.com",
    "createdAt": "2025-01-01T00:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 10008 | 未登录或 token 已过期 | 需要重新登录 |

---

### PUT /api/v1/auth/profile

**描述**: 更新当前用户信息。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| nickname | string | 否 | 昵称 |
| avatar | string | 否 | 头像 URL |
| email | string | 否 | 邮箱 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "userId": "1234567890123456789",
    "nickname": "新昵称",
    "avatar": "https://example.com/avatar.jpg",
    "phone": "138****8888",
    "email": "user@example.com",
    "updatedAt": "2025-02-24T10:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 10008 | 未登录或 token 已过期 | 需要重新登录 |
| 10009 | 邮箱已被使用 | 该邮箱已被其他用户绑定 |
