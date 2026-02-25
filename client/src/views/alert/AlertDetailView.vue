<template>
  <el-dialog
    v-model="dialogVisible"
    title="预警详情"
    :width="isMobile ? '100%' : '900px'"
    :fullscreen="isMobile"
    destroy-on-close
    @close="handleClose"
  >
    <div v-loading="loading" class="alert-detail" :class="{ 'alert-detail-mobile': isMobile }">
      <template v-if="isMobile">
        <div class="mobile-detail-stack">
          <div class="mobile-snapshot-wrap">
            <img
              v-if="detail?.snapshot_url"
              :src="detail.snapshot_url"
              alt="预警截图"
              class="mobile-snapshot-img"
            />
            <div v-else class="mobile-snapshot-placeholder">暂无截图</div>
          </div>
          <div v-if="detail?.video_clip_url" class="mobile-video-wrap">
            <video
              :src="detail.video_clip_url"
              controls
              class="mobile-video-player"
            />
          </div>
          <div v-else-if="detail" class="mobile-video-placeholder">暂无视频</div>
          <div class="mobile-info-cards">
            <div class="mobile-info-card">
              <div class="mobile-card-row">
                <span class="label">预警时间</span>
                <span>{{ formatTime(detail?.alert_time) }}</span>
              </div>
              <div class="mobile-card-row">
                <span class="label">预警类型</span>
                <span>{{ detail?.alert_type || '-' }}</span>
              </div>
              <div class="mobile-card-row">
                <span class="label">预警等级</span>
                <el-tag v-if="detail" :type="levelTag(detail.alert_level).type" size="small">
                  {{ levelTag(detail.alert_level).label }}
                </el-tag>
                <span v-else>-</span>
              </div>
              <div class="mobile-card-row">
                <span class="label">置信度</span>
                <span>{{ detail ? `${(detail.confidence * 100).toFixed(1)}%` : '-' }}</span>
              </div>
              <div class="mobile-card-row">
                <span class="label">GPS 位置</span>
                <span>{{ gpsText }}</span>
              </div>
              <div class="mobile-card-row">
                <span class="label">设备信息</span>
                <span>{{ detail?.device_name || detail?.device_id || '-' }}</span>
              </div>
              <div class="mobile-card-row">
                <span class="label">误报状态</span>
                <el-tag v-if="detail" :type="detail.is_false_alarm ? 'info' : 'success'" size="small">
                  {{ detail.is_false_alarm ? '已标记误报' : '正常' }}
                </el-tag>
                <span v-else>-</span>
              </div>
            </div>
          </div>
          <div v-if="detail && !detail.is_false_alarm" class="mobile-fixed-footer">
            <el-button
              type="warning"
              class="mobile-mark-btn"
              :loading="markLoading"
              @click="handleMarkFalseAlarm"
            >
              标记为误报
            </el-button>
          </div>
        </div>
      </template>

      <template v-else>
        <div class="detail-layout">
          <div class="media-section">
            <div class="snapshot-wrap">
              <img
                v-if="detail?.snapshot_url"
                :src="detail.snapshot_url"
                alt="预警截图"
                class="snapshot-img"
              />
              <div v-else class="snapshot-placeholder">暂无截图</div>
            </div>
            <div v-if="detail?.video_clip_url" class="video-wrap">
              <video
                :src="detail.video_clip_url"
                controls
                class="video-player"
              />
            </div>
            <div v-else-if="detail" class="video-placeholder">暂无视频</div>
          </div>
          <div class="info-section">
            <el-descriptions :column="1" border size="small">
              <el-descriptions-item label="预警时间">
                {{ formatTime(detail?.alert_time) }}
              </el-descriptions-item>
              <el-descriptions-item label="预警类型">
                {{ detail?.alert_type || '-' }}
              </el-descriptions-item>
              <el-descriptions-item label="预警等级">
                <el-tag v-if="detail" :type="levelTag(detail.alert_level).type" size="small">
                  {{ levelTag(detail.alert_level).label }}
                </el-tag>
                <span v-else>-</span>
              </el-descriptions-item>
              <el-descriptions-item label="置信度">
                {{ detail ? `${(detail.confidence * 100).toFixed(1)}%` : '-' }}
              </el-descriptions-item>
              <el-descriptions-item label="GPS 位置">
                {{ gpsText }}
              </el-descriptions-item>
              <el-descriptions-item label="设备信息">
                {{ detail?.device_name || detail?.device_id || '-' }}
              </el-descriptions-item>
              <el-descriptions-item label="误报状态">
                <el-tag v-if="detail" :type="detail.is_false_alarm ? 'info' : 'success'" size="small">
                  {{ detail.is_false_alarm ? '已标记误报' : '正常' }}
                </el-tag>
                <span v-else>-</span>
              </el-descriptions-item>
            </el-descriptions>
            <div v-if="detail && !detail.is_false_alarm" class="action-row">
              <el-button type="warning" size="small" @click="handleMarkFalseAlarm" :loading="markLoading">
                标记为误报
              </el-button>
            </div>
          </div>
        </div>
      </template>
    </div>
  </el-dialog>
</template>

