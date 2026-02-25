import request from './request'

export function createMission(data: { device_id: string; template_id?: string; model_id?: string }) {
  return request.post('/missions', data)
}

export function getMissions(params: any) {
  return request.get('/missions', { params })
}

export function getMission(id: string) {
  return request.get(`/missions/${id}`)
}

export function startMission(id: string) {
  return request.put(`/missions/${id}/start`)
}

export function completeMission(id: string) {
  return request.put(`/missions/${id}/complete`)
}
