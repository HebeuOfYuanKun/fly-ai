<template>
  <div class="model-upload-view">
    <template v-if="isMobile">
      <div class="mobile-upload-header">
        <el-button text @click="$router.push('/model')">
          <el-icon><ArrowLeft /></el-icon>
          返回
        </el-button>
        <span class="mobile-upload-title">上传模型</span>
        <span />
      </div>

      <div class="mobile-page-content">
        <el-form
          ref="formRef"
          :model="form"
          :rules="rules"
          label-position="top"
          size="large"
        >
          <div class="ios-card">
            <el-form-item label="模型文件" prop="file">
              <el-upload
                ref="uploadRef"
                :auto-upload="false"
                :limit="1"
                :on-change="handleFileChange"
                :on-remove="handleFileRemove"
                accept=".onnx,.pt,.engine"
                drag
                class="mobile-upload-area"
              >
                <el-icon class="el-icon--upload" :size="36"><UploadFilled /></el-icon>
                <div class="el-upload__text">点击或拖拽上传</div>
                <template #tip>
                  <div class="el-upload__tip">支持 .onnx / .pt / .engine 格式</div>
                </template>
              </el-upload>
            </el-form-item>
          </div>

          <div class="ios-card">
            <el-form-item label="模型名称" prop="name">
              <el-input v-model="form.name" placeholder="请输入模型名称" maxlength="100" />
            </el-form-item>

            <el-form-item label="版本号" prop="version">
              <el-input v-model="form.version" placeholder="例如 v1.0.0" maxlength="50" />
            </el-form-item>

            <el-form-item label="模型格式" prop="format">
              <el-select v-model="form.format" placeholder="请选择" style="width: 100%">
                <el-option label="ONNX" value="ONNX" />
                <el-option label="PT (PyTorch)" value="PT" />
                <el-option label="ENGINE (TensorRT)" value="ENGINE" />
              </el-select>
            </el-form-item>

            <el-form-item label="说明" prop="description">
              <el-input
                v-model="form.description"
                type="textarea"
                :rows="3"
                placeholder="模型描述（可选）"
                maxlength="500"
                show-word-limit
              />
            </el-form-item>
          </div>

          <el-progress
            v-if="uploading"
            :percentage="uploadProgress"
            :stroke-width="8"
            style="margin-bottom: 16px"
          />

          <el-button
            type="primary"
            :loading="uploading"
            size="large"
            style="width: 100%"
            @click="handleSubmit"
          >{{ uploading ? '上传中...' : '上传' }}</el-button>

          <div v-if="uploadResult" class="ios-card" style="margin-top: 16px">
            <div class="ios-card-header">
              <span class="ios-card-title">校验状态</span>
            </div>
            <div class="ios-card-row">
              <span class="label">模型 ID</span>
              <span>{{ uploadResult.id }}</span>
            </div>
            <div class="ios-card-row">
              <span class="label">状态</span>
              <el-tag :type="statusTag(validationStatus?.status ?? uploadResult.status).type" size="small">
                {{ statusTag(validationStatus?.status ?? uploadResult.status).label }}
              </el-tag>
            </div>
            <div v-if="validationStatus?.validation_message" class="ios-card-row">
              <span class="label">校验消息</span>
              <span>{{ validationStatus.validation_message }}</span>
            </div>
            <el-button
              v-if="(validationStatus?.status ?? uploadResult.status) === 0"
              :loading="true"
              style="margin-top: 8px"
              disabled
              size="small"
            >校验中…</el-button>
          </div>
        </el-form>
      </div>
    </template>

    <template v-else>
      <div class="page-header">
        <h2 class="page-title">上传模型</h2>
        <el-button @click="$router.push('/model')">返回列表</el-button>
      </div>

      <el-card shadow="never">
        <el-form
          ref="formRef"
          :model="form"
          :rules="rules"
          label-width="100px"
          style="max-width: 600px"
        >
          <el-form-item label="模型文件" prop="file">
            <el-upload
              ref="uploadRef"
              :auto-upload="false"
              :limit="1"
              :on-change="handleFileChange"
              :on-remove="handleFileRemove"
              accept=".onnx,.pt,.engine"
              drag
            >
              <el-icon class="el-icon--upload"><UploadFilled /></el-icon>
              <div class="el-upload__text">拖拽文件到此处，或<em>点击上传</em></div>
              <template #tip>
                <div class="el-upload__tip">支持 .onnx / .pt / .engine 格式</div>
              </template>
            </el-upload>
          </el-form-item>

          <el-form-item label="模型名称" prop="name">
            <el-input v-model="form.name" placeholder="请输入模型名称" maxlength="100" />
          </el-form-item>

          <el-form-item label="版本号" prop="version">
            <el-input v-model="form.version" placeholder="例如 v1.0.0" maxlength="50" />
          </el-form-item>

          <el-form-item label="模型格式" prop="format">
            <el-select v-model="form.format" placeholder="请选择" style="width: 100%">
              <el-option label="ONNX" value="ONNX" />
              <el-option label="PT (PyTorch)" value="PT" />
              <el-option label="ENGINE (TensorRT)" value="ENGINE" />
            </el-select>
          </el-form-item>

          <el-form-item label="说明" prop="description">
            <el-input
              v-model="form.description"
              type="textarea"
              :rows="3"
              placeholder="模型描述（可选）"
              maxlength="500"
              show-word-limit
            />
          </el-form-item>

          <el-form-item>
            <el-button type="primary" :loading="uploading" @click="handleSubmit">
              {{ uploading ? '上传中...' : '上传' }}
            </el-button>
          </el-form-item>
        </el-form>

        <el-progress
          v-if="uploading"
          :percentage="uploadProgress"
          :stroke-width="8"
          style="margin-top: 16px; max-width: 600px"
        />

        <div v-if="uploadResult" class="validation-status">
          <el-divider />
          <h3>校验状态</h3>
          <el-descriptions :column="1" border>
            <el-descriptions-item label="模型 ID">{{ uploadResult.id }}</el-descriptions-item>
            <el-descriptions-item label="状态">
              <el-tag :type="statusTag(validationStatus?.status ?? uploadResult.status).type" size="small">
                {{ statusTag(validationStatus?.status ?? uploadResult.status).label }}
              </el-tag>
            </el-descriptions-item>
            <el-descriptions-item v-if="validationStatus?.validation_message" label="校验消息">
              {{ validationStatus.validation_message }}
            </el-descriptions-item>
          </el-descriptions>
          <el-button
            v-if="(validationStatus?.status ?? uploadResult.status) === 0"
            :loading="true"
            style="margin-top: 12px"
            disabled
          >校验中…</el-button>
        </div>
      </el-card>
    </template>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted, onUnmounted } from 'vue'
