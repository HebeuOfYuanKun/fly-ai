# 检测模板 API

## Endpoints

### POST /api/v1/templates

**描述**: 创建检测模板，定义识别目标和预警规则。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| name | string | 是 | 模板名称 |
| description | string | 否 | 模板描述 |
| targets | array | 否 | 识别目标列表 |
| alertRules | array | 否 | 预警规则列表 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "id": "1234567890123456790",
    "name": "入侵检测模板",
    "description": "检测人员入侵",
    "version": 1,
    "targets": [],
    "alertRules": [],
    "createdAt": "2025-02-24T10:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 60001 | 模板名称不能为空 | 请填写模板名称 |
| 60002 | 模板数量超限 | 已达最大模板数量 |

---

### GET /api/v1/templates

**描述**: 获取检测模板列表，支持分页。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| page | int | 否 | 页码，默认 1 |
| size | int | 否 | 每页条数，默认 20 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "records": [
      {
        "id": "1234567890123456790",
        "name": "入侵检测模板",
        "description": "检测人员入侵",
        "version": 1,
        "targetCount": 3,
        "alertRuleCount": 2,
        "createdAt": "2025-02-24T10:00:00"
      }
    ],
    "total": 5,
    "page": 1,
    "size": 20
  }
}
```

**错误码**: 无

---

### GET /api/v1/templates/{id}

**描述**: 获取模板详情，包含 targets 和 alertRules 完整配置。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | 是 | 模板 ID（路径参数） |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "id": "1234567890123456790",
    "name": "入侵检测模板",
    "description": "检测人员入侵",
    "version": 1,
    "targets": [
      {
        "targetType": "person",
        "confidence": 0.8,
        "config": {}
      }
    ],
    "alertRules": [
      {
        "ruleType": "enter_zone",
        "zone": [[0, 0], [100, 100]],
        "config": {}
      }
    ],
    "createdAt": "2025-02-24T10:00:00",
    "updatedAt": "2025-02-24T10:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 60003 | 模板不存在 | 模板 ID 无效 |
| 60004 | 无权限查看 | 该模板不属于当前用户 |

---

### PUT /api/v1/templates/{id}

**描述**: 更新模板，需传 version 字段做乐观锁控制。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | 是 | 模板 ID（路径参数） |
| version | int | 是 | 当前版本号（乐观锁） |
| name | string | 否 | 模板名称 |
| description | string | 否 | 模板描述 |
| targets | array | 否 | 识别目标列表 |
| alertRules | array | 否 | 预警规则列表 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "id": "1234567890123456790",
    "name": "入侵检测模板 v2",
    "version": 2,
    "updatedAt": "2025-02-24T10:30:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 60003 | 模板不存在 | 模板 ID 无效 |
| 60004 | 无权限操作 | 该模板不属于当前用户 |
| 60005 | 版本冲突 | 模板已被他人修改，请刷新后重试 |

---

### DELETE /api/v1/templates/{id}

**描述**: 删除检测模板。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | 是 | 模板 ID（路径参数） |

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
| 60003 | 模板不存在 | 模板 ID 无效 |
| 60004 | 无权限操作 | 该模板不属于当前用户 |
| 60006 | 模板正在使用中 | 有检测任务正在使用该模板 |

---

### POST /api/v1/templates/{id}/targets

**描述**: 为模板添加识别目标。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | 是 | 模板 ID（路径参数） |
| targetType | string | 是 | 目标类型 |
| confidence | float | 否 | 置信度阈值（0-1） |
| config | object | 否 | 目标配置 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "targetId": "1234567890123456795",
    "targetType": "person",
    "confidence": 0.8,
    "createdAt": "2025-02-24T10:30:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 60003 | 模板不存在 | 模板 ID 无效 |
| 60004 | 无权限操作 | 该模板不属于当前用户 |
| 60007 | 目标类型无效 | targetType 不支持 |

---

### POST /api/v1/templates/{id}/alert-rules

**描述**: 为模板添加预警规则。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | 是 | 模板 ID（路径参数） |
| ruleType | string | 是 | 规则类型 |
| zone | array | 否 | 检测区域坐标 |
| config | object | 否 | 规则配置 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "ruleId": "1234567890123456796",
    "ruleType": "enter_zone",
    "createdAt": "2025-02-24T10:30:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 60003 | 模板不存在 | 模板 ID 无效 |
| 60004 | 无权限操作 | 该模板不属于当前用户 |
| 60008 | 规则类型无效 | ruleType 不支持 |
