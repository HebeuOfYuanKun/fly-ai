<template>
  <div class="callback-page">
    <div class="callback-card">
      <el-icon v-if="loading" :size="48" class="spin-icon"><Loading /></el-icon>
      <el-icon v-else-if="success" :size="48" color="#67c23a"><CircleCheckFilled /></el-icon>
      <el-icon v-else :size="48" color="#f56c6c"><CircleCloseFilled /></el-icon>
      <p class="callback-text">{{ statusText }}</p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Loading, CircleCheckFilled, CircleCloseFilled } from '@element-plus/icons-vue'
import { useAuthStore } from '@/store/auth'

const route = useRoute()
const router = useRouter()
const authStore = useAuthStore()

const loading = ref(true)
const success = ref(false)
const statusText = ref('正在完成微信登录...')

onMounted(async () => {
  const token = route.query.token as string
  if (!token) {
    loading.value = false
    statusText.value = '微信登录失败，未获取到授权信息'
    return
  }
  try {
    await authStore.loginWithToken(token)
    success.value = true
    statusText.value = '登录成功，正在跳转...'
    setTimeout(() => router.replace('/'), 1000)
  } catch {
    statusText.value = '登录失败，请重试'
  } finally {
    loading.value = false
  }
})
</script>

<style scoped>
.callback-page {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
}

.callback-card {
  background: rgba(255, 255, 255, 0.98);
  border-radius: 16px;
  padding: 48px 40px;
  text-align: center;
  box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.4);
}

.callback-text {
  margin-top: 20px;
  font-size: 16px;
  color: #303133;
}

.spin-icon {
  animation: spin 1s linear infinite;
}

@keyframes spin {
  from { transform: rotate(0deg); }
  to { transform: rotate(360deg); }
}
</style>
