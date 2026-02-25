# 预警管理 API

## Endpoints

### POST /api/v1/alerts/sync

**描述**: 批量上传本地预警记录（如离线设备产生的预警）。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| alertRecords | array | 是 | 预警记录数组 |
| alertRecords[].deviceId | string | 是 | 设备 ID |
| alertRecords[].alertType | string | 是 | 预警类型 |
| alertRecords[].alertLevel | int | 是 | 预警等级 |
| alertRecords[].occurredAt | string | 是 | 发生时间，ISO 8601 |
| alertRecords[].snapshotUrl | string | 否 | 截图 URL |
| alertRecords[].videoUrl | string | 否 | 视频片段 URL |
| alertRecords[].gps | object | 否 | GPS 信息 {lat, lng} |
| alertRecords[].extra | object | 否 | 扩展信息 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "synced": 5,
    "failed": 0,
    "ids": ["1234567890123456792", "1234567890123456793"]
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 50001 | 参数错误 | alertRecords 为空或格式不正确 |
| 50002 | 设备不存在 | 部分 deviceId 无效 |
| 50003 | 单次同步数量超限 | 单次最多 100 条 |

---

### GET /api/v1/alerts

**描述**: 获取预警记录列表，支持分页和多种筛选条件。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| page | int | 否 | 页码，默认 1 |
| size | int | 否 | 每页条数，默认 20 |
| deviceId | string | 否 | 按设备筛选 |
| alertType | string | 否 | 按预警类型筛选 |
| alertLevel | int | 否 | 按预警等级筛选 |
| startTime | string | 否 | 开始时间，ISO 8601 |
| endTime | string | 否 | 结束时间，ISO 8601 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "records": [
      {
        "id": "1234567890123456792",
        "deviceId": "1234567890123456789",
        "deviceName": "大疆 Mavic 3",
        "alertType": "intrusion",
        "alertLevel": 2,
        "occurredAt": "2025-02-24T10:15:00",
        "snapshotUrl": "https://storage.example.com/alerts/xxx.jpg",
        "isFalseAlarm": false
      }
    ],
    "total": 100,
    "page": 1,
    "size": 20
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 50004 | 参数错误 | 时间格式或分页参数不合法 |

---

### GET /api/v1/alerts/{id}

**描述**: 获取预警详情，包含截图 URL、视频片段 URL、GPS 等完整信息。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | 是 | 预警 ID（路径参数） |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "id": "1234567890123456792",
    "deviceId": "1234567890123456789",
    "deviceName": "大疆 Mavic 3",
    "alertType": "intrusion",
    "alertLevel": 2,
    "occurredAt": "2025-02-24T10:15:00",
    "snapshotUrl": "https://storage.example.com/alerts/xxx.jpg",
    "videoUrl": "https://storage.example.com/alerts/xxx.mp4",
    "gps": {
      "lat": 31.2304,
      "lng": 121.4737
    },
    "isFalseAlarm": false,
    "extra": {},
    "createdAt": "2025-02-24T10:15:01"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 50005 | 预警不存在 | 预警 ID 无效 |
| 50006 | 无权限查看 | 该预警不属于当前用户 |

---

### GET /api/v1/alerts/export

**描述**: 按筛选条件导出预警数据，返回文件下载。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| deviceId | string | 否 | 按设备筛选 |
| alertType | string | 否 | 按预警类型筛选 |
| alertLevel | int | 否 | 按预警等级筛选 |
| startTime | string | 否 | 开始时间，ISO 8601 |
| endTime | string | 否 | 结束时间，ISO 8601 |
| format | string | 否 | 导出格式：csv/excel，默认 csv |

**响应**: 文件流（Content-Type: text/csv 或 application/vnd.openxmlformats-officedocument.spreadsheetml.sheet）

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 50007 | 导出数据量超限 | 单次导出最多 10000 条 |
| 50008 | 时间范围过大 | 请缩小时间范围 |

---

### GET /api/v1/alerts/statistics

**描述**: 获取预警统计，支持按类型、等级、时间段聚合。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| startTime | string | 否 | 统计开始时间，ISO 8601 |
| endTime | string | 否 | 统计结束时间，ISO 8601 |
| groupBy | string | 否 | 分组维度：type/level/day，默认 type |
| deviceId | string | 否 | 按设备筛选 |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "total": 256,
    "byType": [
      {"alertType": "intrusion", "count": 120},
      {"alertType": "fire", "count": 86}
    ],
    "byLevel": [
      {"alertLevel": 1, "count": 50},
      {"alertLevel": 2, "count": 180}
    ]
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 50004 | 参数错误 | 时间格式或 groupBy 不合法 |