<script setup lang="ts">
import { ref, computed, watch } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getAlertDetail } from '@/api/alert'
import { submitFeedback } from '@/api/detection'

const LEVEL_MAP: Record<number, { label: string; type: '' | 'success' | 'info' | 'warning' | 'danger' }> = {
  1: { label: '普通', type: 'info' },
  2: { label: '重要', type: 'warning' },
  3: { label: '紧急', type: 'danger' },
}

const levelTag = (level: number) => LEVEL_MAP[level] || { label: '未知', type: 'info' }

function formatTime(val: string | undefined) {
  if (!val) return '-'
  try {
    const d = new Date(val)
    return d.toLocaleString('zh-CN')
  } catch {
    return val
  }
}

const props = withDefaults(
  defineProps<{
    visible: boolean
    alertId: string | null
    isMobile?: boolean
  }>(),
  { isMobile: false }
)

const emit = defineEmits<{
  (e: 'update:visible', v: boolean): void
  (e: 'marked-false-alarm'): void
}>()

const dialogVisible = computed({
  get: () => props.visible,
  set: (v) => emit('update:visible', v),
})

const loading = ref(false)
const markLoading = ref(false)
const detail = ref<any>(null)

const gpsText = computed(() => {
  const d = detail.value
  if (!d) return '-'
  if (d.latitude != null && d.longitude != null) {
    return `${d.latitude.toFixed(6)}, ${d.longitude.toFixed(6)}`
  }
  return '-'
})

async function loadDetail() {
  if (!props.alertId) {
    detail.value = null
    return
  }
  loading.value = true
  try {
    detail.value = await getAlertDetail(props.alertId)
  } catch {
    detail.value = null
  } finally {
    loading.value = false
  }
}

async function handleMarkFalseAlarm() {
  if (!detail.value?.id) return
  try {
    await ElMessageBox.confirm('确定将此预警标记为误报？', '标记误报', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning',
    })
    markLoading.value = true
    await submitFeedback({ alert_id: detail.value.id, is_false_alarm: true })
    ElMessage.success('已标记为误报')
    emit('marked-false-alarm')
  } catch (e) {
    if (e !== 'cancel') throw e
  } finally {
    markLoading.value = false
  }
}

function handleClose() {
  detail.value = null
}

watch(
  () => [props.visible, props.alertId] as const,
  ([visible, id]) => {
    if (visible && id) {
      loadDetail()
    } else {
      detail.value = null
    }
  },
  { immediate: true }
)
</script>

<style scoped>
.alert-detail {
  min-height: 200px;
}

.detail-layout {
  display: flex;
  gap: 24px;
}

.media-section {
  flex: 0 0 420px;
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.snapshot-wrap {
  background: var(--el-fill-color-light);
  border-radius: 8px;
  overflow: hidden;
  min-height: 280px;
}

.snapshot-img {
  width: 100%;
  display: block;
}

.snapshot-placeholder {
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 280px;
  color: var(--el-text-color-secondary);
}

.video-wrap {
  background: #000;
  border-radius: 8px;
  overflow: hidden;
}

.video-player {
  width: 100%;
  max-height: 200px;
}

.video-placeholder {
  padding: 16px;
  text-align: center;
  color: var(--el-text-color-secondary);
  background: var(--el-fill-color-lighter);
  border-radius: 8px;
}

.info-section {
  flex: 1;
  min-width: 0;
}

.action-row {
  margin-top: 16px;
}

.alert-detail-mobile {
  min-height: auto;
}

.mobile-detail-stack {
  display: flex;
  flex-direction: column;
  gap: 16px;
  padding-bottom: 80px;
}

.mobile-snapshot-wrap {
  width: 100%;
  background: #000;
  overflow: hidden;
}

.mobile-snapshot-img {
  width: 100%;
  display: block;
  vertical-align: top;
}

.mobile-snapshot-placeholder {
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 200px;
  color: var(--el-text-color-secondary);
  background: var(--el-fill-color-light);
}

.mobile-video-wrap {
  width: 100%;
  background: #000;
  overflow: hidden;
}

.mobile-video-player {
  width: 100%;
  max-height: 200px;
}

.mobile-video-placeholder {
  padding: 16px;
  text-align: center;
  color: var(--el-text-color-secondary);
  background: var(--el-fill-color-lighter);
  border-radius: 8px;
}

.mobile-info-cards {
  padding: 0 16px;
}

.mobile-info-card {
  background: #fff;
  border-radius: 12px;
  padding: 16px;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.08);
}

.mobile-info-card .mobile-card-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 10px 0;
  font-size: 14px;
  color: #606266;
  border-bottom: 1px solid #f0f0f0;
}

.mobile-info-card .mobile-card-row:last-child {
  border-bottom: none;
}

.mobile-info-card .mobile-card-row .label {
  color: #909399;
  min-width: 80px;
}

.mobile-fixed-footer {
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  padding: 12px 16px;
  padding-bottom: calc(12px + env(safe-area-inset-bottom, 0));
  background: #fff;
  border-top: 1px solid #ebeef5;
  z-index: 10;
}

.mobile-mark-btn {
  width: 100%;
}
</style>
