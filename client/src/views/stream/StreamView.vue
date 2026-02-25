<template>
  <div class="stream-view">
    <template v-if="isMobile">
      <div class="ios-page-top">
        <h1 class="ios-page-title">监控</h1>
      </div>
      <div class="ios-stream-source">
        <div class="ios-source-tabs">
          <button
            class="ios-source-tab"
            :class="{ active: sourceMode === 'device' }"
            @click="sourceMode = 'device'"
          >选择设备</button>
          <button
            class="ios-source-tab"
            :class="{ active: sourceMode === 'url' }"
            @click="sourceMode = 'url'"
          >手动输入</button>
        </div>
        <div class="ios-source-input">
          <el-select
            v-if="sourceMode === 'device'"
            v-model="selectedDeviceId"
            placeholder="选择在线设备"
            filterable
            size="large"
            style="width: 100%"
            :loading="devicesLoading"
          >
            <el-option
              v-for="device in onlineDevices"
              :key="device.id"
              :label="device.name"
              :value="device.id"
            />
          </el-select>
          <el-input
            v-else
            v-model="manualUrl"
            placeholder="rtsp://... 或 rtmp://..."
            clearable
            size="large"
          />
        </div>
        <div class="ios-source-actions">
          <el-button
            type="primary"
            round
            :loading="starting"
            :disabled="!canStart"
            style="flex: 1"
            @click="handleStart"
          >
            {{ currentSession ? '切换源' : '开始播放' }}
          </el-button>
          <el-button
            v-if="currentSession"
            round
            type="danger"
            plain
            @click="handleStop"
          >
            停止
          </el-button>
        </div>
      </div>

      <div class="ios-player-wrap">
        <VideoPlayer
          ref="playerRef"
          :play-urls="playUrls"
          :autoplay="true"
        />
      </div>

      <el-card v-if="currentSession" class="ios-detection-card" shadow="never">
        <div class="ios-detection-row">
          <span
            class="status-dot"
            :class="detectionActive ? 'running' : 'stopped'"
          />
          <span class="detection-status-text">{{ detectionActive ? '运行中' : '已停止' }}</span>
          <el-select
            v-model="selectedTemplateId"
            placeholder="选择模板"
            clearable
            size="small"
            class="ios-template-select"
          >
            <el-option
              v-for="t in templateOptions"
              :key="t.value"
              :label="t.label"
              :value="t.value"
            />
          </el-select>
          <el-switch
            v-model="detectionActive"
            :loading="detectionLoading"
            :disabled="!currentSession"
            active-text="开启"
            inactive-text="停止"
            @change="handleDetectionToggle"
          />
        </div>
      </el-card>

      <el-card v-if="detectionActive" class="ios-alert-panel" shadow="never">
        <template #header>
          <span>实时预警</span>
          <el-tag v-if="wsConnected" type="success" size="small">已连接</el-tag>
          <el-tag v-else type="info" size="small">未连接</el-tag>
        </template>
        <div class="ios-alert-list">
          <div
            v-for="alert in alerts"
            :key="alert.id || alert.alert_time + Math.random()"
            class="alert-item"
          >
            <div class="alert-thumb">
              <img
                v-if="alert.snapshot_url"
                :src="alert.snapshot_url"
                alt=""
              />
              <div v-else class="alert-thumb-placeholder" />
            </div>
            <div class="alert-info">
              <div class="alert-meta">
                <el-tag type="danger" size="small">{{ alert.alert_type || '预警' }}</el-tag>
                <span class="alert-time">{{ formatAlertTime(alert.alert_time) }}</span>
              </div>
              <div class="alert-confidence">
                置信度: {{ ((alert.confidence ?? 0) * 100).toFixed(0) }}%
              </div>
              <el-button
                type="primary"
                link
                size="small"
                @click="handleMarkFalseAlarm(alert)"
              >
                标记误报
              </el-button>
            </div>
          </div>
          <el-empty v-if="alerts.length === 0" description="暂无预警" :image-size="60" />
        </div>
      </el-card>

      <el-card v-if="activeStreams.length > 0" class="ios-active-card" shadow="never">
        <template #header>
          <div class="active-header">
            <span>活跃视频流</span>
            <el-button text type="primary" size="small" @click="loadActiveStreams">刷新</el-button>
          </div>
        </template>
        <div class="ios-active-list">
          <div
            v-for="s in activeStreams"
            :key="s.session_id"
            class="ios-active-item"
            @click="viewStream(s.session_id)"
          >
            <span class="stream-name">{{ s.stream_name }}</span>
            <span class="stream-readers">{{ s.readers }} 人观看</span>
          </div>
        </div>
      </el-card>

      <el-button
        v-if="currentSession"
        class="mobile-fab mobile-screenshot-fab"
        type="primary"
        circle
        :icon="Camera"
        :loading="screenshotting"
        @click="handleScreenshot"
      />
    </template>

    <template v-else>
      <el-card class="source-card" shadow="never">
        <div class="source-form">
          <el-radio-group v-model="sourceMode" class="source-toggle">
            <el-radio-button value="device">选择设备</el-radio-button>
            <el-radio-button value="url">手动输入</el-radio-button>
          </el-radio-group>

          <div class="source-input-row">
            <template v-if="sourceMode === 'device'">
              <el-select
                v-model="selectedDeviceId"
                placeholder="选择在线设备"
                filterable
                class="source-select"
                :loading="devicesLoading"
              >
                <el-option
                  v-for="device in onlineDevices"
                  :key="device.id"
                  :label="device.name"
                  :value="device.id"
                >
                  <div class="device-option">
                    <span>{{ device.name }}</span>
                    <el-tag size="small" :type="device.status === 1 ? 'success' : 'info'">
                      {{ device.status === 1 ? '在线' : '忙碌' }}
                    </el-tag>
                  </div>
                </el-option>
              </el-select>
            </template>
            <template v-else>
              <el-input
                v-model="manualUrl"
                placeholder="输入 RTSP/RTMP 流地址"
                clearable
                class="source-select"
              />
            </template>

            <el-button
              type="primary"
              :loading="starting"
              :disabled="!canStart"
              @click="handleStart"
            >
              开始播放
            </el-button>
            <el-button
              v-if="currentSession"
              type="danger"
              plain
              @click="handleStop"
            >
              停止
            </el-button>
          </div>
        </div>
      </el-card>

      <div class="main-content">
        <div class="player-area">
          <div class="player-section">
            <VideoPlayer
              ref="playerRef"
              :play-urls="playUrls"
              :autoplay="true"
            />
          </div>

          <el-card v-if="currentSession" class="detection-card" shadow="never">
            <div class="detection-controls">
              <div class="detection-status">
                <span
                  class="status-dot"
                  :class="detectionActive ? 'running' : 'stopped'"
                />
                <span>{{ detectionActive ? '运行中' : '已停止' }}</span>
              </div>
              <el-select
                v-model="selectedTemplateId"
                placeholder="选择检测模板"
                clearable
                class="template-select"
                size="small"
              >
                <el-option
                  v-for="t in templateOptions"
                  :key="t.value"
                  :label="t.label"
                  :value="t.value"
                />
              </el-select>
              <el-switch
                v-model="detectionActive"
                :loading="detectionLoading"
                :disabled="!currentSession"
                active-text="开启检测"
                inactive-text="停止检测"
                @change="handleDetectionToggle"
              />
            </div>
          </el-card>

          <div class="bottom-toolbar" v-if="currentSession">
            <div class="stream-info">
              <el-tag type="info" effect="plain" size="small">
                会话: {{ currentSession }}
              </el-tag>
            </div>
            <div class="toolbar-actions">
              <el-button :icon="Camera" @click="handleScreenshot" :loading="screenshotting">
                截图
              </el-button>
              <el-button :icon="FullScreen" @click="handleFullscreen">
                全屏
              </el-button>
            </div>
          </div>
        </div>

        <el-card v-if="detectionActive" class="alert-panel" shadow="never">
          <template #header>
            <span>实时预警</span>
            <el-tag v-if="wsConnected" type="success" size="small">已连接</el-tag>
            <el-tag v-else type="info" size="small">未连接</el-tag>
          </template>
          <div class="alert-list">
            <div
              v-for="alert in alerts"
              :key="alert.id || alert.alert_time + Math.random()"
              class="alert-item"
            >
              <div class="alert-thumb">
                <img
                  v-if="alert.snapshot_url"
                  :src="alert.snapshot_url"
                  alt=""
                />
                <div v-else class="alert-thumb-placeholder" />
              </div>
              <div class="alert-info">
                <div class="alert-meta">
                  <el-tag type="danger" size="small">{{ alert.alert_type || '预警' }}</el-tag>
                  <span class="alert-time">{{ formatAlertTime(alert.alert_time) }}</span>
                </div>
                <div class="alert-confidence">
                  置信度: {{ ((alert.confidence ?? 0) * 100).toFixed(0) }}%
                </div>
                <el-button
                  type="primary"
                  link
                  size="small"
                  @click="handleMarkFalseAlarm(alert)"
                >
                  标记误报
                </el-button>
              </div>
            </div>
            <el-empty v-if="alerts.length === 0" description="暂无预警" :image-size="60" />
          </div>
        </el-card>
      </div>

      <el-card v-if="activeStreams.length > 0" class="active-card" shadow="never">
        <template #header>
          <div class="active-header">
            <span>活跃视频流</span>
            <el-button text type="primary" @click="loadActiveStreams">刷新</el-button>
          </div>
        </template>
        <el-table :data="activeStreams" size="small" stripe>
          <el-table-column prop="stream_name" label="流名称" />
          <el-table-column prop="device_id" label="设备 ID" />
          <el-table-column prop="readers" label="观看人数" width="100" />
          <el-table-column label="操作" width="100">
            <template #default="{ row }">
              <el-button type="primary" link size="small" @click="viewStream(row.session_id)">
                查看
              </el-button>
            </template>
          </el-table-column>
        </el-table>
      </el-card>
    </template>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted, watch } from 'vue'
