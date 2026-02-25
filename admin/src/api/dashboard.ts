import request from './request'

export function getDashboardStats() {
  return request.get('/admin/dashboard/stats')
}

export function getRecentAlerts() {
  return request.get('/admin/dashboard/recent-alerts')
}