import { ArrowLeft, UploadFilled } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import type { FormInstance, UploadFile } from 'element-plus'
import { uploadModel, getValidationStatus } from '@/api/model'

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

const formRef = ref<FormInstance>()
const form = reactive({
  file: null as File | null,
  name: '',
  version: '',
  format: '',
  description: '',
})

const rules = {
  file: [{ required: true, message: '请选择模型文件', trigger: 'change' }],
  name: [{ required: true, message: '请输入模型名称', trigger: 'blur' }],
  version: [{ required: true, message: '请输入版本号', trigger: 'blur' }],
  format: [{ required: true, message: '请选择模型格式', trigger: 'change' }],
}

const uploading = ref(false)
const uploadProgress = ref(0)
const uploadResult = ref<any>(null)
const validationStatus = ref<any>(null)
let pollTimer: ReturnType<typeof setInterval> | null = null

function handleFileChange(file: UploadFile) {
  form.file = file.raw || null
  if (form.file && !form.format) {
    const ext = form.file.name.split('.').pop()?.toUpperCase()
    if (ext === 'ONNX' || ext === 'PT' || ext === 'ENGINE') {
      form.format = ext
    }
  }
}

function handleFileRemove() {
  form.file = null
}

async function handleSubmit() {
  if (!formRef.value) return
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return
  if (!form.file) {
    ElMessage.warning('请选择模型文件')
    return
  }

  uploading.value = true
  uploadProgress.value = 0
  uploadResult.value = null
  validationStatus.value = null

  const formData = new FormData()
  formData.append('file', form.file)
  formData.append('name', form.name)
  formData.append('version', form.version)
  formData.append('format', form.format)
  if (form.description) formData.append('description', form.description)

  try {
    uploadProgress.value = 50
    const res: any = await uploadModel(formData)
    uploadProgress.value = 100
    uploadResult.value = res
    ElMessage.success('上传成功，正在校验中…')
    startPolling(res.id)
  } catch {
    ElMessage.error('上传失败')
  } finally {
    uploading.value = false
  }
}

function startPolling(modelId: string) {
  stopPolling()
  pollTimer = setInterval(async () => {
    try {
      const res: any = await getValidationStatus(modelId)
      validationStatus.value = res
      if (res.status !== 0) {
        stopPolling()
        if (res.status === 1) {
          ElMessage.success('模型校验通过')
        } else if (res.status === 3) {
          ElMessage.error('模型校验失败')
        }
      }
    } catch {
      stopPolling()
    }
  }, 3000)
}

function stopPolling() {
  if (pollTimer) {
    clearInterval(pollTimer)
    pollTimer = null
  }
}

onMounted(() => {
  window.addEventListener('resize', onResize)
})

onUnmounted(() => {
  window.removeEventListener('resize', onResize)
  stopPolling()
})
</script>

<style scoped>
.model-upload-view {
  max-width: 900px;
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

.validation-status {
  max-width: 600px;
}

.mobile-upload-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 8px 16px;
  background: #fff;
  border-bottom: 0.5px solid var(--ios-separator, rgba(60, 60, 67, 0.12));
}

.mobile-upload-title {
  font-size: 17px;
  font-weight: 600;
  color: var(--ios-label, #000);
}

.mobile-upload-area {
  width: 100%;
}

.mobile-upload-area :deep(.el-upload-dragger) {
  padding: 30px 20px;
}
</style>
