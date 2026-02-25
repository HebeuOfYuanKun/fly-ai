import request from './request'

export function getTemplates(params: any) {
  return request.get('/templates', { params })
}

export function getTemplate(id: string) {
  return request.get(`/templates/${id}`)
}

export function createTemplate(data: { name: string; description?: string }) {
  return request.post('/templates', data)
}

export function updateTemplate(id: string, data: { name?: string; description?: string; version: number }) {
  return request.put(`/templates/${id}`, data)
}

export function deleteTemplate(id: string) {
  return request.delete(`/templates/${id}`)
}

export function addTarget(templateId: string, data: {
  target_label: string
  confidence_threshold?: number
  is_alert_target?: number
}) {
  return request.post(`/templates/${templateId}/targets`, data)
}

export function removeTarget(templateId: string, targetId: string) {
  return request.delete(`/templates/${templateId}/targets/${targetId}`)
}

export function addAlertRule(templateId: string, data: {
  rule_name: string
  rule_condition: Record<string, any>
  alert_level?: number
}) {
  return request.post(`/templates/${templateId}/alert-rules`, data)
}

export function removeAlertRule(templateId: string, ruleId: string) {
  return request.delete(`/templates/${templateId}/alert-rules/${ruleId}`)
}
