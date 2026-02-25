import request from './request'

export interface UserListParams {
  page?: number
  size?: number
  role?: number | null
  status?: number | null
}

export function getUserList(params: UserListParams) {
  return request.get('/admin/users', { params })
}

export function updateUserStatus(userId: string, status: number) {
  return request.put(`/admin/users/${userId}/status`, { status })
}
