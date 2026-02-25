<template>
  <div class="report-view">
    <template v-if="isMobile">
      <div v-if="!reportId" class="report-list-mobile">
        <div class="ios-page-top">
          <h1 class="ios-page-title">飞行报告</h1>
        </div>

        <div class="ios-filter-bar">
          <el-input
            v-model="filterForm.mission_id"
            placeholder="任务 ID"
            clearable
            size="small"
            style="min-width: 120px"
          />
          <el-button type="primary" size="small" @click="handleSearch">查询</el-button>
          <el-button size="small" @click="handleReset">重置</el-button>
        </div>

        <div class="mobile-page-content" v-loading="loading">
          <div v-if="tableData.length === 0 && !loading" class="mobile-empty">
            <el-empty description="暂无报告" />
          </div>
          <div
            v-for="item in tableData"
            :key="item.id"
            class="ios-card"
            @click="viewReport(item.id)"
          >
            <div class="ios-card-header">
              <span class="ios-card-title">{{ item.title || '飞行报告' }}</span>
            </div>
            <div class="ios-card-row">
              <span class="label">任务 ID</span>
              <span>{{ item.mission_id || '-' }}</span>
            </div>
            <div class="ios-card-row">
              <span class="label">创建时间</span>
              <span>{{ formatTime(item.created_at) }}</span>
            </div>
            <div class="ios-card-actions">
              <el-button size="small" type="primary" plain @click.stop="viewReport(item.id)">查看</el-button>
              <el-button size="small" plain @click.stop="downloadReport(item)">下载</el-button>
            </div>
          </div>

          <div v-if="pagination.total > pagination.size" class="mobile-pagination">
            <el-pagination
              v-model:current-page="pagination.page"
              :total="pagination.total"
              :page-size="pagination.size"
              layout="prev, pager, next"
              small
              @current-change="fetchReports"
            />
          </div>
        </div>
      </div>

      <div v-else class="report-detail-mobile">
        <div class="mobile-detail-header">
          <el-button text @click="goBack">
            <el-icon><ArrowLeft /></el-icon>
            返回
          </el-button>
          <el-button
            type="primary"
            size="small"
            :loading="downloadLoading"
            @click="handleDownload"
          >下载报告</el-button>
        </div>

        <div class="mobile-page-content" v-loading="detailLoading">
          <template v-if="currentReport">
            <div class="ios-card">
              <div class="ios-card-header">
                <span class="ios-card-title">任务概要</span>
              </div>
              <div class="ios-card-row">
                <span class="label">设备名称</span>
                <span>{{ currentReport.summary_json?.device_name || '-' }}</span>
              </div>
              <div class="ios-card-row">
                <span class="label">开始时间</span>
                <span>{{ currentReport.summary_json?.start_time || '-' }}</span>
              </div>
              <div class="ios-card-row">
                <span class="label">结束时间</span>
                <span>{{ currentReport.summary_json?.end_time || '-' }}</span>
              </div>
              <div class="ios-card-row">
                <span class="label">飞行时长</span>
                <span>{{ currentReport.summary_json?.flight_duration != null ? formatDuration(currentReport.summary_json.flight_duration) : '-' }}</span>
              </div>
            </div>

            <div class="ios-card">
              <div class="ios-card-header">
                <span class="ios-card-title">检测统计</span>
              </div>
              <div class="ios-card-row">
                <span class="label">总检测数</span>
                <span>{{ currentReport.detection_stats_json?.total_detections ?? 0 }}</span>
              </div>
              <div class="ios-card-row">
                <span class="label">总预警数</span>
                <span>{{ currentReport.detection_stats_json?.total_alerts ?? 0 }}</span>
              </div>
              <div v-if="currentReport.detection_stats_json?.alert_by_type" class="mobile-tags-row">
                <span class="label">按类型</span>
                <div class="tags-wrap">
                  <el-tag
                    v-for="(v, k) in currentReport.detection_stats_json.alert_by_type"
                    :key="k"
                    size="small"
                  >{{ k }}: {{ v }}</el-tag>
                </div>
              </div>
              <div v-if="currentReport.detection_stats_json?.alert_by_level" class="mobile-tags-row">
                <span class="label">按等级</span>
                <div class="tags-wrap">
                  <el-tag
                    v-for="(v, k) in currentReport.detection_stats_json.alert_by_level"
                    :key="k"
                    size="small"
                    type="warning"
                  >{{ levelLabel(k) }}: {{ v }}</el-tag>
                </div>
              </div>
            </div>

            <div v-if="currentReport.report_download_url" class="ios-card" style="padding: 0; overflow: hidden">
              <iframe
                :src="currentReport.report_download_url"
                class="report-iframe-mobile"
                title="报告预览"
              />
            </div>
          </template>
        </div>
      </div>
    </template>

    <template v-else>
      <div v-if="!reportId" class="report-list">
        <div class="page-header">
          <h2 class="page-title">飞行报告</h2>
        </div>

        <el-card class="filter-card" shadow="never">
          <el-form :inline="true" :model="filterForm" class="filter-form">
            <el-form-item label="任务 ID">
              <el-input v-model="filterForm.mission_id" placeholder="筛选任务" clearable style="width: 200px" />
            </el-form-item>
            <el-form-item>
              <el-button type="primary" @click="handleSearch">查询</el-button>
              <el-button @click="handleReset">重置</el-button>
            </el-form-item>
          </el-form>
        </el-card>

        <el-card shadow="never" class="table-card">
          <el-table :data="tableData" v-loading="loading" stripe style="width: 100%">
            <el-table-column prop="title" label="报告标题" min-width="240" show-overflow-tooltip />
            <el-table-column prop="mission_id" label="任务 ID" width="120" />
            <el-table-column label="创建时间" min-width="170">
              <template #default="{ row }">
                {{ formatTime(row.created_at) }}
              </template>
            </el-table-column>
            <el-table-column label="操作" width="200" fixed="right">
              <template #default="{ row }">
                <el-button link type="primary" size="small" @click="viewReport(row.id)">
                  查看
                </el-button>
                <el-button link type="primary" size="small" @click="downloadReport(row)">
                  下载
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
              @size-change="fetchReports"
              @current-change="fetchReports"
            />
          </div>
        </el-card>
      </div>

      <div v-else class="report-detail">
        <div class="page-header">
          <h2 class="page-title">报告详情</h2>
          <div>
            <el-button @click="goBack">返回列表</el-button>
            <el-button type="primary" @click="handleDownload" :loading="downloadLoading">
              下载报告
            </el-button>
          </div>
        </div>

        <el-card v-loading="detailLoading" shadow="never" class="detail-card">
          <template v-if="currentReport">
            <div class="summary-section">
              <h3>任务概要</h3>
              <el-descriptions :column="2" border>
                <el-descriptions-item label="设备名称">
                  {{ currentReport.summary_json?.device_name || '-' }}
                </el-descriptions-item>
                <el-descriptions-item label="开始时间">
                  {{ currentReport.summary_json?.start_time || '-' }}
                </el-descriptions-item>
                <el-descriptions-item label="结束时间">
                  {{ currentReport.summary_json?.end_time || '-' }}
                </el-descriptions-item>
                <el-descriptions-item label="飞行时长">
                  {{ currentReport.summary_json?.flight_duration != null ? formatDuration(currentReport.summary_json.flight_duration) : '-' }}
                </el-descriptions-item>
              </el-descriptions>
            </div>

            <div class="stats-section">
              <h3>检测统计</h3>
              <el-descriptions :column="2" border>
                <el-descriptions-item label="总检测数">
                  {{ currentReport.detection_stats_json?.total_detections ?? 0 }}
                </el-descriptions-item>
                <el-descriptions-item label="总预警数">
                  {{ currentReport.detection_stats_json?.total_alerts ?? 0 }}
                </el-descriptions-item>
              </el-descriptions>
              <div v-if="currentReport.detection_stats_json?.alert_by_type" class="stats-row">
                <span class="label">按类型：</span>
                <el-tag
                  v-for="(v, k) in currentReport.detection_stats_json.alert_by_type"
                  :key="k"
                  size="small"
                  style="margin-right: 8px"
                >
                  {{ k }}: {{ v }}
                </el-tag>
              </div>
              <div v-if="currentReport.detection_stats_json?.alert_by_level" class="stats-row">
                <span class="label">按等级：</span>
                <el-tag
                  v-for="(v, k) in currentReport.detection_stats_json.alert_by_level"
                  :key="k"
                  size="small"
                  type="warning"
                  style="margin-right: 8px"
                >
                  {{ levelLabel(k) }}: {{ v }}
                </el-tag>
              </div>
            </div>

            <div v-if="currentReport.report_download_url" class="preview-section">
              <h3>报告预览</h3>
              <iframe
                :src="currentReport.report_download_url"
                class="report-iframe"
                title="报告预览"
              />
            </div>
          </template>
        </el-card>
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted, onUnmounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ArrowLeft } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { getReports, getReport, downloadReport as apiDownloadReport } from '@/api/report'

