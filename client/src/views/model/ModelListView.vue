<template>
  <div class="model-list-view">
    <template v-if="isMobile">
      <div class="ios-page-top">
        <h1 class="ios-page-title">模型管理</h1>
      </div>

      <div class="ios-filter-bar">
        <el-select
          v-model="filterForm.status"
          placeholder="状态"
          clearable
          size="small"
          style="min-width: 90px"
        >
          <el-option label="待校验" :value="0" />
          <el-option label="活跃" :value="1" />
          <el-option label="归档" :value="2" />
          <el-option label="校验失败" :value="3" />
        </el-select>
        <el-input
          v-model="filterForm.name"
          placeholder="模型名称"
          clearable
          size="small"
          style="min-width: 100px"
          @keyup.enter="handleSearch"
        />
        <el-button type="primary" size="small" @click="handleSearch">查询</el-button>
        <el-button size="small" @click="handleReset">重置</el-button>
      </div>

      <div class="mobile-page-content" v-loading="loading">
        <div v-if="tableData.length === 0 && !loading" class="mobile-empty">
          <el-empty description="暂无模型" />
        </div>
        <div
          v-for="item in tableData"
          :key="item.id"
          class="ios-card"
          @click="handleDetail(item)"
        >
          <div class="ios-card-header">
            <span class="ios-card-title">{{ item.name }}</span>
            <el-tag :type="statusTag(item.status).type" size="small">
              {{ statusTag(item.status).label }}
            </el-tag>
          </div>
          <div class="ios-card-row">
            <span class="label">版本</span>
            <span>{{ item.version || '-' }}</span>
          </div>
          <div class="ios-card-row">
            <span class="label">格式</span>
            <el-tag size="small" effect="plain">{{ item.format || '-' }}</el-tag>
          </div>
          <div class="ios-card-row">
            <span class="label">文件大小</span>
            <span>{{ formatSize(item.file_size) }}</span>
          </div>
          <div class="ios-card-row">
            <span class="label">上传时间</span>
            <span>{{ item.created_at || '-' }}</span>
          </div>
          <div class="ios-card-actions">
            <el-button size="small" type="primary" plain @click.stop="handleDetail(item)">详情</el-button>
            <el-button
              v-if="item.status !== 1"
              size="small"
              type="success"
              plain
              @click.stop="handleActivate(item)"
            >启用</el-button>
            <el-button
              v-if="item.status !== 2"
              size="small"
              type="warning"
              plain
              @click.stop="handleArchive(item)"
            >归档</el-button>
          </div>
        </div>

        <div v-if="pagination.total > pagination.size" class="mobile-pagination">
          <el-pagination
            v-model:current-page="pagination.page"
            :total="pagination.total"
            :page-size="pagination.size"
            layout="prev, pager, next"
            small
            @current-change="fetchModels"
          />
        </div>
      </div>

      <el-button
        type="primary"
        class="mobile-fab"
        circle
        @click="$router.push('/model/upload')"
      >
        <el-icon :size="24"><Upload /></el-icon>
      </el-button>
    </template>

    <template v-else>
      <div class="page-header">
        <h2 class="page-title">模型管理</h2>
        <el-button type="primary" @click="$router.push('/model/upload')">
          <el-icon><Upload /></el-icon>
          上传模型
        </el-button>
      </div>

      <el-card class="filter-card" shadow="never">
        <el-form :inline="true" :model="filterForm" class="filter-form">
          <el-form-item label="状态">
            <el-select v-model="filterForm.status" placeholder="全部" clearable style="width: 140px">
              <el-option label="待校验" :value="0" />
              <el-option label="活跃" :value="1" />
              <el-option label="归档" :value="2" />
              <el-option label="校验失败" :value="3" />
            </el-select>
          </el-form-item>
          <el-form-item label="名称">
            <el-input
              v-model="filterForm.name"
              placeholder="模型名称"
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
          <el-table-column prop="name" label="名称" min-width="140" show-overflow-tooltip />
          <el-table-column prop="version" label="版本" width="100" />
          <el-table-column prop="format" label="格式" width="90" />
          <el-table-column label="状态" width="110">
            <template #default="{ row }">
              <el-tag :type="statusTag(row.status).type" size="small">
                {{ statusTag(row.status).label }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="文件大小" width="120" align="right">
            <template #default="{ row }">
              {{ formatSize(row.file_size) }}
            </template>
          </el-table-column>
          <el-table-column label="上传时间" min-width="170">
            <template #default="{ row }">
              {{ row.created_at || '-' }}
            </template>
          </el-table-column>
          <el-table-column label="操作" width="240" fixed="right">
            <template #default="{ row }">
              <el-button link type="primary" size="small" @click="handleDetail(row)">详情</el-button>
              <el-button
                v-if="row.status !== 1"
                link type="success" size="small"
                @click="handleActivate(row)"
              >启用</el-button>
              <el-button
                v-if="row.status !== 2"
                link type="warning" size="small"
                @click="handleArchive(row)"
              >归档</el-button>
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
            @size-change="fetchModels"
            @current-change="fetchModels"
          />
        </div>
      </el-card>
    </template>

    <el-drawer
      v-model="detailVisible"
      title="模型详情"
      :size="isMobile ? '100%' : '480px'"
      :direction="isMobile ? 'btt' : 'rtl'"
      destroy-on-close
    >
      <template v-if="detailData">
        <el-descriptions :column="1" border>
          <el-descriptions-item label="名称">{{ detailData.name }}</el-descriptions-item>
          <el-descriptions-item label="版本">{{ detailData.version }}</el-descriptions-item>
          <el-descriptions-item label="格式">{{ detailData.format }}</el-descriptions-item>
          <el-descriptions-item label="状态">
            <el-tag :type="statusTag(detailData.status).type" size="small">
              {{ statusTag(detailData.status).label }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="文件大小">{{ formatSize(detailData.file_size) }}</el-descriptions-item>
          <el-descriptions-item label="MD5">{{ detailData.file_md5 }}</el-descriptions-item>
          <el-descriptions-item label="说明">{{ detailData.description || '-' }}</el-descriptions-item>
          <el-descriptions-item label="校验消息">{{ detailData.validation_message || '-' }}</el-descriptions-item>
          <el-descriptions-item label="支持标签">
            <template v-if="detailData.supported_labels?.length">
              <el-tag
                v-for="label in detailData.supported_labels"
                :key="label"
                size="small"
                class="label-tag"
              >{{ label }}</el-tag>
            </template>
            <span v-else>-</span>
          </el-descriptions-item>
          <el-descriptions-item label="创建时间">{{ detailData.created_at }}</el-descriptions-item>
        </el-descriptions>
        <div v-if="detailData.download_url" style="margin-top: 16px">
          <el-button type="primary" @click="handleDownload">下载模型文件</el-button>
        </div>
      </template>
    </el-drawer>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted, onUnmounted } from 'vue'
import { Upload } from '@element-plus/icons-vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getModels, getModel, activateModel, archiveModel } from '@/api/model'

const windowWidth = ref(window.innerWidth)
const isMobile = computed(() => windowWidth.value < 768)
function onResize() { windowWidth.value = window.innerWidth }

const STATUS_MAP: Record<number, { label: string; type: '' | 'success' | 'info' | 'warning' | 'danger' }> = {
  0: { label: '待校验', type: 'info' },
  1: { label: '活跃', type: 'success' },
  2: { label: '归档', type: 'warning' },
  3: { label: '校验失败', type: 'danger' },
}

const statusTag = (s: number) => STATUS_MAP[s] || { label: '未知', type: 'info' }

function formatSize(bytes: number): string {
  if (bytes < 1024) return bytes + ' B'
  if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + ' KB'
  if (bytes < 1024 * 1024 * 1024) return (bytes / (1024 * 1024)).toFixed(1) + ' MB'
  return (bytes / (1024 * 1024 * 1024)).toFixed(2) + ' GB'
}

const loading = ref(false)
const tableData = ref<any[]>([])
const filterForm = reactive({ status: undefined as number | undefined, name: '' })
const pagination = reactive({ page: 1, size: 20, total: 0 })

const detailVisible = ref(false)
const detailData = ref<any>(null)

async function fetchModels() {
  loading.value = true
  try {
    const params: any = { page: pagination.page, size: pagination.size }
    if (filterForm.status != null) params.status = filterForm.status
    if (filterForm.name) params.name = filterForm.name
    const res: any = await getModels(params)
    tableData.value = res.records || []
    pagination.total = res.total || 0
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  pagination.page = 1
  fetchModels()
}

function handleReset() {
  filterForm.status = undefined
  filterForm.name = ''
  handleSearch()
}

async function handleDetail(row: any) {
  const res: any = await getModel(row.id)
  detailData.value = res
  detailVisible.value = true
}

async function handleActivate(row: any) {
  await ElMessageBox.confirm('确定要启用此模型吗？', '确认')
  await activateModel(row.id)
  ElMessage.success('模型已启用')
  fetchModels()
}

async function handleArchive(row: any) {
  await ElMessageBox.confirm('确定要归档此模型吗？', '确认')
  await archiveModel(row.id)
  ElMessage.success('模型已归档')
  fetchModels()
}

function handleDownload() {
  if (detailData.value?.download_url) {
    window.open(detailData.value.download_url, '_blank')
  }
}

onMounted(() => {
  window.addEventListener('resize', onResize)
  fetchModels()
})

onUnmounted(() => {
  window.removeEventListener('resize', onResize)
})
</script>

<style scoped>
.model-list-view {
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

.label-tag {
  margin-right: 4px;
  margin-bottom: 4px;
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