import { ElMessage, ElNotification } from 'element-plus'
import { Camera, FullScreen } from '@element-plus/icons-vue'
import VideoPlayer from '@/components/VideoPlayer.vue'
import { startStream, stopStream, getPlayUrls, takeScreenshot, getActiveStreams } from '@/api/stream'
import { getDevices } from '@/api/device'
import { startDetection, stopDetection, submitFeedback } from '@/api/detection'
import { syncAlerts } from '@/api/alert'
import { useAlertWebSocket } from '@/utils/useAlertWebSocket'
import { isDesktop, saveAlertLocally } from '@/platform/desktop'
import type { AlertPayload } from '@/utils/useAlertWebSocket'

interface PlayUrls {
  webrtc: string
  flv: string
  hls: string
}

interface DeviceItem {
  id: string
  name: string
  status: number
  stream_url?: string
}

interface ActiveStream {
  session_id: string
  stream_name: string
  source_url?: string
  device_id?: string
  readers: number
}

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

const windowWidth = ref(window.innerWidth)
const isMobile = computed(() => windowWidth.value < 768)

function onResize() {
  windowWidth.value = window.innerWidth
}

const sourceMode = ref<'device' | 'url'>('device')
const selectedDeviceId = ref('')
const manualUrl = ref('')
const starting = ref(false)
const screenshotting = ref(false)
const devicesLoading = ref(false)

