<template>
  <div class="alert-list-view">
    <template v-if="isMobile">
      <div class="ios-page-top">
        <h1 class="ios-page-title">预警</h1>
        <button class="ios-export-btn" @click="handleExport" :disabled="exportLoading">
          <el-icon :size="16"><Download /></el-icon>
        </button>
      </div>

      <div class="ios-time-bar">
        <span
          v-for="opt in timePresetOptions"
          :key="opt.value"
          class="ios-time-pill"
          :class="{ active: mobileTimePreset === opt.value }"
          @click="selectTimePreset(opt.value)"
        >{{ opt.label }}</span>
        <span
          class="ios-time-pill"
          :class="{ active: mobileTimePreset === 'custom' }"
          @click="mobileTimePreset = mobileTimePreset === 'custom' ? null : 'custom'; onMobileTimePresetChange()"
        >自定义</span>
      </div>
      <div v-if="mobileTimePreset === 'custom'" class="ios-date-range">
        <el-date-picker
          v-model="customStartDate"
          type="date"
          placeholder="开始日期"
          size="default"
          style="flex:1"
          value-format="YYYY-MM-DD"
          @change="onCustomDateChange"
        />
        <span class="ios-date-sep">—</span>
        <el-date-picker
          v-model="customEndDate"
          type="date"
          placeholder="结束日期"
          size="default"
          style="flex:1"
          value-format="YYYY-MM-DD"
          @change="onCustomDateChange"
        />
      </div>

      <div class="ios-alert-filters">
        <el-select v-model="filterForm.device_id" placeholder="设备" clearable size="default" style="flex:1">
          <el-option v-for="d in deviceOptions" :key="d.id" :label="d.name" :value="d.id" />
        </el-select>
        <el-select v-model="filterForm.alert_level" placeholder="等级" clearable size="default" style="flex:1">
          <el-option label="普通" :value="1" />
          <el-option label="重要" :value="2" />
          <el-option label="紧急" :value="3" />
        </el-select>
        <el-button type="primary" round size="default" @click="handleSearch">查询</el-button>
      </div>

      <div class="ios-alert-list" v-loading="loading">
        <div v-if="tableData.length === 0 && !loading" class="mobile-empty">
          <el-empty description="暂无预警记录" :image-size="80" />
        </div>
        <div
          v-for="row in tableData"
          :key="row.id"
          class="ios-alert-item"
          @click="handleViewDetail(row)"
        >
          <div class="ios-alert-left">
            <div
              class="ios-alert-level-bar"
              :class="'level-' + row.alert_level"
            />
          </div>
          <div class="ios-alert-body">
            <div class="ios-alert-top">
              <span class="ios-alert-type">{{ row.alert_type || '预警' }}</span>
              <span class="ios-alert-conf">{{ (row.confidence * 100).toFixed(0) }}%</span>
            </div>
            <div class="ios-alert-meta">
              <span>{{ row.device_name || '-' }}</span>
              <span class="ios-alert-time">{{ formatTime(row.alert_time) }}</span>
            </div>
          </div>
          <div class="ios-alert-right">
            <el-tag
              :type="levelTag(row.alert_level).type"
              size="small"
              effect="dark"
              round
            >{{ levelTag(row.alert_level).label }}</el-tag>
          </div>
        </div>
      </div>

      <div v-if="pagination.total > pagination.size" class="mobile-pagination">
        <el-pagination
          v-model:current-page="pagination.page"
          :total="pagination.total"
          :page-size="pagination.size"
          layout="prev, pager, next"
          small
          @current-change="fetchAlerts"
        />
      </div>
    </template>

    <template v-else>
      <div class="page-header">
        <h2 class="page-title">预警记录</h2>
        <el-button type="primary" @click="handleExport" :loading="exportLoading">
          <el-icon><Download /></el-icon>
          导出
        </el-button>
      </div>

      <el-card class="filter-card" shadow="never">
        <el-form :inline="true" :model="filterForm" class="filter-form">
          <el-form-item label="时间范围">
            <el-date-picker
              v-model="filterForm.timeRange"
              type="datetimerange"
              range-separator="至"
              start-placeholder="开始时间"
              end-placeholder="结束时间"
              value-format="YYYY-MM-DDTHH:mm:ss.SSSZ"
              style="width: 360px"
            />
          </el-form-item>
          <el-form-item label="设备">
            <el-select
              v-model="filterForm.device_id"
              placeholder="全部"
              clearable
              style="width: 180px"
            >
              <el-option
                v-for="d in deviceOptions"
                :key="d.id"
                :label="d.name"
                :value="d.id"
              />
            </el-select>
          </el-form-item>
          <el-form-item label="预警类型">
            <el-input
              v-model="filterForm.alert_type"
              placeholder="输入类型"
              clearable
              style="width: 140px"
            />
          </el-form-item>
          <el-form-item label="预警等级">
            <el-select
              v-model="filterForm.alert_level"
              placeholder="全部"
              clearable
              style="width: 120px"
            >
              <el-option label="普通" :value="1" />
              <el-option label="重要" :value="2" />
              <el-option label="紧急" :value="3" />
            </el-select>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="handleSearch">查询</el-button>
            <el-button @click="handleReset">重置</el-button>
          </el-form-item>
        </el-form>
      </el-card>

      <el-card shadow="never" class="table-card">
        <el-table :data="tableData" v-loading="loading" stripe style="width: 100%">
          <el-table-column prop="alert_time" label="预警时间" min-width="170">
            <template #default="{ row }">
              {{ formatTime(row.alert_time) }}
            </template>
          </el-table-column>
          <el-table-column prop="device_name" label="设备名称" min-width="140" show-overflow-tooltip />
          <el-table-column prop="alert_type" label="预警类型" min-width="120" show-overflow-tooltip />
          <el-table-column label="预警等级" width="100">
            <template #default="{ row }">
              <el-tag :type="levelTag(row.alert_level).type" size="small">
                {{ levelTag(row.alert_level).label }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="置信度" width="100" align="right">
            <template #default="{ row }">
              {{ (row.confidence * 100).toFixed(1) }}%
            </template>
          </el-table-column>
          <el-table-column label="是否误报" width="100">
            <template #default="{ row }">
              <el-tag :type="row.is_false_alarm ? 'info' : 'success'" size="small">
                {{ row.is_false_alarm ? '是' : '否' }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="180" fixed="right">
            <template #default="{ row }">
              <el-button link type="primary" size="small" @click="handleViewDetail(row)">
                查看详情
              </el-button>
              <el-button
                v-if="!row.is_false_alarm"
                link
                type="warning"
                size="small"
                @click="handleMarkFalseAlarm(row)"
              >
                标记误报
              </el-button>
            </template>
          </el-table-column>
        </el-table>

        <div class="pagination-wrapper">
          <el-pagination
            v-model:current-page="pagination.page"
            v-model:page-size="pagination.size"
            :total="pagination.total"
            :page-sizes="[10, 20, 50]"
            layout="total, sizes, prev, pager, next, jumper"
            @size-change="fetchAlerts"
            @current-change="fetchAlerts"
          />
        </div>
      </el-card>
    </template>

    <AlertDetailView
      v-model:visible="detailVisible"
      :alert-id="currentAlertId"
      :is-mobile="isMobile"
      @marked-false-alarm="handleMarkedFalseAlarm"
    />
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted, onUnmounted } from 'vue'
import { Download } from '@element-plus/icons-vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getAlerts, exportAlerts } from '@/api/alert'
import { getDevices } from '@/api/device'
import { submitFeedback } from '@/api/detection'
import AlertDetailView from './AlertDetailView.vue'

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

const windowWidth = ref(window.innerWidth)
const isMobile = computed(() => windowWidth.value < 768)

function onResize() {
  windowWidth.value = window.innerWidth
}

function getTimeRangeByPreset(preset: string | null): [string, string] | null {
  if (!preset) return null
  const end = new Date()
  const start = new Date()
  if (preset === 'today') {
    start.setHours(0, 0, 0, 0)
  } else if (preset === 'week') {
    start.setDate(start.getDate() - 7)
  } else if (preset === 'month') {
    start.setDate(start.getDate() - 30)
  } else {
    return null
  }
  return [start.toISOString(), end.toISOString()]
}

const mobileTimePreset = ref<string | null>(null)
const customStartDate = ref<string | null>(null)
const customEndDate = ref<string | null>(null)

const timePresetOptions = [
  { label: '今天', value: 'today' },
  { label: '近7天', value: 'week' },
  { label: '近30天', value: 'month' },
]

function selectTimePreset(value: string) {
  mobileTimePreset.value = mobileTimePreset.value === value ? null : value
  onMobileTimePresetChange()
}

function onMobileTimePresetChange() {
  if (mobileTimePreset.value === 'custom') return
  filterForm.timeRange = getTimeRangeByPreset(mobileTimePreset.value)
  handleSearch()
}

function onCustomDateChange() {
  if (customStartDate.value && customEndDate.value) {
    filterForm.timeRange = [
      new Date(customStartDate.value + 'T00:00:00').toISOString(),
      new Date(customEndDate.value + 'T23:59:59').toISOString(),
    ]
    handleSearch()
  }
}

const loading = ref(false)
const exportLoading = ref(false)
const tableData = ref<any[]>([])
const deviceOptions = ref<any[]>([])
const filterForm = reactive({
  timeRange: null as [string, string] | null,
  device_id: undefined as string | undefined,
  alert_type: '',
  alert_level: undefined as number | undefined,
})
const pagination = reactive({ page: 1, size: 20, total: 0 })

const detailVisible = ref(false)
const currentAlertId = ref<string | null>(null)

async function fetchDevices() {
  try {
    const res: any = await getDevices({ page: 1, size: 500 })
    deviceOptions.value = res?.records || []
  } catch {
    deviceOptions.value = []
  }
}

async function fetchAlerts() {
  loading.value = true
  try {
    const params: any = { page: pagination.page, size: pagination.size }
    if (filterForm.device_id) params.device_id = filterForm.device_id
    if (filterForm.alert_type) params.alert_type = filterForm.alert_type
    if (filterForm.alert_level != null) params.alert_level = filterForm.alert_level
    if (filterForm.timeRange && filterForm.timeRange.length === 2) {
      params.start_time = filterForm.timeRange[0]
      params.end_time = filterForm.timeRange[1]
    }
    const res: any = await getAlerts(params)
    tableData.value = res?.records || []
    pagination.total = res?.total ?? 0
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  pagination.page = 1
  fetchAlerts()
}

function handleReset() {
  mobileTimePreset.value = null
  customStartDate.value = null
  customEndDate.value = null
  filterForm.timeRange = null
  filterForm.device_id = undefined
  filterForm.alert_type = ''
  filterForm.alert_level = undefined
  handleSearch()
}

function handleViewDetail(row: any) {
  currentAlertId.value = row.id
  detailVisible.value = true
}

async function handleMarkFalseAlarm(row: any) {
  try {
    await ElMessageBox.confirm('确定将此预警标记为误报？', '标记误报', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning',
    })
    await submitFeedback({ alert_id: row.id, is_false_alarm: true })
    ElMessage.success('已标记为误报')
    fetchAlerts()
  } catch (e) {
    if (e !== 'cancel') throw e
  }
}

function handleMarkedFalseAlarm() {
  detailVisible.value = false
  fetchAlerts()
}

async function handleExport() {
  exportLoading.value = true
  try {
    const params: any = {}
    if (filterForm.device_id) params.device_id = filterForm.device_id
    if (filterForm.alert_type) params.alert_type = filterForm.alert_type
    if (filterForm.timeRange && filterForm.timeRange.length === 2) {
      params.start_time = filterForm.timeRange[0]
      params.end_time = filterForm.timeRange[1]
    }
    const blob: Blob = await exportAlerts(params)
    const url = URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = `alerts_export_${new Date().toISOString().slice(0, 10)}.csv`
    a.click()
    URL.revokeObjectURL(url)
    ElMessage.success('导出成功')
  } catch (e) {
    ElMessage.error('导出失败')
  } finally {
    exportLoading.value = false
  }
}

onMounted(() => {
  window.addEventListener('resize', onResize)
  fetchDevices()
  fetchAlerts()
})

onUnmounted(() => {
  window.removeEventListener('resize', onResize)
})
</script>

<style scoped>
.alert-list-view {
  max-width: 1400px;
  margin: 0 auto;
}

.page-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 16px;
}

