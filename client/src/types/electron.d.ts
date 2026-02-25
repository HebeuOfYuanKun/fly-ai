export interface ElectronAPI {
  sendNotification: (title: string, body: string) => Promise<void>
  saveScreenshot: (dataUrl: string, filename: string) => Promise<void>
  getAlertStore: () => Promise<unknown>
  saveAlert: (alert: unknown) => Promise<void>
  syncAlerts: () => Promise<{ unsynced: unknown[]; count: number }>
  markAlertsSynced: (ids: string[]) => Promise<{ success: boolean }>
  isElectron: boolean
}

declare global {
  interface Window {
    electronAPI?: ElectronAPI
  }
}
