<template>
  <div class="dashboard">
    <el-row :gutter="20" class="stat-row">
      <el-col :span="6">
        <el-card shadow="hover">
          <el-statistic title="注册用户数" :value="stats.userCount">
            <template #prefix>
              <el-icon color="#409eff"><User /></el-icon>
            </template>
          </el-statistic>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover">
          <el-statistic title="设备总数" :value="stats.deviceCount">
            <template #prefix>
              <el-icon color="#67c23a"><Monitor /></el-icon>
            </template>
          </el-statistic>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover">
          <el-statistic title="今日预警数" :value="stats.todayAlertCount">
            <template #prefix>
              <el-icon color="#e6a23c"><Bell /></el-icon>
            </template>
          </el-statistic>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover">
          <el-statistic title="待审核模型数" :value="stats.pendingModelCount">
            <template #prefix>
              <el-icon color="#f56c6c"><Cpu /></el-icon>
            </template>
          </el-statistic>
        </el-card>
      </el-col>
    </el-row>

    <el-card shadow="hover" class="alert-card">
      <template #header>
        <span>最近预警记录</span>
      </template>
      <el-table :data="recentAlerts" stripe style="width: 100%">
        <el-table-column prop="alert_type" label="预警类型" width="120" />
        <el-table-column prop="alert_level" label="等级" width="100">
          <template #default="{ row }">
            <el-tag :type="levelTagType(row.alert_level)" size="small">
              {{ levelLabel(row.alert_level) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="device_name" label="设备" width="160" />
        <el-table-column prop="confidence" label="置信度" width="100">
          <template #default="{ row }">
            {{ (Number(row.confidence) * 100).toFixed(0) }}%
          </template>
        </el-table-column>
        <el-table-column prop="alert_time" label="预警时间" min-width="180">
          <template #default="{ row }">
            {{ formatTime(row.alert_time) }}
          </template>
        </el-table-column>
      </el-table>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { getDashboardStats, getRecentAlerts } from '@/api/dashboard'

const stats = reactive({
  userCount: 0,
  deviceCount: 0,
  todayAlertCount: 0,
  pendingModelCount: 0,
})

const recentAlerts = ref<any[]>([])

function levelTagType(level: number) {
  return level === 3 ? 'danger' : level === 2 ? 'warning' : 'info'
}

function levelLabel(level: number) {
  return level === 3 ? '紧急' : level === 2 ? '重要' : '普通'
}

function formatTime(iso: string) {
  if (!iso) return '-'
  return new Date(iso).toLocaleString('zh-CN')
}

onMounted(async () => {
  try {
    const res: any = await getDashboardStats()
    Object.assign(stats, res.data)
  } catch {
    // placeholder fallback
  }
  try {
    const res: any = await getRecentAlerts()
    recentAlerts.value = res.data || []
  } catch {
    // placeholder fallback
  }
})
</script>

<style scoped>
.dashboard {
  padding: 4px;
}

.stat-row {
  margin-bottom: 20px;
}

.alert-card {
  margin-top: 4px;
}
</style>
