import { ipcMain, dialog } from 'electron'
import { writeFile } from 'fs/promises'

ipcMain.handle('save-screenshot', async (_event, { dataUrl, filename }: { dataUrl: string; filename: string }) => {
  const { filePath } = await dialog.showSaveDialog({
    defaultPath: filename,
    filters: [{ name: 'Images', extensions: ['png', 'jpg'] }],
  })

  if (filePath) {
    const base64Data = dataUrl.replace(/^data:image\/\w+;base64,/, '')
    await writeFile(filePath, Buffer.from(base64Data, 'base64'))
    return { success: true, path: filePath }
  }

  return { success: false }
})
