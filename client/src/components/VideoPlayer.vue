<template>
  <div class="video-player" ref="containerRef" :class="{ 'is-idle': status === 'idle' }">
    <div v-if="status === 'idle' && !playUrls" class="player-placeholder">
      <el-icon :size="48" color="rgba(255,255,255,0.3)"><VideoCamera /></el-icon>
      <span class="placeholder-text">选择设备或输入流地址开始播放</span>
    </div>
    <div v-if="loading" class="player-overlay">
      <div class="loading-ring" />
      <span class="overlay-text">正在连接...</span>
    </div>
    <div v-if="error" class="player-overlay error-overlay">
      <el-icon :size="36" color="rgba(255,255,255,0.7)"><WarningFilled /></el-icon>
      <span class="overlay-text">{{ error }}</span>
      <button class="retry-btn" @click="retry">重试</button>
    </div>
    <video
      ref="videoRef"
      :autoplay="autoplay"
      muted
      playsinline
      class="player-video"
      @playing="onPlaying"
      @error="onVideoError"
    />
    <div v-if="status !== 'idle'" class="player-controls">
      <div class="controls-left">
        <span class="live-dot" :class="statusDotClass" />
        <span class="live-text">{{ statusText }}</span>
        <span v-if="activeProtocol" class="proto-tag">{{ activeProtocol }}</span>
      </div>
      <button class="control-btn" @click="toggleFullscreen">
        <el-icon :size="18"><FullScreen /></el-icon>
      </button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, watch, onBeforeUnmount, nextTick } from 'vue'
import { Loading, WarningFilled, FullScreen, VideoCamera } from '@element-plus/icons-vue'

interface PlayUrls {
  webrtc: string
  flv: string
  hls: string
}

const props = withDefaults(defineProps<{
  playUrls?: PlayUrls | null
  autoplay?: boolean
}>(), {
  playUrls: null,
  autoplay: true,
})

const videoRef = ref<HTMLVideoElement>()
const containerRef = ref<HTMLDivElement>()
const loading = ref(false)
const error = ref('')
const activeProtocol = ref('')
const connected = ref(false)

type PlayerStatus = 'idle' | 'connecting' | 'playing' | 'error'
const status = ref<PlayerStatus>('idle')

const statusText = computed(() => {
  const map: Record<PlayerStatus, string> = {
    idle: '',
    connecting: '连接中',
    playing: 'LIVE',
    error: '已断开',
  }
  return map[status.value]
})

const statusDotClass = computed(() => ({
  connecting: status.value === 'connecting',
  live: status.value === 'playing',
  error: status.value === 'error',
}))

let peerConnection: RTCPeerConnection | null = null
let flvPlayer: any = null

function onPlaying() {
  loading.value = false
  connected.value = true
  status.value = 'playing'
}

function onVideoError() {
  if (status.value === 'playing') {
    error.value = '视频播放出错'
    status.value = 'error'
  }
}

async function startWebRTC(url: string): Promise<boolean> {
  const video = videoRef.value
  if (!video) return false
  try {
    peerConnection = new RTCPeerConnection()
    peerConnection.addTransceiver('video', { direction: 'recvonly' })
    peerConnection.addTransceiver('audio', { direction: 'recvonly' })
    peerConnection.ontrack = (event) => { video.srcObject = event.streams[0] }
    peerConnection.oniceconnectionstatechange = () => {
      if (peerConnection?.iceConnectionState === 'failed') {
        error.value = 'WebRTC 连接失败'
        status.value = 'error'
      }
    }
    const offer = await peerConnection.createOffer()
    await peerConnection.setLocalDescription(offer)
    const apiUrl = url.replace('webrtc://', 'http://') + '?app=live'
    const resp = await fetch(apiUrl, {
      method: 'POST',
      headers: { 'Content-Type': 'application/sdp' },
      body: offer.sdp,
    })
    if (!resp.ok) return false
    const answerSdp = await resp.text()
    await peerConnection.setRemoteDescription(
      new RTCSessionDescription({ type: 'answer', sdp: answerSdp }),
    )
    activeProtocol.value = 'WebRTC'
    return true
  } catch {
    destroyWebRTC()
    return false
  }
}

async function startFlv(url: string): Promise<boolean> {
  const video = videoRef.value
  if (!video) return false
  try {
    const flvjs = await import('flv.js')
    if (!flvjs.default.isSupported()) return false
    flvPlayer = flvjs.default.createPlayer({ type: 'flv', url, isLive: true })
    flvPlayer.attachMediaElement(video)
    flvPlayer.load()
    flvPlayer.play()
    flvPlayer.on(flvjs.default.Events.ERROR, () => {
      error.value = 'FLV 播放出错'
      status.value = 'error'
    })
    activeProtocol.value = 'HTTP-FLV'
    return true
  } catch {
    destroyFlv()
    return false
  }
}

