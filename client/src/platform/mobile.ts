import { Capacitor } from '@capacitor/core'

export function isMobile(): boolean {
  return Capacitor.isNativePlatform()
}

export async function showNotification(title: string, body: string): Promise<void> {
  if (isMobile()) {
    const { LocalNotifications } = await import('@capacitor/local-notifications')
    await LocalNotifications.schedule({
      notifications: [{ title, body, id: Date.now() }],
    })
  }
}

export async function registerPushNotifications(): Promise<void> {
  if (!isMobile()) return
  const { PushNotifications } = await import('@capacitor/push-notifications')
  const permission = await PushNotifications.requestPermissions()
  if (permission.receive === 'granted') {
    await PushNotifications.register()
  }
  PushNotifications.addListener('registration', (token) => {
    console.log('Push registration token:', token.value)
  })
  PushNotifications.addListener('pushNotificationReceived', (notification) => {
    console.log('Push notification received:', notification)
  })
}

export async function saveScreenshot(dataUrl: string, filename: string): Promise<void> {
  if (isMobile()) {
    const { Filesystem, Directory } = await import('@capacitor/filesystem')
    const base64Data = dataUrl.replace(/^data:image\/\w+;base64,/, '')
    await Filesystem.writeFile({
      path: `screenshots/${filename}`,
      data: base64Data,
      directory: Directory.Documents,
    })
  }
}
