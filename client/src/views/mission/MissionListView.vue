<template>
  <div class="mission-list-view">
    <template v-if="isMobile">
      <div class="ios-page-top">
        <h1 class="ios-page-title">飞行任务</h1>
      </div>

      <div class="ios-filter-bar">
        <el-select
          v-model="filterForm.device_id"
          placeholder="设备"
          clearable
          size="small"
          style="min-width: 100px"
        >
          <el-option
            v-for="d in deviceOptions"
            :key="d.id"
            :label="d.name"
            :value="d.id"
          />
        </el-select>
        <el-select
          v-model="filterForm.status"
          placeholder="状态"
          clearable
          size="small"
          style="min-width: 90px"
        >
          <el-option label="准备中" :value="0" />
          <el-option label="进行中" :value="1" />
          <el-option label="已完成" :value="2" />
          <el-option label="异常" :value="3" />
        </el-select>
        <el-button type="primary" size="small" @click="handleSearch">查询</el-button>
        <el-button size="small" @click="handleReset">重置</el-button>
      </div>

      <div class="mobile-page-content" v-loading="loading">
        <div v-if="tableData.length === 0 && !loading" class="mobile-empty">
          <el-empty description="暂无任务" />
        </div>
        <div
          v-for="item in tableData"
          :key="item.id"
          class="ios-card"
        >
          <div class="ios-card-header">
            <span class="ios-card-title">{{ item.device_name || '-' }}</span>
            <el-tag :type="statusTag(item.status).type" size="small">
              {{ statusTag(item.status).label }}
            </el-tag>
          </div>
          <div class="ios-card-row">
            <span class="label">开始时间</span>
            <span>{{ formatTime(item.start_time) }}</span>
          </div>
          <div class="ios-card-row">
            <span class="label">结束时间</span>
            <span>{{ formatTime(item.end_time) }}</span>
          </div>
          <div class="ios-card-row">
            <span class="label">飞行时长</span>
            <span>{{ item.flight_duration != null ? formatDuration(item.flight_duration) : '-' }}</span>
          </div>
          <div class="ios-card-row">
            <span class="label">检测数</span>
            <span>{{ item.detection_count ?? 0 }}</span>
          </div>
          <div class="ios-card-row">
            <span class="label">预警数</span>
            <span>{{ item.alert_count ?? 0 }}</span>
          </div>
          <div class="ios-card-actions">
            <el-button
              v-if="item.status === 0"
              size="small"
              type="primary"
              plain
              @click="handleStart(item)"
            >开始</el-button>
            <el-button
              v-if="item.status === 1"
              size="small"
              type="success"
              plain
              @click="handleComplete(item)"
            >完成</el-button>
            <el-button size="small" plain @click="handleGenerateReport(item)">生成报告</el-button>
            <el-button size="small" plain @click="handleViewReport(item)">查看报告</el-button>
          </div>
        </div>

        <div v-if="pagination.total > pagination.size" class="mobile-pagination">
          <el-pagination
            v-model:current-page="pagination.page"
            :total="pagination.total"
            :page-size="pagination.size"
            layout="prev, pager, next"
            small
            @current-change="fetchMissions"
          />
        </div>
      </div>

      <el-button
        type="primary"
        class="mobile-fab"
        circle
        @click="openCreateDialog"
      >
        <el-icon :size="24"><Plus /></el-icon>
      </el-button>
    </template>

    <template v-else>
      <div class="page-header">
        <h2 class="page-title">飞行任务</h2>
        <el-button type="primary" @click="openCreateDialog">
          <el-icon><Plus /></el-icon>
          创建任务
        </el-button>
      </div>

      <el-card class="filter-card" shadow="never">
        <el-form :inline="true" :model="filterForm" class="filter-form">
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
          <el-form-item label="状态">
            <el-select v-model="filterForm.status" placeholder="全部" clearable style="width: 140px">
              <el-option label="准备中" :value="0" />
              <el-option label="进行中" :value="1" />
              <el-option label="已完成" :value="2" />
              <el-option label="异常" :value="3" />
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
          <el-table-column prop="device_name" label="设备名称" min-width="140" show-overflow-tooltip />
          <el-table-column label="状态" width="100">
            <template #default="{ row }">
              <el-tag :type="statusTag(row.status).type" size="small">
                {{ statusTag(row.status).label }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="开始时间" min-width="160">
            <template #default="{ row }">
              {{ formatTime(row.start_time) }}
            </template>
          </el-table-column>
          <el-table-column label="结束时间" min-width="160">
            <template #default="{ row }">
              {{ formatTime(row.end_time) }}
            </template>
          </el-table-column>
          <el-table-column label="飞行时长" width="100">
            <template #default="{ row }">
              {{ row.flight_duration != null ? formatDuration(row.flight_duration) : '-' }}
            </template>
          </el-table-column>
          <el-table-column prop="detection_count" label="检测数" width="90" align="right" />
          <el-table-column prop="alert_count" label="预警数" width="90" align="right" />
          <el-table-column label="操作" width="280" fixed="right">
            <template #default="{ row }">
              <el-button
                v-if="row.status === 0"
                link
                type="primary"
                size="small"
                @click="handleStart(row)"
              >
                开始任务
              </el-button>
              <el-button
                v-if="row.status === 1"
                link
                type="success"
                size="small"
                @click="handleComplete(row)"
              >
                完成任务
              </el-button>
              <el-button
                link
                type="primary"
                size="small"
                @click="handleGenerateReport(row)"
              >
                生成报告
              </el-button>
              <el-button
                link
                type="primary"
                size="small"
                @click="handleViewReport(row)"
              >
                查看报告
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
            @size-change="fetchMissions"
            @current-change="fetchMissions"
          />
        </div>
      </el-card>
    </template>

    <el-dialog
      v-model="createVisible"
      title="创建任务"
      :width="isMobile ? undefined : '480px'"
      destroy-on-close
      @close="resetCreateForm"
    >
      <el-form
        :model="createForm"
        :label-width="isMobile ? undefined : '100px'"
        :label-position="isMobile ? 'top' : 'right'"
        :size="isMobile ? 'large' : 'default'"
      >
        <el-form-item label="设备" required>
          <el-select v-model="createForm.device_id" placeholder="请选择设备" style="width: 100%">
            <el-option
              v-for="d in deviceOptions"
              :key="d.id"
              :label="d.name"
              :value="d.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="检测模板">
          <el-select v-model="createForm.template_id" placeholder="可选" clearable style="width: 100%">
            <el-option
              v-for="t in templateOptions"
              :key="t.id"
              :label="t.name"
              :value="t.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="AI 模型">
          <el-input v-model="createForm.model_id" placeholder="可选" clearable />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="createVisible = false">取消</el-button>
        <el-button type="primary" @click="handleCreate" :loading="createLoading">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import { Plus } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { createMission, getMissions, startMission, completeMission } from '@/api/mission'
import { getDevices } from '@/api/device'
import { getTemplates } from '@/api/template'

const windowWidth = ref(window.innerWidth)
const isMobile = computed(() => windowWidth.value < 768)
function onResize() { windowWidth.value = window.innerWidth }

const STATUS_MAP: Record<number, { label: string; type: '' | 'success' | 'info' | 'warning' | 'danger' }> = {
  0: { label: '准备中', type: 'info' },
  1: { label: '进行中', type: 'primary' },
  2: { label: '已完成', type: 'success' },
  3: { label: '异常', type: 'danger' },
}

const statusTag = (s: number) => STATUS_MAP[s] || { label: '未知', type: 'info' }

function formatTime(val: string | undefined) {
  if (!val) return '-'
  try {
    const d = new Date(val)
    return d.toLocaleString('zh-CN')
  } catch {
    return val
  }
}

function formatDuration(seconds: number) {
  if (seconds < 60) return `${seconds}秒`
  const m = Math.floor(seconds / 60)
  const s = seconds % 60
  return s > 0 ? `${m}分${s}秒` : `${m}分`
}

const router = useRouter()
const loading = ref(false)
const tableData = ref<any[]>([])
const deviceOptions = ref<any[]>([])
const templateOptions = ref<any[]>([])
const filterForm = reactive({
  device_id: undefined as string | undefined,
  status: undefined as number | undefined,
})
const pagination = reactive({ page: 1, size: 20, total: 0 })

const createVisible = ref(false)
const createLoading = ref(false)
const createForm = reactive({
  device_id: '' as string,
  template_id: undefined as string | undefined,
  model_id: '' as string,
})

async function fetchDevices() {
  try {
    const res: any = await getDevices({ page: 1, size: 500 })
    deviceOptions.value = res?.records || []
  } catch {
    deviceOptions.value = []
  }
}

async function fetchTemplates() {
  try {
    const res: any = await getTemplates({ page: 1, size: 500 })
    templateOptions.value = res?.records || []
  } catch {
    templateOptions.value = []
  }
}

async function fetchMissions() {
  loading.value = true
  try {
    const params: any = { page: pagination.page, size: pagination.size }
    if (filterForm.device_id) params.device_id = filterForm.device_id
    if (filterForm.status != null) params.status = filterForm.status
    const res: any = await getMissions(params)
    tableData.value = res?.records || []
    pagination.total = res?.total ?? 0
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  pagination.page = 1
  fetchMissions()
}

function handleReset() {
  filterForm.device_id = undefined
  filterForm.status = undefined
  handleSearch()
}

function openCreateDialog() {
  createForm.device_id = ''
  createForm.template_id = undefined
  createForm.model_id = undefined
  createVisible.value = true
}

function resetCreateForm() {
  createForm.device_id = ''
  createForm.template_id = undefined
  createForm.model_id = undefined
}

async function handleCreate() {
  if (!createForm.device_id) {
    ElMessage.warning('请选择设备')
    return
  }
  createLoading.value = true
  try {
    await createMission({
      device_id: createForm.device_id,
      template_id: createForm.template_id,
      model_id: createForm.model_id || undefined,
    })
    ElMessage.success('创建成功')
    createVisible.value = false
    fetchMissions()
  } finally {
    createLoading.value = false
  }
}

async function handleStart(row: any) {
  try {
    await startMission(row.id)
    ElMessage.success('任务已开始')
    fetchMissions()
  } catch (e) {
    ElMessage.error('操作失败')
  }
}

async function handleComplete(row: any) {
  try {
    await completeMission(row.id)
    ElMessage.success('任务已完成')
    fetchMissions()
  } catch (e) {
    ElMessage.error('操作失败')
  }
}

async function handleGenerateReport(row: any) {
  try {
    const { generateReport } = await import('@/api/report')
    const report: any = await generateReport({ mission_id: row.id })
    ElMessage.success('报告生成成功')
    if (report?.id) {
      router.push({ path: `/report/${report.id}` })
    } else {
      router.push({ path: '/report', query: { mission_id: row.id } })
    }
  } catch (e) {
    ElMessage.error('报告生成失败')
  }
}

async function handleViewReport(row: any) {
  try {
    const { getReports } = await import('@/api/report')
    const res: any = await getReports({ mission_id: row.id, page: 1, size: 1 })
    const reports = res?.records || []
    if (reports.length > 0) {
      router.push({ path: `/report/${reports[0].id}` })
    } else {
      router.push({ path: '/report', query: { mission_id: row.id } })
    }
  } catch {
    router.push({ path: '/report', query: { mission_id: row.id } })
  }
}

onMounted(() => {
  window.addEventListener('resize', onResize)
  fetchDevices()
  fetchTemplates()
  fetchMissions()
})

onUnmounted(() => {
  window.removeEventListener('resize', onResize)
})
</script>

<style scoped>
.mission-list-view {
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

.mobile-empty {
  padding: 40px 0;
}

.mobile-pagination {
  display: flex;
  justify-content: center;
  padding: 16px 0 20px;
}
</style>