.page-title {
  font-size: 20px;
  font-weight: 600;
  margin: 0;
  color: var(--el-text-color-primary);
}

.filter-card {
  margin-bottom: 16px;
}

.filter-form {
  display: flex;
  flex-wrap: wrap;
  gap: 0;
}

.table-card :deep(.el-card__body) {
  padding: 0;
}

.pagination-wrapper {
  display: flex;
  justify-content: flex-end;
  padding: 16px;
}

.ios-page-header {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  padding: 0 16px 8px;
}

.ios-card-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
  min-height: 200px;
}

.ios-card .alert-time {
  font-size: 13px;
  color: var(--ios-gray, #8E8E93);
}

.mobile-pagination {
  display: flex;
  justify-content: center;
  padding: 16px;
}

.ios-export-btn {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  border: none;
  background: rgba(0, 122, 255, 0.1);
  color: #007AFF;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}

.ios-export-btn:active {
  background: rgba(0, 122, 255, 0.2);
}

.ios-time-bar {
  display: flex;
  gap: 8px;
  padding: 8px 16px;
  overflow-x: auto;
  -webkit-overflow-scrolling: touch;
}

.ios-time-bar::-webkit-scrollbar {
  display: none;
}

.ios-time-pill {
  flex-shrink: 0;
  padding: 7px 18px;
  border-radius: 20px;
  font-size: 14px;
  font-weight: 500;
  color: #000;
  background: rgba(118, 118, 128, 0.12);
  cursor: pointer;
  transition: all 0.2s;
  white-space: nowrap;
}

.ios-time-pill.active {
  color: #fff;
  background: #007AFF;
}

.ios-date-range {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 0 16px 8px;
}

.ios-date-sep {
  font-size: 15px;
  color: #C7C7CC;
  flex-shrink: 0;
}

.ios-alert-filters {
  display: flex;
  gap: 8px;
  padding: 0 16px 12px;
}

.ios-alert-list {
  padding: 0 16px 16px;
}

.ios-alert-item {
  display: flex;
  align-items: center;
  background: #fff;
  border-radius: 14px;
  padding: 14px;
  margin-bottom: 10px;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.06);
  cursor: pointer;
  transition: transform 0.12s;
}

.ios-alert-item:active {
  transform: scale(0.98);
}

.ios-alert-left {
  margin-right: 12px;
}

.ios-alert-level-bar {
  width: 4px;
  height: 40px;
  border-radius: 2px;
}

.ios-alert-level-bar.level-1 { background: #007AFF; }
.ios-alert-level-bar.level-2 { background: #FF9500; }
.ios-alert-level-bar.level-3 { background: #FF3B30; }

.ios-alert-body {
  flex: 1;
  min-width: 0;
}

.ios-alert-top {
  display: flex;
  align-items: baseline;
  gap: 8px;
  margin-bottom: 4px;
}

.ios-alert-type {
  font-size: 16px;
  font-weight: 600;
  color: #000;
}

.ios-alert-conf {
  font-size: 13px;
  color: #8E8E93;
}

.ios-alert-meta {
  display: flex;
  gap: 12px;
  font-size: 13px;
  color: #8E8E93;
}

.ios-alert-time {
  white-space: nowrap;
}

.ios-alert-right {
  margin-left: 8px;
  flex-shrink: 0;
}
</style>
