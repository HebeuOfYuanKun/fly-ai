# 视频流 API

## Endpoints

### POST /api/v1/streams/start

**描述**: 开始视频流，可通过设备 ID 或直接传入流地址启动。

**认证**: 需要

**请求参数**:
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| deviceId | string | 否 | 设备 ID（与 streamUrl 二选一） |
| streamUrl | string | 否 | 视频流地址（与 deviceId 二选一） |

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "sessionId": "1234567890123456789",
    "deviceId": "1234567890123456788",
    "status": "active",
    "startedAt": "2025-02-24T10:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 30001 | 参数错误 | deviceId 与 streamUrl 需提供其一 |
| 30002 | 设备不存在 | 设备 ID 无效 |
| 30003 | 流地址无效 | 无法连接视频流 |
| 30004 | 已达最大并发流数 | 请先停止其他视频流 |

---

### POST /api/v1/streams/stop

**描述**: 停止指定视频流。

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
| 30005 | 会话不存在 | sessionId 无效或流已停止 |
| 30006 | 无权限操作 | 该会话不属于当前用户 |

---

### GET /api/v1/streams/{sessionId}/play-url

**描述**: 获取视频流播放地址，支持 WebRTC、FLV、HLS 等多种协议。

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
    "webrtc": "wss://stream.example.com/webrtc/1234567890123456789",
    "flv": "https://stream.example.com/live/1234567890123456789.flv",
    "hls": "https://stream.example.com/live/1234567890123456789.m3u8",
    "expireAt": "2025-02-24T11:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 30005 | 会话不存在 | sessionId 无效或流已停止 |
| 30006 | 无权限操作 | 该会话不属于当前用户 |
| 30007 | 流未就绪 | 视频流正在启动中，请稍后重试 |

---

### POST /api/v1/streams/screenshot

**描述**: 截取当前视频流画面。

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
    "url": "https://storage.example.com/screenshots/20250224100000_abc123.jpg",
    "capturedAt": "2025-02-24T10:00:00"
  }
}
```

**错误码**:
| code | message | 说明 |
|------|---------|------|
| 30005 | 会话不存在 | sessionId 无效或流已停止 |
| 30006 | 无权限操作 | 该会话不属于当前用户 |
| 30008 | 截图失败 | 视频流异常或暂时不可用 |

---

### GET /api/v1/streams/active

**描述**: 获取当前用户所有活跃的视频流列表。

**认证**: 需要

**请求参数**: 无

**响应示例**:
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "records": [
      {
        "sessionId": "1234567890123456789",
        "deviceId": "1234567890123456788",
        "deviceName": "大疆 Mavic 3",
        "status": "active",
        "startedAt": "2025-02-24T10:00:00"
      }
    ],
    "total": 1
  }
}
```

**错误码**: 无
