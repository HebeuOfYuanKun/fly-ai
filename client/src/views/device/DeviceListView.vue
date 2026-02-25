<template>
  <!-- 移动端布局 -->
  <div v-if="isMobile" class="device-mobile">
    <div class="ios-page-top">
      <h1 class="ios-page-title">设备</h1>
      <span class="ios-page-count">共 {{ pagination.total }} 台</span>
    </div>

    <div class="ios-filter-section">
      <div class="ios-filter-row">
        <span class="ios-filter-label">类型</span>
        <div
          class="ios-chip"
          :class="{ active: filterForm.device_type == null }"
          @click="setTypeFilter(undefined)"
        >全部</div>
        <div
          class="ios-chip"
          :class="{ active: filterForm.device_type === 1 }"
          @click="setTypeFilter(1)"
        >无人机</div>
        <div
          class="ios-chip"
          :class="{ active: filterForm.device_type === 2 }"
          @click="setTypeFilter(2)"
        >摄像头</div>
      </div>
      <div class="ios-filter-row">
        <span class="ios-filter-label">状态</span>
        <div
          class="ios-chip"
          :class="{ active: filterForm.status == null }"
          @click="setStatusFilter(undefined)"
        >全部</div>
        <div
          class="ios-chip"
          :class="{ active: filterForm.status === 0 }"
          @click="setStatusFilter(0)"
        >离线</div>
        <div
          class="ios-chip"
          :class="{ active: filterForm.status === 1 }"
          @click="setStatusFilter(1)"
        >待命</div>
        <div
          class="ios-chip"
          :class="{ active: filterForm.status === 2 }"
          @click="setStatusFilter(2)"
        >飞行中</div>
        <div
          class="ios-chip"
          :class="{ active: filterForm.status === 3 }"
          @click="setStatusFilter(3)"
        >维护中</div>
      </div>
    </div>

    <div class="mobile-page-content" v-loading="loading">
      <div v-if="tableData.length === 0 && !loading" class="mobile-empty">
        <el-empty description="暂无设备" />
      </div>
      <div
        v-for="item in tableData"
        :key="item.id"
        class="ios-card"
        @click="handleView(item)"
      >
        <div class="ios-card-header">
          <span class="ios-card-title">{{ item.name }}</span>
          <el-tag :type="statusTag(item.status).type" size="small">
            {{ statusTag(item.status).label }}
          </el-tag>
        </div>
        <div class="ios-card-row">
          <span class="label">类型</span>
          <el-tag size="small" :type="item.device_type === 1 ? '' : 'success'" effect="plain">
            {{ item.device_type === 1 ? '无人机' : '摄像头' }}
          </el-tag>
        </div>
        <div class="ios-card-row">
          <span class="label">{{ item.device_type === 1 ? '序列号' : '流地址' }}</span>
          <span class="value ellipsis">{{ item.device_type === 1 ? (item.serial_number || '-') : (item.stream_url || '-') }}</span>
        </div>
        <div class="ios-card-row">
          <span class="label">最后在线</span>
          <span class="value">{{ item.last_online_time || '-' }}</span>
        </div>
        <div class="ios-card-actions">
          <el-button size="small" type="primary" plain @click.stop="handleEdit(item)">编辑</el-button>
          <el-button size="small" type="warning" plain @click.stop="openStatusDialog(item)">状态变更</el-button>
          <el-popconfirm title="确定删除此设备？" @confirm="handleDelete(item)">
            <template #reference>
              <el-button size="small" type="danger" plain @click.stop>删除</el-button>
            </template>
          </el-popconfirm>
        </div>
      </div>

      <div v-if="pagination.total > pagination.size" class="mobile-pagination">
        <el-pagination
          v-model:current-page="pagination.page"
          :total="pagination.total"
          :page-size="pagination.size"
          layout="prev, pager, next"
          small
          @current-change="fetchDevices"
        />
      </div>
    </div>

    <el-button
      class="mobile-fab"
      type="primary"
      circle
      @click="openCreateDialog"
    >
      <el-icon :size="24"><Plus /></el-icon>
    </el-button>
  </div>

  <!-- PC 桌面端布局 -->
  <div v-else class="device-list-view">
    <div class="page-header">
      <h2 class="page-title">设备管理</h2>
      <el-button type="primary" @click="openCreateDialog">
        <el-icon><Plus /></el-icon>
        添加设备
      </el-button>
    </div>

    <el-card class="filter-card" shadow="never">
      <el-form :inline="true" :model="filterForm" class="filter-form">
        <el-form-item label="设备类型">
          <el-select v-model="filterForm.device_type" placeholder="全部" clearable style="width: 140px">
            <el-option label="无人机" :value="1" />
            <el-option label="摄像头" :value="2" />
          </el-select>
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="filterForm.status" placeholder="全部" clearable style="width: 140px">
            <el-option label="离线" :value="0" />
            <el-option label="待命" :value="1" />
            <el-option label="飞行中" :value="2" />
            <el-option label="维护中" :value="3" />
          </el-select>
        </el-form-item>
        <el-form-item label="关键字">
          <el-input
            v-model="filterForm.keyword"
            placeholder="名称/序列号"
            clearable
            style="width: 200px"
            @keyup.enter="handleSearch"
          />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="handleSearch">查询</el-button>
          <el-button @click="handleReset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card shadow="never" class="table-card">
      <el-table :data="tableData" v-loading="loading" stripe style="width: 100%">
        <el-table-column prop="name" label="名称" min-width="120" show-overflow-tooltip />
        <el-table-column label="类型" width="100">
          <template #default="{ row }">
            {{ row.device_type === 1 ? '无人机' : '摄像头' }}
          </template>
        </el-table-column>
        <el-table-column prop="serial_number" label="序列号" min-width="140" show-overflow-tooltip />
        <el-table-column prop="model" label="型号" min-width="120" show-overflow-tooltip />
        <el-table-column label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="statusTag(row.status).type" size="small">
              {{ statusTag(row.status).label }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="飞行时长(h)" width="120" align="right">
          <template #default="{ row }">
            {{ row.total_flight_hours.toFixed(2) }}
          </template>
        </el-table-column>
        <el-table-column label="最后在线" min-width="160">
          <template #default="{ row }">
            {{ row.last_online_time || '-' }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="280" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="handleView(row)">查看</el-button>
            <el-button link type="primary" size="small" @click="handleEdit(row)">编辑</el-button>
            <el-button link type="warning" size="small" @click="openStatusDialog(row)">状态变更</el-button>
            <el-popconfirm title="确定删除此设备？" @confirm="handleDelete(row)">
              <template #reference>
                <el-button link type="danger" size="small">删除</el-button>
              </template>
            </el-popconfirm>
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
          @size-change="fetchDevices"
          @current-change="fetchDevices"
        />
      </div>
    </el-card>
  </div>

  <DeviceDetailView
    v-model:visible="detailVisible"
    :mode="dialogMode"
    :device="currentDevice"
    :is-mobile="isMobile"
    @saved="handleSaved"
  />

  <el-dialog v-model="statusVisible" title="状态变更" width="400px" destroy-on-close>
    <el-form label-width="80px">
      <el-form-item label="当前状态">
        <el-tag :type="statusTag(statusDevice?.status ?? 0).type">
          {{ statusTag(statusDevice?.status ?? 0).label }}
        </el-tag>
      </el-form-item>
      <el-form-item label="目标状态">
        <el-select v-model="targetStatus" placeholder="请选择" style="width: 100%" :size="isMobile ? 'large' : 'default'">
          <el-option
            v-for="opt in availableTransitions"
            :key="opt.value"
            :label="opt.label"
            :value="opt.value"
          />
        </el-select>
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="statusVisible = false">取消</el-button>
      <el-button type="primary" @click="handleStatusChange" :loading="statusLoading">确定</el-button>
    </template>
  </el-dialog>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted, onUnmounted } from 'vue'
import { Plus } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { getDevices, deleteDevice, updateDeviceStatus } from '@/api/device'
import DeviceDetailView from './DeviceDetailView.vue'

const windowWidth = ref(window.innerWidth)
const isMobile = computed(() => windowWidth.value < 768)

function onResize() { windowWidth.value = window.innerWidth }

const STATUS_MAP: Record<number, { label: string; type: '' | 'success' | 'info' | 'warning' | 'danger' }> = {
  0: { label: '离线', type: 'info' },
  1: { label: '待命', type: 'success' },
  2: { label: '飞行中', type: '' },
  3: { label: '维护中', type: 'warning' },
}

const VALID_TRANSITIONS: Record<number, number[]> = {
  0: [1],
  1: [0, 2, 3],
  2: [1],
  3: [1],
}

const statusTag = (s: number) => STATUS_MAP[s] || { label: '未知', type: 'info' }

const loading = ref(false)
const tableData = ref<any[]>([])
const filterForm = reactive({ device_type: undefined as number | undefined, status: undefined as number | undefined, keyword: '' })
const pagination = reactive({ page: 1, size: 20, total: 0 })

const detailVisible = ref(false)
const dialogMode = ref<'create' | 'edit' | 'view'>('create')
const currentDevice = ref<any>(null)

const statusVisible = ref(false)
const statusDevice = ref<any>(null)
const targetStatus = ref<number | undefined>(undefined)
const statusLoading = ref(false)

const availableTransitions = computed(() => {
  if (!statusDevice.value) return []
  const current = statusDevice.value.status as number
  return (VALID_TRANSITIONS[current] || []).map(v => ({
    value: v,
    label: STATUS_MAP[v]?.label || '未知',
  }))
})

function setTypeFilter(val: number | undefined) {
  filterForm.device_type = val
  handleSearch()
}

function setStatusFilter(val: number | undefined) {
  filterForm.status = val
  handleSearch()
}

async function fetchDevices() {
  loading.value = true
  try {
    const params: any = { page: pagination.page, size: pagination.size }
    if (filterForm.device_type != null) params.device_type = filterForm.device_type
    if (filterForm.status != null) params.status = filterForm.status
    if (filterForm.keyword) params.keyword = filterForm.keyword
    const res: any = await getDevices(params)
    tableData.value = res.records || []
    pagination.total = res.total || 0
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  pagination.page = 1
  fetchDevices()
}

function handleReset() {
  filterForm.device_type = undefined
  filterForm.status = undefined
  filterForm.keyword = ''
  handleSearch()
}

function openCreateDialog() {
  dialogMode.value = 'create'
  currentDevice.value = null
  detailVisible.value = true
}

function handleView(row: any) {
  dialogMode.value = 'view'
  currentDevice.value = { ...row }
  detailVisible.value = true
}

function handleEdit(row: any) {
  dialogMode.value = 'edit'
  currentDevice.value = { ...row }
  detailVisible.value = true
}

async function handleDelete(row: any) {
  await deleteDevice(row.id)
  ElMessage.success('删除成功')
  fetchDevices()
}

function openStatusDialog(row: any) {
  statusDevice.value = { ...row }
  targetStatus.value = undefined
  statusVisible.value = true
}

async function handleStatusChange() {
  if (targetStatus.value == null) {
    ElMessage.warning('请选择目标状态')
    return
  }
  statusLoading.value = true
  try {
    await updateDeviceStatus(statusDevice.value.id, { status: targetStatus.value })
    ElMessage.success('状态变更成功')
    statusVisible.value = false
    fetchDevices()
  } finally {
    statusLoading.value = false
  }
}

function handleSaved() {
  detailVisible.value = false
  fetchDevices()
}

onMounted(() => {
  window.addEventListener('resize', onResize)
  fetchDevices()
})

onUnmounted(() => {
  window.removeEventListener('resize', onResize)
})
</script>

<style scoped>
/* ========== PC 桌面端 ========== */
.device-list-view {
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

/* ========== 移动端 ========== */
.device-mobile {
  min-height: 100%;
  background: #f2f2f7;
}

.ios-filter-section {
  background: #fff;
  padding: 8px 16px;
  border-bottom: 0.5px solid var(--ios-separator, rgba(60, 60, 67, 0.12));
}

.ios-filter-row {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 4px 0;
  flex-wrap: wrap;
}

.ios-filter-label {
  font-size: 13px;
  color: var(--ios-gray, #8E8E93);
  flex-shrink: 0;
  min-width: 28px;
}

.ios-card .value.ellipsis {
  max-width: 180px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.mobile-pagination {
  display: flex;
  justify-content: center;
  padding: 12px 0 20px;
}
</style>
