import request from './request'

export function startStream(data: any) {
  return request.post('/streams/start', data)
}

export function stopStream(data: any) {
  return request.post('/streams/stop', data)
}

export function getPlayUrls(sessionId: string) {
  return request.get(`/streams/${sessionId}/play-url`)
}

export function takeScreenshot(data: any) {
  return request.post('/streams/screenshot', data)
}

export function getActiveStreams() {
  return request.get('/streams/active')
}