const currentSession = ref('')
const playUrls = ref<PlayUrls | null>(null)
const onlineDevices = ref<DeviceItem[]>([])
const activeStreams = ref<ActiveStream[]>([])
const playerRef = ref<InstanceType<typeof VideoPlayer>>()

const detectionActive = ref(false)
const detectionLoading = ref(false)
const selectedTemplateId = ref('')
const templateOptions = ref([{ label: '默认模板', value: 'default' }])

const { alerts, connected: wsConnected, connect: wsConnect, disconnect: wsDisconnect } = useAlertWebSocket()

const canStart = computed(() => {
  if (sourceMode.value === 'device') return !!selectedDeviceId.value
  return !!manualUrl.value.trim()
})

async function loadDevices() {
  devicesLoading.value = true
  try {
    const data = await getDevices({ status: 1, page: 1, size: 100 }) as any
    onlineDevices.value = data?.records || []
  } catch {
    onlineDevices.value = []
  } finally {
    devicesLoading.value = false
  }
}

async function loadActiveStreams() {
  try {
    const data = await getActiveStreams() as any
    activeStreams.value = data || []
  } catch {
    activeStreams.value = []
  }
}

async function handleStart() {
  starting.value = true
  try {
    const payload: any = {}
    if (sourceMode.value === 'device') {
      payload.device_id = selectedDeviceId.value
    } else {
      payload.stream_url = manualUrl.value.trim()
    }

    const data = await startStream(payload) as any
    currentSession.value = data.session_id
    playUrls.value = {
      webrtc: data.webrtc,
      flv: data.flv,
      hls: data.hls,
    }
    ElMessage.success('视频流已启动')
    loadActiveStreams()
  } catch {
    ElMessage.error('视频流启动失败')
  } finally {
    starting.value = false
  }
}

