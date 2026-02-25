import request from './request'

export interface TemplateListParams {
  page?: number
  size?: number
  status?: number | null
}

export function getTemplateList(params: TemplateListParams) {
  return request.get('/templates', { params })
}

export function deleteTemplate(templateId: string) {
  return request.delete(`/templates/${templateId}`)
}

export function updateTemplateStatus(templateId: string, status: number, version: number) {
  return request.put(`/templates/${templateId}`, { status, version })
}
