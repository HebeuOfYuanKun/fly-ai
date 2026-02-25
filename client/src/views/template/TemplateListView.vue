<template>
  <div class="template-list-view">
    <template v-if="isMobile">
      <div class="ios-page-top">
        <h1 class="ios-page-title">检测模板</h1>
      </div>

      <div class="ios-filter-bar">
        <el-select
          v-model="filterStatus"
          placeholder="状态"
          clearable
          size="small"
          style="min-width: 90px"
          @change="handleSearch"
        >
          <el-option label="启用" :value="1" />
          <el-option label="禁用" :value="0" />
        </el-select>
        <el-button type="primary" size="small" @click="handleSearch">查询</el-button>
        <el-button size="small" @click="handleReset">重置</el-button>
      </div>

      <div class="mobile-page-content" v-loading="loading">
        <div v-if="tableData.length === 0 && !loading" class="mobile-empty">
          <el-empty description="暂无模板" />
        </div>
        <div
          v-for="item in tableData"
          :key="item.id"
          class="ios-card"
          @click="handleView(item)"
        >
          <div class="ios-card-header">
            <span class="ios-card-title">{{ item.name }}</span>
            <el-tag :type="item.status === 1 ? 'success' : 'info'" size="small">
              {{ item.status === 1 ? '启用' : '禁用' }}
            </el-tag>
          </div>
          <div class="ios-card-row">
            <span class="label">描述</span>
            <span class="value ellipsis">{{ item.description || '-' }}</span>
          </div>
          <div class="ios-card-row">
            <span class="label">版本</span>
            <span>v{{ item.version || 0 }}</span>
          </div>
          <div class="ios-card-row">
            <span class="label">创建时间</span>
            <span>{{ item.created_at || '-' }}</span>
          </div>
          <div class="ios-card-actions">
            <el-button size="small" type="primary" plain @click.stop="handleEdit(item)">编辑</el-button>
            <el-popconfirm title="确定删除此模板？" @confirm="handleDelete(item)">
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
            @current-change="fetchList"
          />
        </div>
      </div>

      <el-button
        type="primary"
        class="mobile-fab"
        circle
        @click="openCreate"
      >
        <el-icon :size="24"><Plus /></el-icon>
      </el-button>
    </template>

    <template v-else>
      <div class="page-header">
        <h2 class="page-title">检测模板</h2>
        <el-button type="primary" @click="openCreate">
          <el-icon><Plus /></el-icon>
          新建模板
        </el-button>
      </div>

      <el-card class="filter-card" shadow="never">
        <el-form :inline="true" class="filter-form">
          <el-form-item label="状态">
            <el-select v-model="filterStatus" placeholder="全部" clearable style="width: 140px" @change="handleSearch">
              <el-option label="启用" :value="1" />
              <el-option label="禁用" :value="0" />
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
          <el-table-column prop="name" label="名称" min-width="160" show-overflow-tooltip />
          <el-table-column prop="description" label="描述" min-width="200" show-overflow-tooltip />
          <el-table-column label="状态" width="100">
            <template #default="{ row }">
              <el-tag :type="row.status === 1 ? 'success' : 'info'" size="small">
                {{ row.status === 1 ? '启用' : '禁用' }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="version" label="版本" width="80" align="center" />
          <el-table-column label="创建时间" min-width="160">
            <template #default="{ row }">
              {{ row.created_at || '-' }}
            </template>
          </el-table-column>
          <el-table-column label="操作" width="220" fixed="right">
            <template #default="{ row }">
              <el-button link type="primary" size="small" @click="handleView(row)">查看</el-button>
              <el-button link type="primary" size="small" @click="handleEdit(row)">编辑</el-button>
              <el-popconfirm title="确定删除此模板？" @confirm="handleDelete(row)">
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
            @size-change="fetchList"
            @current-change="fetchList"
          />
        </div>
      </el-card>
    </template>

    <TemplateEditorView
      v-model:visible="editorVisible"
      :mode="editorMode"
      :template-id="currentId"
      :is-mobile="isMobile"
      @saved="handleSaved"
    />
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { Plus } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { getTemplates, deleteTemplate } from '@/api/template'
import TemplateEditorView from './TemplateEditorView.vue'

const windowWidth = ref(window.innerWidth)
const isMobile = computed(() => windowWidth.value < 768)
function onResize() { windowWidth.value = window.innerWidth }

const loading = ref(false)
const tableData = ref<any[]>([])
const filterStatus = ref<number | undefined>(undefined)
const pagination = ref({ page: 1, size: 20, total: 0 })

const editorVisible = ref(false)
const editorMode = ref<'create' | 'edit' | 'view'>('create')
const currentId = ref<string | null>(null)

async function fetchList() {
  loading.value = true
  try {
    const params: any = { page: pagination.value.page, size: pagination.value.size }
    if (filterStatus.value != null) params.status = filterStatus.value
    const res: any = await getTemplates(params)
    tableData.value = res.records || []
    pagination.value.total = res.total || 0
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  pagination.value.page = 1
  fetchList()
}

function handleReset() {
  filterStatus.value = undefined
  handleSearch()
}

function openCreate() {
  editorMode.value = 'create'
  currentId.value = null
  editorVisible.value = true
}

function handleView(row: any) {
  editorMode.value = 'view'
  currentId.value = row.id
  editorVisible.value = true
}

function handleEdit(row: any) {
  editorMode.value = 'edit'
  currentId.value = row.id
  editorVisible.value = true
}

async function handleDelete(row: any) {
  await deleteTemplate(row.id)
  ElMessage.success('删除成功')
  fetchList()
}

function handleSaved() {
  editorVisible.value = false
  fetchList()
}

onMounted(() => {
  window.addEventListener('resize', onResize)
  fetchList()
})

onUnmounted(() => {
  window.removeEventListener('resize', onResize)
})
</script>

<style scoped>
.template-list-view {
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

.ellipsis {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  max-width: 160px;
}
</style>