async function handleStop() {
  if (!currentSession.value) return
  const sessionId = currentSession.value
  try {
    if (detectionActive.value) {
      await stopDetection({ session_id: sessionId })
      wsDisconnect()
      detectionActive.value = false
    }
    await stopStream({ session_id: sessionId })
    currentSession.value = ''
    playUrls.value = null
    ElMessage.success('视频流已停止')
    loadActiveStreams()
  } catch {
    ElMessage.error('停止失败')
  }
}

async function handleScreenshot() {
  const video = playerRef.value?.getVideoElement()
  if (!video) return

  screenshotting.value = true
  try {
    if (window.electronAPI?.isElectron) {
      const canvas = document.createElement('canvas')
      canvas.width = video.videoWidth || 1920
      canvas.height = video.videoHeight || 1080
      const ctx = canvas.getContext('2d')!
      ctx.drawImage(video, 0, 0)
      const dataUrl = canvas.toDataURL('image/png')
      const filename = `screenshot_${Date.now()}.png`
      await window.electronAPI.saveScreenshot(dataUrl, filename)
      ElMessage.success('截图已保存')
    } else {
      await takeScreenshot({ session_id: currentSession.value })
      ElMessage.success('截图已保存至服务器')
    }
  } catch {
    ElMessage.error('截图失败')
  } finally {
    screenshotting.value = false
  }
}

function handleFullscreen() {
  const video = playerRef.value?.getVideoElement()
  if (video) {
    video.requestFullscreen()
  }
}

async function viewStream(sessionId: string) {
  try {
    const data = await getPlayUrls(sessionId) as any
    currentSession.value = data.session_id
    playUrls.value = {
      webrtc: data.webrtc,
      flv: data.flv,
      hls: data.hls,
    }
  } catch {
    ElMessage.error('获取播放地址失败')
  }
}

async function handleDetectionToggle(active: boolean) {
  if (!currentSession.value) return
  detectionLoading.value = true
  try {
    if (active) {
      await startDetection({
        session_id: currentSession.value,
        device_id: sourceMode.value === 'device' ? selectedDeviceId.value : undefined,
        template_id: selectedTemplateId.value || undefined,
      })
      wsConnect()
      ElMessage.success('检测已开启')
    } else {
      await stopDetection({ session_id: currentSession.value })
      wsDisconnect()
      ElMessage.success('检测已停止')
    }
  } catch {
    detectionActive.value = !active
    ElMessage.error(active ? '开启检测失败' : '停止检测失败')
  } finally {
    detectionLoading.value = false
  }
}