async function startHls(url: string): Promise<boolean> {
  const video = videoRef.value
  if (!video) return false
  try {
    video.src = url
    video.play()
    activeProtocol.value = 'HLS'
    return true
  } catch { return false }
}

function destroyWebRTC() {
  if (peerConnection) { peerConnection.close(); peerConnection = null }
}

function destroyFlv() {
  if (flvPlayer) {
    flvPlayer.pause(); flvPlayer.unload()
    flvPlayer.detachMediaElement(); flvPlayer.destroy()
    flvPlayer = null
  }
}

function cleanup() {
  destroyWebRTC(); destroyFlv()
  if (videoRef.value) { videoRef.value.srcObject = null; videoRef.value.src = '' }
  connected.value = false; activeProtocol.value = ''
  status.value = 'idle'
}

async function connect(urls: PlayUrls) {
  cleanup(); loading.value = true; error.value = ''
  status.value = 'connecting'
  await nextTick()
  if (await startWebRTC(urls.webrtc)) return
  if (await startFlv(urls.flv)) return
  if (await startHls(urls.hls)) return
  loading.value = false
  error.value = '所有协议均连接失败'
  status.value = 'error'
}

function retry() { if (props.playUrls) connect(props.playUrls) }

function toggleFullscreen() {
  const el = containerRef.value
  if (!el) return
  if (document.fullscreenElement) document.exitFullscreen()
  else el.requestFullscreen()
}

defineExpose({ getVideoElement: () => videoRef.value })

watch(() => props.playUrls, (urls) => {
  if (urls) connect(urls)
  else cleanup()
}, { immediate: true })

onBeforeUnmount(() => cleanup())
</script>

<style scoped>
.video-player {
  position: relative;
  width: 100%;
  background: #000;
  border-radius: 16px;
  overflow: hidden;
  aspect-ratio: 16 / 9;
}

.video-player.is-idle {
  background: #1c1c1e;
}

.player-video {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.player-placeholder {
  position: absolute;
  inset: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
  z-index: 5;
}

.placeholder-text {
  font-size: 14px;
  color: rgba(255, 255, 255, 0.35);
}

.player-overlay {
  position: absolute;
  inset: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  background: rgba(0, 0, 0, 0.55);
  backdrop-filter: blur(8px);
  -webkit-backdrop-filter: blur(8px);
  color: #fff;
  z-index: 10;
}

.error-overlay {
  background: rgba(0, 0, 0, 0.7);
}

.loading-ring {
  width: 40px;
  height: 40px;
  border: 3px solid rgba(255, 255, 255, 0.15);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.overlay-text {
  margin-top: 14px;
  font-size: 15px;
  font-weight: 500;
}

.retry-btn {
  margin-top: 12px;
  padding: 6px 20px;
  border: 1px solid rgba(255, 255, 255, 0.4);
  border-radius: 20px;
  background: rgba(255, 255, 255, 0.1);
  color: #fff;
  font-size: 14px;
  font-family: inherit;
  cursor: pointer;
}

.retry-btn:active {
  background: rgba(255, 255, 255, 0.2);
}

.player-controls {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 20px 14px 10px;
  background: linear-gradient(transparent, rgba(0, 0, 0, 0.65));
  z-index: 5;
}

.controls-left {
  display: flex;
  align-items: center;
  gap: 8px;
}

.live-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #8E8E93;
}

.live-dot.connecting {
  background: #FF9500;
  animation: pulse 1.2s ease-in-out infinite;
}

.live-dot.live {
  background: #FF3B30;
  box-shadow: 0 0 6px rgba(255, 59, 48, 0.6);
}

.live-dot.error {
  background: #8E8E93;
}

@keyframes pulse {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.4; }
}

.live-text {
  font-size: 13px;
  font-weight: 600;
  color: #fff;
  letter-spacing: 0.5px;
}

.proto-tag {
  font-size: 11px;
  padding: 2px 8px;
  border-radius: 4px;
  background: rgba(255, 255, 255, 0.15);
  color: rgba(255, 255, 255, 0.8);
}

.control-btn {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 36px;
  height: 36px;
  border: none;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.15);
  color: #fff;
  cursor: pointer;
}

.control-btn:active {
  background: rgba(255, 255, 255, 0.3);
}

@media (max-width: 767px) {
  .video-player {
    border-radius: 0;
  }
}
</style>
