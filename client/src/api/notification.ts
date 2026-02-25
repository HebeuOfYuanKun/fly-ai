import request from './request'

export function getNotificationConfig() {
  return request.get('/notifications/config')
}

export function updateNotificationConfig(data: { channels: any[] }) {
  return request.put('/notifications/config', data)
}

export function sendTestNotification(data: { channel: string }) {
  return request.post('/notifications/test', data)
}