watch(detectionActive, (active) => {
  if (!active && wsConnected.value) {
    wsDisconnect()
  }
})

watch(currentSession, (session) => {
  if (!session && detectionActive.value) {
    detectionActive.value = false
    wsDisconnect()
  }
})

watch(alerts, (newAlerts, oldAlerts) => {
  if (newAlerts.length > 0 && newAlerts.length > (oldAlerts?.length ?? 0)) {
    const latest = newAlerts[0]
    ElNotification({
      title: '预警通知',
      message: `检测到 ${latest.alert_type || '预警'}（置信度 ${((latest.confidence ?? 0) * 100).toFixed(0)}%）`,
      type: 'warning',
    })
    if (isDesktop()) {
      const localAlert: LocalAlert = {
        id: latest.id || `alert-${Date.now()}`,
        device_id: latest.device_id,
        alert_type: latest.alert_type || 'unknown',
        alert_level: latest.alert_level ?? 1,
        confidence: latest.confidence ?? 0,
        latitude: latest.latitude,
        longitude: latest.longitude,
        snapshot_url: latest.snapshot_url,
        alert_time: latest.alert_time || new Date().toISOString(),
        synced: false,
      }
      saveAlertLocally(localAlert)
    }
  }
}, { deep: true })

function formatAlertTime(t?: string): string {
  if (!t) return '-'
  const d = new Date(t)
  return d.toLocaleTimeString('zh-CN', { hour: '2-digit', minute: '2-digit', second: '2-digit' })
}

async function handleMarkFalseAlarm(alert: AlertPayload) {
  const id = alert.id
  if (!id) {
    ElMessage.warning('该预警暂无 ID，无法标记')
    return
  }
  try {
    await submitFeedback({ alert_id: id, is_false_alarm: true })
    ElMessage.success('已标记为误报')
    const idx = alerts.value.findIndex((a) => a.id === id)
    if (idx >= 0) alerts.value.splice(idx, 1)
  } catch {
    ElMessage.error('标记失败')
  }
}

async function syncUnsyncedAlerts() {
  if (!isDesktop() || !window.electronAPI?.getAlertStore) return
  try {
    const all = (await window.electronAPI.getAlertStore()) as LocalAlert[]
    const unsynced = all.filter((a) => !a.synced)
    if (unsynced.length === 0) return
    const records = unsynced.map((a) => ({
      deviceId: a.device_id || '',
      alertType: a.alert_type,
      alertLevel: a.alert_level,
      occurredAt: a.alert_time,
      snapshotUrl: a.snapshot_url,
      gps: a.latitude != null && a.longitude != null ? { lat: a.latitude, lng: a.longitude } : undefined,
    }))
    await syncAlerts(records)
    await window.electronAPI.markAlertsSynced(unsynced.map((a) => a.id))
  } catch {
    ElMessage.error('预警同步失败')
  }
}

onMounted(() => {
  window.addEventListener('resize', onResize)
  loadDevices()
  loadActiveStreams()
  syncUnsyncedAlerts()
})

onUnmounted(() => {
  window.removeEventListener('resize', onResize)
})
</script>

<style scoped>
.stream-view {
  min-height: 100%;
}

.source-card :deep(.el-card__body) {
  padding: 16px;
}

.source-form {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.source-input-row {
  display: flex;
  gap: 12px;
  align-items: center;
}

.source-select {
  flex: 1;
}

.device-option {
  display: flex;
  justify-content: space-between;
  align-items: center;
  width: 100%;
}

.main-content {
  display: flex;
  gap: 16px;
  align-items: flex-start;
}

.player-area {
  flex: 1;
  min-width: 0;
}

.player-section {
  max-width: 960px;
}

.detection-card {
  margin-top: 12px;
}

.detection-card :deep(.el-card__body) {
  padding: 12px 16px;
}

.detection-controls {
  display: flex;
  gap: 16px;
  align-items: center;
  flex-wrap: wrap;
}

.detection-status {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 14px;
  color: var(--el-text-color-regular);
}

.status-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
}