const windowWidth = ref(window.innerWidth)
const isMobile = computed(() => windowWidth.value < 768)
function onResize() { windowWidth.value = window.innerWidth }

const LEVEL_MAP: Record<string, string> = {
  '1': '普通',
  '2': '重要',
  '3': '紧急',
}

const levelLabel = (k: string) => LEVEL_MAP[k] || k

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

const route = useRoute()
const router = useRouter()
const reportId = computed(() => route.params.id as string | undefined)

const loading = ref(false)
const tableData = ref<any[]>([])
const filterForm = reactive({ mission_id: '' as string })
const pagination = reactive({ page: 1, size: 20, total: 0 })

const detailLoading = ref(false)
const downloadLoading = ref(false)
const currentReport = ref<any>(null)

async function fetchReports() {
  loading.value = true
  try {
    const params: any = { page: pagination.page, size: pagination.size }
    if (filterForm.mission_id) params.mission_id = filterForm.mission_id
    const res: any = await getReports(params)
    tableData.value = res?.records || []
    pagination.total = res?.total ?? 0
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  pagination.page = 1
  fetchReports()
}

function handleReset() {
  filterForm.mission_id = ''
  handleSearch()
}

function viewReport(id: string) {
  router.push({ path: `/report/${id}` })
}

async function downloadReport(row: any) {
  try {
    const res: any = await apiDownloadReport(row.id)
    if (res?.url) {
      window.open(res.url, '_blank')
    }
  } catch {
    ElMessage.error('下载失败')
  }
}

async function loadReportDetail() {
  if (!reportId.value) return
  detailLoading.value = true
  try {
    const res: any = await getReport(reportId.value)
    currentReport.value = res
  } finally {
    detailLoading.value = false
  }
}

async function handleDownload() {
  if (!reportId.value) return
  downloadLoading.value = true
  try {
    const res: any = await apiDownloadReport(reportId.value)
    if (res?.url) {
      window.open(res.url, '_blank')
      ElMessage.success('已打开下载链接')
    }
  } catch {
    ElMessage.error('下载失败')
  } finally {
    downloadLoading.value = false
  }
}

function goBack() {
  router.push('/report')
}

watch(reportId, (val) => {
  if (val) {
    loadReportDetail()
  } else {
    currentReport.value = null
  }
}, { immediate: true })

watch(() => route.query.mission_id, (missionId) => {
  if (missionId && !reportId.value) {
    filterForm.mission_id = String(missionId)
    handleSearch()
  }
}, { immediate: true })

onMounted(() => {
  window.addEventListener('resize', onResize)
  if (!reportId.value) {
    const missionId = route.query.mission_id
    if (missionId) filterForm.mission_id = String(missionId)
    fetchReports()
  }
})

onUnmounted(() => {
  window.removeEventListener('resize', onResize)
})
</script>

<style scoped>
.report-view {
  max-width: 1200px;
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

.summary-section,
.stats-section,
.preview-section {
  margin-bottom: 24px;
}

.summary-section h3,
.stats-section h3,
.preview-section h3 {
  margin: 0 0 12px 0;
  font-size: 16px;
  color: var(--el-text-color-primary);
}

.stats-row {
  margin-top: 12px;
}

.stats-row .label {
  margin-right: 8px;
  color: var(--el-text-color-secondary);
}

.report-iframe {
  width: 100%;
  height: 600px;
  border: 1px solid var(--el-border-color);
  border-radius: 4px;
}

.mobile-detail-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 8px 16px;
  background: #fff;
  border-bottom: 0.5px solid var(--ios-separator, rgba(60, 60, 67, 0.12));
}

.mobile-empty {
  padding: 40px 0;
}

.mobile-pagination {
  display: flex;
  justify-content: center;
  padding: 16px 0 20px;
}

.mobile-tags-row {
  padding: 6px 0;
}

.mobile-tags-row .label {
  display: block;
  font-size: 13px;
  color: var(--ios-gray, #8E8E93);
  margin-bottom: 6px;
}

.tags-wrap {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}

.report-iframe-mobile {
  width: 100%;
  height: 400px;
  border: none;
}
</style>
