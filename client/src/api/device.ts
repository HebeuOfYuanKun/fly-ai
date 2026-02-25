import request from './request'

export function createDevice(data: any) {
  return request.post('/devices', data)
}

export function getDevices(params: any) {
  return request.get('/devices', { params })
}

export function getDevice(id: string) {
  return request.get(`/devices/${id}`)
}

export function updateDevice(id: string, data: any) {
  return request.put(`/devices/${id}`, data)
}

export function deleteDevice(id: string) {
  return request.delete(`/devices/${id}`)
}

export function updateDeviceStatus(id: string, data: any) {
  return request.put(`/devices/${id}/status`, data)
}

export function testStream(data: { stream_url: string }) {
  return request.post('/devices/test-stream', data)
}
