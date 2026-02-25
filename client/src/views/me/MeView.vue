<template>
  <div class="me-ios">
    <div class="me-profile">
      <el-avatar :size="72" :src="authStore.user?.avatar_url" class="me-avatar">
        <span class="me-avatar-text">{{ avatarLetter }}</span>
      </el-avatar>
      <h2 class="me-name">{{ authStore.user?.nickname || '用户' }}</h2>
      <span class="me-role">{{ authStore.isAdmin ? '管理员' : '操作员' }}</span>
    </div>

    <div class="ios-grouped-list">
      <div class="ios-grouped-section">
        <div class="ios-cell" @click="router.push('/mission')">
          <div class="ios-cell-icon" style="background: #007AFF"><el-icon><Promotion /></el-icon></div>
          <span class="ios-cell-label">飞行任务</span>
          <el-icon class="ios-cell-arrow"><ArrowRight /></el-icon>
        </div>
        <div class="ios-cell" @click="router.push('/report')">
          <div class="ios-cell-icon" style="background: #34C759"><el-icon><Document /></el-icon></div>
          <span class="ios-cell-label">飞行报告</span>
          <el-icon class="ios-cell-arrow"><ArrowRight /></el-icon>
        </div>
        <div class="ios-cell" @click="router.push('/template')">
          <div class="ios-cell-icon" style="background: #FF9500"><el-icon><List /></el-icon></div>
          <span class="ios-cell-label">检测模板</span>
          <el-icon class="ios-cell-arrow"><ArrowRight /></el-icon>
        </div>
        <div class="ios-cell" @click="router.push('/model')">
          <div class="ios-cell-icon" style="background: #AF52DE"><el-icon><Box /></el-icon></div>
          <span class="ios-cell-label">模型管理</span>
          <el-icon class="ios-cell-arrow"><ArrowRight /></el-icon>
        </div>
      </div>

      <div class="ios-grouped-section">
        <div class="ios-cell" @click="router.push('/settings')">
          <div class="ios-cell-icon" style="background: #8E8E93"><el-icon><Setting /></el-icon></div>
          <span class="ios-cell-label">通知设置</span>
          <el-icon class="ios-cell-arrow"><ArrowRight /></el-icon>
        </div>
      </div>

      <div class="me-logout-section">
        <button class="me-logout-btn" @click="handleLogout">退出登录</button>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessageBox } from 'element-plus'
import { Promotion, Document, List, Box, Setting, ArrowRight } from '@element-plus/icons-vue'
import { useAuthStore } from '@/store/auth'

const router = useRouter()
const authStore = useAuthStore()

const avatarLetter = computed(() => {
  const name = authStore.user?.nickname || '用'
  return name.charAt(0)
})

async function handleLogout() {
  try {
    await ElMessageBox.confirm('确定退出登录？', '提示', {
      confirmButtonText: '退出',
      cancelButtonText: '取消',
      type: 'warning',
    })
    await authStore.logout()
    router.push('/login')
  } catch {
    // cancelled
  }
}
</script>

<style scoped>
.me-ios {
  min-height: 100%;
  background: #f2f2f7;
}

.me-profile {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 32px 16px 24px;
}

.me-avatar {
  background: linear-gradient(135deg, #007AFF, #5AC8FA);
  color: #fff;
  font-size: 28px;
  font-weight: 600;
  margin-bottom: 12px;
}

.me-avatar-text {
  font-size: 28px;
  font-weight: 600;
}

.me-name {
  font-size: 24px;
  font-weight: 700;
  color: #000;
  margin: 0 0 4px;
}

.me-role {
  font-size: 14px;
  color: #8E8E93;
  font-weight: 500;
}

.me-logout-section {
  margin-top: 20px;
}

.me-logout-btn {
  display: block;
  width: 100%;
  padding: 14px;
  font-size: 17px;
  font-weight: 400;
  color: #FF3B30;
  background: #fff;
  border: none;
  border-radius: 12px;
  cursor: pointer;
  text-align: center;
  font-family: inherit;
}

.me-logout-btn:active {
  background: rgba(0, 0, 0, 0.04);
}
</style>