.status-dot.running {
  background: var(--el-color-success);
}

.status-dot.stopped {
  background: var(--el-text-color-placeholder);
}

.template-select {
  width: 160px;
}

.alert-panel {
  width: 320px;
  flex-shrink: 0;
}

.alert-panel :deep(.el-card__header) {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.alert-list {
  max-height: 400px;
  overflow-y: auto;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.alert-item {
  display: flex;
  gap: 12px;
  padding: 8px;
  border-radius: 8px;
  background: var(--el-fill-color-light);
}

.alert-thumb {
  width: 64px;
  height: 48px;
  border-radius: 4px;
  overflow: hidden;
  flex-shrink: 0;
}

.alert-thumb img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.alert-thumb-placeholder {
  width: 100%;
  height: 100%;
  background: var(--el-fill-color);
}

.alert-info {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.alert-meta {
  display: flex;
  align-items: center;
  gap: 8px;
}

.alert-time {
  font-size: 12px;
  color: var(--el-text-color-secondary);
}

.alert-confidence {
  font-size: 12px;
  color: var(--el-text-color-regular);
}

.bottom-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 8px 0;
}

.toolbar-actions {
  display: flex;
  gap: 8px;
}

.active-card {
  margin-top: 8px;
}

.active-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.ios-stream-source {
  padding: 8px 16px 12px;
  background: #fff;
  margin-bottom: 12px;
  box-shadow: var(--ios-card-shadow, 0 1px 3px rgba(0, 0, 0, 0.08));
}

.ios-source-tabs {
  display: flex;
  background: rgba(118, 118, 128, 0.12);
  border-radius: 9px;
  padding: 2px;
  margin-bottom: 12px;
}

.ios-source-tab {
  flex: 1;
  padding: 7px 0;
  border: none;
  border-radius: 7px;
  background: transparent;
  font-size: 13px;
  font-weight: 600;
  font-family: inherit;
  color: #000;
  cursor: pointer;
  transition: all 0.2s;
}

.ios-source-tab.active {
  background: #fff;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.12);
}

.ios-source-input {
  margin-bottom: 12px;
}

.ios-source-actions {
  display: flex;
  gap: 10px;
  margin-top: 10px;
}

.source-select-full {
  width: 100%;
}

.ios-player-wrap {
  width: 100%;
  overflow: hidden;
  border-radius: 8px;
  background: #000;
}

.ios-player-wrap :deep(.video-player) {
  border-radius: 0;
}

.ios-detection-card {
  margin: 12px var(--ios-padding, 16px) 0;
  border-radius: var(--ios-card-radius, 16px) !important;
}

.ios-detection-card :deep(.el-card__body) {
  padding: 12px;
}

.ios-detection-row {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}

.detection-status-text {
  font-size: 12px;
  color: var(--el-text-color-regular);
}

.ios-template-select {
  flex: 1;
  min-width: 100px;
}

.ios-alert-panel {
  margin: 12px var(--ios-padding, 16px) 0;
  border-radius: var(--ios-card-radius, 16px) !important;
  flex: 1;
  min-height: 0;
}

.ios-alert-panel :deep(.el-card__header) {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.ios-alert-list {
  max-height: 280px;
  overflow-y: auto;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.ios-active-card {
  margin: 12px var(--ios-padding, 16px) 0;
  border-radius: var(--ios-card-radius, 16px) !important;
}

.ios-active-list {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.ios-active-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 12px;
  background: rgba(118, 118, 128, 0.08);
  border-radius: 10px;
  cursor: pointer;
}

.stream-name {
  font-size: 14px;
  color: var(--el-text-color-primary);
}

.stream-readers {
  font-size: 12px;
  color: var(--el-text-color-secondary);
}

.mobile-screenshot-fab {
  position: fixed;
  right: 16px;
  bottom: calc(var(--mobile-tabbar-height, 56px) + 16px);
  z-index: 99;
  width: 52px;
  height: 52px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
}
</style>
