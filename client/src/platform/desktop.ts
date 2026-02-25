
export function isDesktop(): boolean {
  return !!window.electronAPI?.isElectron
}

export async function showNotification(title: string, body: string): Promise<void> {
  if (isDesktop()) {
    await window.electronAPI!.sendNotification(title, body)
  }
}

export async function saveScreenshot(dataUrl: string, filename: string): Promise<void> {
  if (isDesktop()) {
    await window.electronAPI!.saveScreenshot(dataUrl, filename)
  }
}

export async function saveAlertLocally(alert: unknown): Promise<void> {
  if (isDesktop()) {
    await window.electronAPI!.saveAlert(alert)
  }
}

export async function syncLocalAlerts(): Promise<void> {
  if (isDesktop()) {
    await window.electronAPI!.syncAlerts()
  }
}
