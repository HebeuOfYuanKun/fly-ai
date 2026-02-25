<template>
  <!-- 移动端 iOS 风格 -->
  <div v-if="isMobile" class="home-ios">
    <div class="ios-home-header">
      <h1 class="ios-greeting">{{ greeting }}，{{ authStore.user?.nickname || '用户' }}</h1>
      <p class="ios-date">{{ todayStr }}</p>
    </div>

    <div class="ios-stats-grid">
      <div class="ios-stat-card grad-blue" @click="$router.push('/device')">
        <el-icon :size="28"><Monitor /></el-icon>
        <div class="ios-stat-num">{{ stats.deviceTotal }}</div>
        <div class="ios-stat-label">设备总数</div>
      </div>
      <div class="ios-stat-card grad-green" @click="$router.push('/device')">
        <el-icon :size="28"><Connection /></el-icon>
        <div class="ios-stat-num">{{ stats.onlineDevices }}</div>
        <div class="ios-stat-label">在线设备</div>
      </div>
      <div class="ios-stat-card grad-orange" @click="$router.push('/alert')">
        <el-icon :size="28"><Bell /></el-icon>
        <div class="ios-stat-num">{{ stats.todayAlerts }}</div>
        <div class="ios-stat-label">今日预警</div>
      </div>
      <div class="ios-stat-card grad-purple" @click="$router.push('/mission')">
        <el-icon :size="28"><Promotion /></el-icon>
        <div class="ios-stat-num">{{ stats.flightMissions }}</div>
        <div class="ios-stat-label">飞行任务</div>
      </div>
    </div>

    <div class="ios-section-header">快捷操作</div>
    <div class="ios-actions">
      <div class="ios-action" @click="$router.push('/device')">
        <div class="ios-action-icon" style="background: #007AFF"><el-icon :size="22"><Plus /></el-icon></div>
        <span>添加设备</span>
      </div>
      <div class="ios-action" @click="$router.push('/stream')">
        <div class="ios-action-icon" style="background: #34C759"><el-icon :size="22"><VideoCamera /></el-icon></div>
        <span>视频监控</span>
      </div>
      <div class="ios-action" @click="$router.push('/alert')">
        <div class="ios-action-icon" style="background: #FF9500"><el-icon :size="22"><Bell /></el-icon></div>
        <span>预警记录</span>
      </div>
      <div class="ios-action" @click="$router.push('/mission')">
        <div class="ios-action-icon" style="background: #AF52DE"><el-icon :size="22"><Promotion /></el-icon></div>
        <span>飞行任务</span>
      </div>
    </div>
  </div>

  <!-- PC 桌面端 -->
  <div v-else class="home-view">
    <div class="welcome-section">
      <h1 class="welcome-title">欢迎回来，{{ authStore.user?.nickname || '用户' }}</h1>
      <p class="welcome-subtitle">Fly AI 无人机智能管控平台</p>
    </div>
    <el-row :gutter="20" class="stats-row">
      <el-col :sm="12" :md="6">
        <el-card class="stat-card stat-devices" shadow="hover">
          <div class="stat-icon"><el-icon :size="32"><Monitor /></el-icon></div>
          <div class="stat-content">
            <div class="stat-value">{{ stats.deviceTotal }}</div>
            <div class="stat-label">设备总数</div>
          </div>
        </el-card>
      </el-col>
      <el-col :sm="12" :md="6">
        <el-card class="stat-card stat-online" shadow="hover">
          <div class="stat-icon"><el-icon :size="32"><Connection /></el-icon></div>
          <div class="stat-content">
            <div class="stat-value">{{ stats.onlineDevices }}</div>
            <div class="stat-label">在线设备</div>
          </div>
        </el-card>
      </el-col>
      <el-col :sm="12" :md="6">
        <el-card class="stat-card stat-alerts" shadow="hover">
          <div class="stat-icon"><el-icon :size="32"><Bell /></el-icon></div>
          <div class="stat-content">
            <div class="stat-value">{{ stats.todayAlerts }}</div>
            <div class="stat-label">今日预警</div>
          </div>
        </el-card>
      </el-col>
      <el-col :sm="12" :md="6">
        <el-card class="stat-card stat-missions" shadow="hover">
          <div class="stat-icon"><el-icon :size="32"><Promotion /></el-icon></div>
          <div class="stat-content">
            <div class="stat-value">{{ stats.flightMissions }}</div>
            <div class="stat-label">飞行任务</div>
          </div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref, computed, onMounted, onUnmounted } from 'vue'
