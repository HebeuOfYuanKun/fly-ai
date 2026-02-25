import request from './request'

export function generateReport(data: { mission_id: string }) {
  return request.post('/reports/generate', data)
}

export function getReports(params: any) {
  return request.get('/reports', { params })
}

export function getReport(id: string) {
  return request.get(`/reports/${id}`)
}

export function downloadReport(id: string) {
  return request.get(`/reports/${id}/download`)
}
