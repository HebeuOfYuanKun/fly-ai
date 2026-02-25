import { ref, onUnmounted } from 'vue'

export interface AlertPayload {
  id?: string
  alert_type?: string
  alert_level?: number
  confidence?: number
  latitude?: number
  longitude?: number
  snapshot_url?: string
  alert_time?: string
  [key: string]: unknown
}

export function useAlertWebSocket() {
  const alerts = ref<AlertPayload[]>([])
  const connected = ref(false)
  let ws: WebSocket | null = null

  function connect() {
    const protocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:'
    const host = window.location.host
    ws = new WebSocket(`${protocol}//${host}/ws/alerts`)

    ws.onopen = () => {
      connected.value = true
    }
    ws.onclose = () => {
      connected.value = false
    }
    ws.onmessage = (event) => {
      const alert = JSON.parse(event.data) as AlertPayload
      alerts.value.unshift(alert)
      if (alerts.value.length > 50) alerts.value.pop()
    }
  }

  function disconnect() {
    ws?.close()
    ws = null
    connected.value = false
  }

  onUnmounted(() => {
    disconnect()
  })

  return { alerts, connected, connect, disconnect }
}
