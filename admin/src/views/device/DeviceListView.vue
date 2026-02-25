<template>
  <div class="device-list">
    <el-card shadow="hover">
      <template #header>
        <div class="card-header">
          <span>设备管理</span>
          <div class="filters">
            <el-select v-model="filters.device_type" placeholder="设备类型" clearable style="width: 130px" @change="loadData">
              <el-option label="无人机" :value="1" />
              <el-option label="摄像头" :value="2" />
            </el-select>
            <el-select v-model="filters.status" placeholder="状态" clearable style="width: 120px" @change="loadData">
              <el-option label="离线" :value="0" />
              <el-option label="待命" :value="1" />
              <el-option label="飞行中" :value="2" />
              <el-option label="维护中" :value="3" />
            </el-select>
          </div>
        </div>
      </template>

      <el-table :data="tableData" stripe v-loading="loading" style="width: 100%">
        <el-table-column prop="name" label="名称" min-width="140" />
        <el-table-column prop="user_nickname" label="所属用户" width="120">
          <template #default="{ row }">{{ row.user_nickname || '-' }}</template>
        </el-table-column>
        <el-table-column prop="device_type" label="类型" width="100">
          <template #default="{ row }">
            <el-tag>{{ row.device_type === 1 ? '无人机' : '摄像头' }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="statusTagType(row.status)">
              {{ statusLabel(row.status) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="serial_number" label="序列号" width="160">
          <template #default="{ row }">{{ row.serial_number || '-' }}</template>
        </el-table-column>
        <el-table-column prop="last_online_time" label="最后在线" width="180">
          <template #default="{ row }">
            {{ formatTime(row.last_online_time) }}
          </template>
        </el-table-column>
      </el-table>

      <div class="pagination-wrap">
        <el-pagination
          v-model:current-page="pagination.page"
          v-model:page-size="pagination.size"
          :total="pagination.total"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          @size-change="loadData"
          @current-change="loadData"
        />
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { getDeviceList } from '@/api/device'

const loading = ref(false)
const tableData = ref<any[]>([])

const filters = reactive({
  device_type: null as number | null,
  status: null as number | null,
})

const pagination = reactive({
  page: 1,
  size: 20,
  total: 0,
})

function statusTagType(s: number) {
  return s === 2 ? 'success' : s === 1 ? '' : s === 3 ? 'warning' : 'info'
}

function statusLabel(s: number) {
  const map: Record<number, string> = { 0: '离线', 1: '待命', 2: '飞行中', 3: '维护中' }
  return map[s] ?? '未知'
}

function formatTime(iso: string) {
  if (!iso) return '-'
  return new Date(iso).toLocaleString('zh-CN')
}

async function loadData() {
  loading.value = true
  try {
    const res: any = await getDeviceList({
      page: pagination.page,
      size: pagination.size,
      device_type: filters.device_type,
      status: filters.status,
    })
    const page = res.data
    tableData.value = page?.records || []
    pagination.total = page?.total || 0
  } catch {
    // handled by interceptor
  } finally {
    loading.value = false
  }
}

onMounted(loadData)
</script>

<style scoped>
.card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.filters {
  display: flex;
  gap: 12px;
}

.pagination-wrap {
  display: flex;
  justify-content: flex-end;
  margin-top: 16px;
}
</style>
