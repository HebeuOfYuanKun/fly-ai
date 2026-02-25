<template>
  <div class="system-settings">
    <el-card shadow="hover">
      <template #header>
        <span>系统设置</span>
      </template>

      <el-form
        ref="formRef"
        :model="form"
        label-width="160px"
        style="max-width: 600px"
        v-loading="loading"
      >
        <el-divider content-position="left">存储管理</el-divider>

        <el-form-item label="最大存储空间 (GB)">
          <el-input-number
            v-model="form.max_storage_gb"
            :min="1"
            :max="10000"
            :step="10"
          />
        </el-form-item>

        <el-form-item label="自动清理">
          <el-switch
            v-model="form.auto_cleanup_enabled"
            active-text="开启"
            inactive-text="关闭"
          />
        </el-form-item>

        <el-divider content-position="left">默认通知渠道</el-divider>

        <el-form-item label="通知方式">
          <el-checkbox-group v-model="form.notification_channels">
            <el-checkbox label="wechat">微信</el-checkbox>
            <el-checkbox label="sms">短信</el-checkbox>
            <el-checkbox label="email">邮件</el-checkbox>
          </el-checkbox-group>
        </el-form-item>

        <el-form-item>
          <el-button type="primary" :loading="saving" @click="handleSave">
            保存设置
          </el-button>
        </el-form-item>
      </el-form>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { getSystemSettings, saveSystemSettings } from '@/api/system'

const loading = ref(false)
const saving = ref(false)

const form = reactive({
  max_storage_gb: 100,
  auto_cleanup_enabled: false,
  notification_channels: ['wechat'] as string[],
})

onMounted(async () => {
  loading.value = true
  try {
    const res: any = await getSystemSettings()
    if (res.data) {
      Object.assign(form, res.data)
    }
  } catch {
    // use defaults
  } finally {
    loading.value = false
  }
})

async function handleSave() {
  saving.value = true
  try {
    await saveSystemSettings({ ...form })
    ElMessage.success('设置已保存')
  } catch {
    // handled by interceptor
  } finally {
    saving.value = false
  }
}
</script>

<style scoped>
.system-settings {
  padding: 4px;
}
</style>
