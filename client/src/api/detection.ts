import request from './request'

export function startDetection(data: {
  session_id: string
  device_id?: string
  template_id?: string
  model_id?: string
}) {
  return request.post('/detection/start', data)
}

export function stopDetection(data: { session_id: string }) {
  return request.post('/detection/stop', data)
}

export function getDetectionStatus(sessionId: string) {
  return request.get(`/detection/status/${sessionId}`)
}

export function submitFeedback(data: { alert_id: string; is_false_alarm: boolean }) {
  return request.post('/detection/feedback', data)
}
