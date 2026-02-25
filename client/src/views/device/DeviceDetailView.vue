<template>
  <el-dialog
    :model-value="visible"
    :title="dialogTitle"
    :width="isMobile ? '100%' : '560px'"
    destroy-on-close
    @update:model-value="$emit('update:visible', $event)"
  >
    <el-form
      ref="formRef"
      :model="form"
      :rules="rules"
      :disabled="mode === 'view'"
      :label-width="isMobile ? undefined : '100px'"
      :label-position="isMobile ? 'top' : 'right'"
      :size="isMobile ? 'large' : 'default'"
    >
      <el-form-item label="设备类型" prop="device_type">
        <el-select v-model="form.device_type" placeholder="请选择" style="width: 100%" :disabled="mode === 'edit'">
          <el-option label="无人机" :value="1" />
          <el-option label="摄像头" :value="2" />
        </el-select>
      </el-form-item>

      <el-form-item label="名称" prop="name">
        <el-input v-model="form.name" placeholder="请输入设备名称" maxlength="100" />
      </el-form-item>

      <template v-if="form.device_type === 1">
        <el-form-item label="序列号" prop="serial_number">
          <el-input v-model="form.serial_number" placeholder="请输入序列号" maxlength="100" />
        </el-form-item>
        <el-form-item label="型号" prop="model">
          <el-input v-model="form.model" placeholder="请输入型号" maxlength="100" />
        </el-form-item>
        <el-form-item label="购入日期" prop="purchase_date">
          <el-date-picker
            v-model="form.purchase_date"
            type="date"
            placeholder="请选择"
            value-format="YYYY-MM-DD"
            style="width: 100%"
          />
        </el-form-item>
      </template>

      <template v-if="form.device_type === 2">
        <el-form-item label="视频流地址" prop="stream_url">
          <div style="display: flex; gap: 8px; width: 100%">
            <el-input v-model="form.stream_url" placeholder="请输入视频流地址" maxlength="500" style="flex: 1" />
            <el-button
              v-if="mode !== 'view'"
              :loading="testing"
              @click="handleTestStream"
            >测试连接</el-button>
          </div>
        </el-form-item>
        <el-form-item label="接入协议" prop="stream_protocol">
          <el-select v-model="form.stream_protocol" placeholder="请选择" style="width: 100%">
            <el-option label="RTSP" value="RTSP" />
            <el-option label="RTMP" value="RTMP" />
            <el-option label="GB28181" value="GB28181" />
            <el-option label="ONVIF" value="ONVIF" />
          </el-select>
        </el-form-item>
      </template>
    </el-form>

    <template #footer v-if="mode !== 'view'">
      <el-button :size="isMobile ? 'large' : 'default'" @click="$emit('update:visible', false)">取消</el-button>
      <el-button :size="isMobile ? 'large' : 'default'" type="primary" :loading="submitting" @click="handleSubmit">保存</el-button>
    </template>
  </el-dialog>
</template>

<script setup lang="ts">
import { ref, reactive, computed, watch } from 'vue'
import type { FormInstance, FormRules } from 'element-plus'
import { ElMessage } from 'element-plus'
import { createDevice, updateDevice, testStream } from '@/api/device'

const props = withDefaults(defineProps<{
  visible: boolean
  mode: 'create' | 'edit' | 'view'
  device: any | null
  isMobile?: boolean
}>(), {
  isMobile: false,
})

const emit = defineEmits<{
  (e: 'update:visible', v: boolean): void
  (e: 'saved'): void
}>()

const formRef = ref<FormInstance>()
const submitting = ref(false)
const testing = ref(false)

const dialogTitle = computed(() => {
  if (props.mode === 'create') return '添加设备'
  if (props.mode === 'edit') return '编辑设备'
  return '设备详情'
})

const form = reactive({
  device_type: 1 as number,
  name: '',
  serial_number: '',
  model: '',
  stream_url: '',
  stream_protocol: '' as string,
  purchase_date: '' as string,
})

const rules = computed<FormRules>(() => {
  const base: FormRules = {
    device_type: [{ required: true, message: '请选择设备类型', trigger: 'change' }],
    name: [{ required: true, message: '请输入名称', trigger: 'blur' }],
  }
  if (form.device_type === 2) {
    base.stream_url = [{ required: true, message: '请输入视频流地址', trigger: 'blur' }]
    base.stream_protocol = [{ required: true, message: '请选择接入协议', trigger: 'change' }]
  }
  return base
})

watch(
  () => props.visible,
  (val) => {
    if (!val) return
    if (props.device && props.mode !== 'create') {
      form.device_type = props.device.device_type
      form.name = props.device.name || ''
      form.serial_number = props.device.serial_number || ''
      form.model = props.device.model || ''
      form.stream_url = props.device.stream_url || ''
      form.stream_protocol = props.device.stream_protocol || ''
      form.purchase_date = props.device.purchase_date || ''
    } else {
      form.device_type = 1
      form.name = ''
      form.serial_number = ''
      form.model = ''
      form.stream_url = ''
      form.stream_protocol = ''
      form.purchase_date = ''
    }
  },
)

async function handleTestStream() {
  if (!form.stream_url.trim()) {
    ElMessage.warning('请先输入视频流地址')
    return
  }
  testing.value = true
  try {
    const res: any = await testStream({ stream_url: form.stream_url })
    if (res?.reachable) {
      ElMessage.success('连接成功')
    } else {
      ElMessage.warning('连接失败，请检查地址')
    }
  } catch {
    ElMessage.error('测试请求失败')
  } finally {
    testing.value = false
  }
}

async function handleSubmit() {
  const valid = await formRef.value?.validate().catch(() => false)
  if (!valid) return

  submitting.value = true
  try {
    const payload: any = { name: form.name }

    if (props.mode === 'create') {
      payload.device_type = form.device_type
      if (form.device_type === 1) {
        if (form.serial_number) payload.serial_number = form.serial_number
        if (form.model) payload.model = form.model
        if (form.purchase_date) payload.purchase_date = form.purchase_date
      } else {
        if (form.stream_url) payload.stream_url = form.stream_url
        if (form.stream_protocol) payload.stream_protocol = form.stream_protocol
      }
      await createDevice(payload)
      ElMessage.success('添加成功')
    } else {
      if (form.model) payload.model = form.model
      if (form.stream_url) payload.stream_url = form.stream_url
      if (form.stream_protocol) payload.stream_protocol = form.stream_protocol
      await updateDevice(props.device.id, payload)
      ElMessage.success('更新成功')
    }
    emit('saved')
  } finally {
    submitting.value = false
  }
}
</script>