import { Monitor, Connection, Bell, Promotion, Plus, VideoCamera } from '@element-plus/icons-vue'
import { useAuthStore } from '@/store/auth'

const authStore = useAuthStore()

const windowWidth = ref(window.innerWidth)
const isMobile = computed(() => windowWidth.value < 768)

function onResize() { windowWidth.value = window.innerWidth }
onMounted(() => window.addEventListener('resize', onResize))
onUnmounted(() => window.removeEventListener('resize', onResize))

const stats = reactive({
  deviceTotal: 0,
  onlineDevices: 0,
  todayAlerts: 0,
  flightMissions: 0,
})

const greeting = computed(() => {
  const h = new Date().getHours()
  if (h < 6) return '夜深了'
  if (h < 12) return '早上好'
  if (h < 14) return '中午好'
  if (h < 18) return '下午好'
  return '晚上好'
})

const todayStr = computed(() => {
  const d = new Date()
  const weekdays = ['日', '一', '二', '三', '四', '五', '六']
  return `${d.getMonth() + 1}月${d.getDate()}日 星期${weekdays[d.getDay()]}`
})
</script>

<style scoped>
/* ========== iOS 移动端 ========== */
.home-ios {
  min-height: 100%;
}

.ios-home-header {
  padding: 16px 20px 8px;
}

.ios-greeting {
  font-size: 28px;
  font-weight: 700;
  color: #000;
  margin: 0;
  letter-spacing: -0.3px;
}

.ios-date {
  font-size: 15px;
  color: #8E8E93;
  margin: 4px 0 0;
}

.ios-stats-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 12px;
  padding: 16px;
}

.ios-stat-card {
  border-radius: 20px;
  padding: 18px;
  color: #fff;
  cursor: pointer;
  transition: transform 0.15s;
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.ios-stat-card:active {
  transform: scale(0.97);
}

.grad-blue { background: linear-gradient(135deg, #007AFF, #5AC8FA); }
.grad-green { background: linear-gradient(135deg, #34C759, #30D158); }
.grad-orange { background: linear-gradient(135deg, #FF9500, #FF6B00); }
.grad-purple { background: linear-gradient(135deg, #AF52DE, #BF5AF2); }

.ios-stat-num {
  font-size: 32px;
  font-weight: 700;
  line-height: 1;
}

.ios-stat-label {
  font-size: 13px;
  opacity: 0.9;
  font-weight: 500;
}

.ios-section-header {
  font-size: 22px;
  font-weight: 700;
  color: #000;
  padding: 8px 20px 12px;
  letter-spacing: -0.2px;
}

.ios-actions {
  display: flex;
  justify-content: space-around;
  padding: 0 16px 24px;
}

.ios-action {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  cursor: pointer;
  font-size: 12px;
  color: #3C3C43;
  font-weight: 500;
}

.ios-action:active {
  opacity: 0.6;
}

.ios-action-icon {
  width: 52px;
  height: 52px;
  border-radius: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
}

/* ========== PC 桌面端 ========== */
.home-view {
  max-width: 1200px;
  margin: 0 auto;
}

.welcome-section {
  margin-bottom: 32px;
}

.welcome-title {
  font-size: 28px;
  font-weight: 600;
  color: var(--el-text-color-primary);
  margin: 0 0 8px;
}

.welcome-subtitle {
  font-size: 15px;
  color: var(--el-text-color-secondary);
  margin: 0;
}

.stat-card {
  display: flex;
  align-items: center;
  padding: 24px;
  border-radius: 12px;
  transition: transform 0.2s;
}

.stat-card:hover {
  transform: translateY(-2px);
}

.stat-icon {
  width: 56px;
  height: 56px;
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 16px;
  color: #fff;
}

.stat-devices .stat-icon { background: linear-gradient(135deg, #409eff, #66b1ff); }
.stat-online .stat-icon { background: linear-gradient(135deg, #67c23a, #85ce61); }
.stat-alerts .stat-icon { background: linear-gradient(135deg, #e6a23c, #f0c060); }
.stat-missions .stat-icon { background: linear-gradient(135deg, #909399, #b4b4b8); }

.stat-value {
  font-size: 28px;
  font-weight: 700;
  color: var(--el-text-color-primary);
}

.stat-label {
  font-size: 13px;
  color: var(--el-text-color-secondary);
  margin-top: 4px;
}
</style>
