# AI 模型管理 API

## Endpoints

### POST /api/v1/models/upload

**描述**: 上传 AI 模型文件（multipart 表单）。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| file | file | 是 | 模型文件（multipart） |
| name | string | 是 | 模型名称 |
| version | string | 是 | 模型版本号 |
| description | string | 否 | 模型描述 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "id": "1234567890123456799",
    "name": "yolov8-intrusion",
    "version": "1.0.0",
    "status": "validating",
    "fileSize": 52428800,
    "createdAt": "2025-02-24T10:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 80001 | 文件格式不支持 | 仅支持 .onnx、.pt、.engine 等格式 |
| 80002 | 文件过大 | 单文件最大 500MB |
| 80003 | 版本已存在 | 该名称+版本组合已存在 |
| 80004 | 模型数量超限 | 已达最大模型数量 |

---

### GET /api/v1/models

**描述**: 获取模型列表，支持分页和筛选。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| page | int | 否 | 页码，默认 1 |
| size | int | 否 | 每页条数，默认 20 |
| status | string | 否 | 筛选：validating/active/archived |
| name | string | 否 | 按名称模糊搜索 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "records": [
      {
        "id": "1234567890123456799",
        "name": "yolov8-intrusion",
        "version": "1.0.0",
        "status": "active",
        "fileSize": 52428800,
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

### GET /api/v1/models/{id}

**描述**: 获取模型详情。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | 是 | 模型 ID（路径参数） |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "id": "1234567890123456799",
    "name": "yolov8-intrusion",
    "version": "1.0.0",
    "description": "入侵检测模型",
    "status": "active",
    "fileSize": 52428800,
    "validationStatus": "passed",
    "createdAt": "2025-02-24T10:00:00",
    "updatedAt": "2025-02-24T10:30:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 80005 | 模型不存在 | 模型 ID 无效 |
| 80006 | 无权限查看 | 该模型不属于当前用户 |

---

### PUT /api/v1/models/{id}/activate

**描述**: 启用模型，使其可用于 AI 检测。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | 是 | 模型 ID（路径参数） |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "id": "1234567890123456799",
    "status": "active",
    "activatedAt": "2025-02-24T10:30:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 80005 | 模型不存在 | 模型 ID 无效 |
| 80006 | 无权限操作 | 该模型不属于当前用户 |
| 80007 | 校验未通过 | 模型校验失败，无法启用 |
| 80008 | 模型已启用 | 模型已处于启用状态 |

---

### PUT /api/v1/models/{id}/archive

**描述**: 归档模型，归档后不可用于新检测任务。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | 是 | 模型 ID（路径参数） |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "id": "1234567890123456799",
    "status": "archived",
    "archivedAt": "2025-02-24T11:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 80005 | 模型不存在 | 模型 ID 无效 |
| 80006 | 无权限操作 | 该模型不属于当前用户 |
| 80009 | 模型正在使用中 | 有检测任务正在使用该模型 |

---

### GET /api/v1/models/{id}/validation-status

**描述**: 获取模型校验状态（上传后的校验进度与结果）。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | 是 | 模型 ID（路径参数） |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "id": "1234567890123456799",
    "status": "passed",
    "progress": 100,
    "message": "校验通过",
    "validatedAt": "2025-02-24T10:15:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 80005 | 模型不存在 | 模型 ID 无效 |
| 80006 | 无权限查看 | 该模型不属于当前用户 |
