import { ipcMain, Notification } from 'electron'
import Store from 'electron-store'

interface LocalAlert {
  id: string
  device_id?: string
  alert_type: string
  alert_level: number
  confidence: number
  latitude?: number
  longitude?: number
  snapshot_url?: string
  alert_time: string
  synced: boolean
}

const alertStore = new Store<{ alerts: LocalAlert[] }>({
  name: 'fly-ai-alerts',
  defaults: { alerts: [] },
})

ipcMain.handle('save-alert', async (_event, alert: LocalAlert) => {
  const alerts = alertStore.get('alerts', [])
  alerts.push({ ...alert, synced: false })
  alertStore.set('alerts', alerts)

  new Notification({
    title: '⚠ 预警通知',
    body: `检测到 ${alert.alert_type}（置信度 ${(alert.confidence * 100).toFixed(0)}%）`,
  }).show()

  return { success: true }
})

ipcMain.handle('get-alert-store', async () => {
  return alertStore.get('alerts', [])
})

ipcMain.handle('sync-alerts', async () => {
  const alerts = alertStore.get('alerts', [])
  const unsynced = alerts.filter((a) => !a.synced)
  return { unsynced, count: unsynced.length }
})

ipcMain.handle('mark-alerts-synced', async (_event, ids: string[]) => {
  const alerts = alertStore.get('alerts', [])
  const idSet = new Set(ids)
  const updated = alerts.map((a) => (idSet.has(a.id) ? { ...a, synced: true } : a))
  alertStore.set('alerts', updated)
  return { success: true }
})
