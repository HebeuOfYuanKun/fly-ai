import request from './request'

export interface ModelListParams {
  page?: number
  size?: number
  status?: string
}

export function getModelList(params: ModelListParams) {
  return request.get('/admin/models', { params })
}

export function reviewModel(modelId: string, action: 'approve' | 'reject', reason?: string) {
  return request.put(`/admin/models/${modelId}/review`, { action, reason })
}
