import request from './request'

export interface AlertRecordForSync {
  deviceId: string
  alertType: string
  alertLevel: number
  occurredAt: string
  snapshotUrl?: string
  videoUrl?: string
  gps?: { lat: number; lng: number }
  extra?: Record<string, unknown>
}

export function syncAlerts(alertRecords: AlertRecordForSync[]) {
  return request.post('/alerts/sync', { alertRecords })
}

export function getAlerts(params: any) {
  return request.get('/alerts', { params })
}

export function getAlertDetail(id: string) {
  return request.get(`/alerts/${id}`)
}

export function getAlertStatistics(params?: any) {
  return request.get('/alerts/statistics', { params })
}

export function exportAlerts(params: any) {
  return request.get('/alerts/export', { params, responseType: 'blob' })
}
