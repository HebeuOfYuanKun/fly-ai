# AI 检测 API

## Endpoints

### POST /api/v1/detection/start

**描述**: 启动 AI 检测，对指定视频流进行目标识别与预警。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| sessionId | string | 是 | 视频流会话 ID |
| templateId | string | 是 | 检测模板 ID |
| modelId | string | 否 | AI 模型 ID（不传则使用模板默认模型） |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "sessionId": "1234567890123456789",
    "templateId": "1234567890123456790",
    "modelId": "1234567890123456791",
    "status": "running",
    "startedAt": "2025-02-24T10:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 40001 | 会话不存在 | sessionId 无效或视频流已停止 |
| 40002 | 模板不存在 | templateId 无效 |
| 40003 | 模型不存在或未启用 | modelId 无效或模型已归档 |
| 40004 | 检测已在进行中 | 该会话已有检测任务运行 |
| 40005 | 无权限操作 | 会话/模板/模型不属于当前用户 |

---

### POST /api/v1/detection/stop

**描述**: 停止指定视频流的 AI 检测。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| sessionId | string | 是 | 视频流会话 ID |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "sessionId": "1234567890123456789",
    "status": "stopped",
    "stoppedAt": "2025-02-24T10:30:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 40001 | 会话不存在 | sessionId 无效 |
| 40006 | 检测未运行 | 该会话没有正在进行的检测任务 |
| 40005 | 无权限操作 | 该会话不属于当前用户 |

---

### GET /api/v1/detection/status/{sessionId}

**描述**: 获取指定视频流的 AI 检测状态。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| sessionId | string | 是 | 视频流会话 ID（路径参数） |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "sessionId": "1234567890123456789",
    "templateId": "1234567890123456790",
    "modelId": "1234567890123456791",
    "status": "running",
    "startedAt": "2025-02-24T10:00:00",
    "detectionCount": 156,
    "alertCount": 3
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 40001 | 会话不存在 | sessionId 无效 |
| 40005 | 无权限操作 | 该会话不属于当前用户 |

---

### POST /api/v1/detection/feedback

**描述**: 标记预警为误报或确认，用于模型优化。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| alertId | string | 是 | 预警记录 ID |
| isFalseAlarm | boolean | 是 | true=误报，false=确认有效 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "alertId": "1234567890123456792",
    "isFalseAlarm": true,
    "updatedAt": "2025-02-24T10:30:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 40007 | 预警不存在 | alertId 无效 |
| 40005 | 无权限操作 | 该预警不属于当前用户 |
| 40008 | 已反馈 | 该预警已标记过，不可重复反馈 |
