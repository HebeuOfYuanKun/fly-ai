import { contextBridge, ipcRenderer } from 'electron'

contextBridge.exposeInMainWorld('electronAPI', {
  sendNotification: (title: string, body: string) =>
    ipcRenderer.invoke('show-notification', { title, body }),
  saveScreenshot: (dataUrl: string, filename: string) =>
    ipcRenderer.invoke('save-screenshot', { dataUrl, filename }),
  getAlertStore: () => ipcRenderer.invoke('get-alert-store'),
  saveAlert: (alert: unknown) => ipcRenderer.invoke('save-alert', alert),
  syncAlerts: () => ipcRenderer.invoke('sync-alerts'),
  markAlertsSynced: (ids: string[]) => ipcRenderer.invoke('mark-alerts-synced', ids),
  isElectron: true,
})
