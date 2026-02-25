# 飞行报告 API

## Endpoints

### POST /api/v1/reports/generate

**描述**: 根据任务 ID 生成飞行报告。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| missionId | string | 是 | 飞行任务 ID |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "reportId": "1234567890123456797",
    "missionId": "1234567890123456798",
    "status": "generating",
    "createdAt": "2025-02-24T10:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 70001 | 任务不存在 | missionId 无效 |
| 70002 | 报告生成中 | 该任务已有报告正在生成 |
| 70003 | 无权限操作 | 该任务不属于当前用户 |

---

### GET /api/v1/reports

**描述**: 获取飞行报告列表，支持分页。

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
        "id": "1234567890123456797",
        "missionId": "1234567890123456798",
        "missionName": "巡检任务 20250224",
        "status": "completed",
        "createdAt": "2025-02-24T10:00:00",
        "completedAt": "2025-02-24T10:05:00"
      }
    ],
    "total": 20,
    "page": 1,
    "size": 20
  }
}
```

**错误码**: 无

---

### GET /api/v1/reports/{id}

**描述**: 获取报告详情，支持在线预览。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | 是 | 报告 ID（路径参数） |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "id": "1234567890123456797",
    "missionId": "1234567890123456798",
    "missionName": "巡检任务 20250224",
    "status": "completed",
    "previewUrl": "https://storage.example.com/reports/xxx.html",
    "summary": {
      "flightDuration": 3600,
      "alertCount": 3,
      "coverageArea": 12500
    },
    "createdAt": "2025-02-24T10:00:00",
    "completedAt": "2025-02-24T10:05:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 70004 | 报告不存在 | 报告 ID 无效 |
| 70005 | 无权限查看 | 该报告不属于当前用户 |
| 70006 | 报告生成中 | 报告尚未生成完成，请稍后 |

---

### GET /api/v1/reports/{id}/download

**描述**: 下载报告 PDF 文件。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | 是 | 报告 ID（路径参数） |

**响应**: 文件流（Content-Type: application/pdf）

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 70004 | 报告不存在 | 报告 ID 无效 |
| 70005 | 无权限查看 | 该报告不属于当前用户 |
| 70006 | 报告生成中 | 报告尚未生成完成，无法下载 |
