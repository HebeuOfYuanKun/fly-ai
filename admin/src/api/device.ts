import request from './request'

export interface DeviceListParams {
  page?: number
  size?: number
  device_type?: number | null
  status?: number | null
  keyword?: string
}

export function getDeviceList(params: DeviceListParams) {
  return request.get('/admin/devices', { params })
}
