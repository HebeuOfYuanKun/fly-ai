import request from './request'

export function loginByEmail(email: string, password: string) {
  return request.post('/auth/login/email', { email, password })
}

export function getProfile() {
  return request.get('/auth/profile')
}

export function logout() {
  return request.post('/auth/logout')
}
