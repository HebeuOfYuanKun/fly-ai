import request from './request'

export function uploadModel(data: FormData) {
  return request.post('/models/upload', data, {
    headers: { 'Content-Type': 'multipart/form-data' },
    timeout: 300000,
  })
}

export function getModels(params: Record<string, any>) {
  return request.get('/models', { params })
}

export function getModel(id: string) {
  return request.get(`/models/${id}`)
}

export function activateModel(id: string) {
  return request.put(`/models/${id}/activate`)
}

export function archiveModel(id: string) {
  return request.put(`/models/${id}/archive`)
}

export function getValidationStatus(id: string) {
  return request.get(`/models/${id}/validation-status`)
}
