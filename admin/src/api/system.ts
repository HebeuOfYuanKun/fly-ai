import request from './request'

export interface SystemSettings {
  max_storage_gb: number
  auto_cleanup_enabled: boolean
  notification_channels: string[]
}

export function getSystemSettings() {
  return request.get('/admin/settings')
}

export function saveSystemSettings(data: SystemSettings) {
  return request.put('/admin/settings', data)
}
