<template>
  <!-- PC 桌面端布局 -->
  <el-container v-if="!isMobile" class="layout-container">
    <el-aside :width="asideWidth" class="layout-aside">
      <div class="logo">Fly AI</div>
      <el-menu
        :default-active="activeMenu"
        :collapse="isCollapsed"
        :collapse-transition="false"
        router
        class="layout-menu"
      >
        <el-menu-item index="/">
          <el-icon><House /></el-icon>
          <template #title>首页</template>
        </el-menu-item>
        <el-menu-item index="/device">
          <el-icon><Monitor /></el-icon>
          <template #title>设备管理</template>
        </el-menu-item>
        <el-menu-item index="/stream">
          <el-icon><VideoCamera /></el-icon>
          <template #title>视频监控</template>
        </el-menu-item>
        <el-menu-item index="/alert">
          <el-icon><Bell /></el-icon>
          <template #title>预警记录</template>
        </el-menu-item>
        <el-menu-item index="/mission">
          <el-icon><Promotion /></el-icon>
          <template #title>飞行任务</template>
        </el-menu-item>
        <el-menu-item index="/report">
          <el-icon><Document /></el-icon>
          <template #title>飞行报告</template>
        </el-menu-item>
        <el-menu-item index="/template">
          <el-icon><List /></el-icon>
          <template #title>检测模板</template>
        </el-menu-item>
        <el-menu-item index="/model">
          <el-icon><Box /></el-icon>
          <template #title>模型管理</template>
        </el-menu-item>
        <el-menu-item index="/settings">
          <el-icon><Setting /></el-icon>
          <template #title>通知设置</template>
        </el-menu-item>
      </el-menu>
    </el-aside>
    <el-container direction="vertical">
      <el-header class="layout-header">
        <el-button
          class="menu-toggle"
          :icon="isCollapsed ? Expand : Fold"
          circle
          @click="isCollapsed = !isCollapsed"
        />
        <div class="header-right">
          <el-dropdown trigger="click" @command="handleCommand">
            <span class="user-dropdown">
              <el-avatar :size="32" :src="authStore.user?.avatar_url" class="user-avatar">
                <el-icon><User /></el-icon>
              </el-avatar>
              <span class="user-name">{{ authStore.user?.nickname || '用户' }}</span>
              <el-icon><ArrowDown /></el-icon>
            </span>
            <template #dropdown>
              <el-dropdown-menu>
                <el-dropdown-item command="logout">退出登录</el-dropdown-item>
              </el-dropdown-menu>
            </template>
          </el-dropdown>
        </div>
      </el-header>
      <el-main class="layout-main">
        <router-view />
      </el-main>
    </el-container>
  </el-container>

  <!-- 移动端布局 -->
  <div v-else class="mobile-layout">
    <header v-if="!isTabPage" class="ios-navbar">
      <button class="ios-nav-back" @click="router.back()">
        <el-icon :size="18"><ArrowLeft /></el-icon>
        <span>返回</span>
      </button>
      <span class="ios-nav-title">{{ pageTitle }}</span>
      <div class="ios-nav-right" />
    </header>

    <main class="mobile-content" :class="{ 'has-tabbar': showTabBar, 'has-navbar': !isTabPage }">
      <router-view />
    </main>

    <nav v-if="showTabBar" class="ios-tabbar">
      <div
        v-for="tab in tabs"
        :key="tab.path"
        class="ios-tab-item"
        :class="{ active: isTabActive(tab.path) }"
        @click="router.push(tab.path)"
      >
        <el-icon :size="24"><component :is="tab.icon" /></el-icon>
        <span class="ios-tab-label">{{ tab.label }}</span>
      </div>
    </nav>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '@/store/auth'
import {
  House,
  Monitor,
  VideoCamera,
  Bell,
  User,
  Promotion,
  Document,
  List,
  Box,
  Setting,
  ArrowDown,
  ArrowLeft,
  Fold,
  Expand,
} from '@element-plus/icons-vue'

const route = useRoute()
const router = useRouter()
const authStore = useAuthStore()
const isCollapsed = ref(false)
const windowWidth = ref(window.innerWidth)

const MOBILE_BREAKPOINT = 768

const isMobile = computed(() => windowWidth.value < MOBILE_BREAKPOINT)

const asideWidth = computed(() => isCollapsed.value ? '64px' : '220px')

const activeMenu = computed(() => route.path || '/')

const tabs = [
  { path: '/', label: '首页', icon: House },
  { path: '/device', label: '设备', icon: Monitor },
  { path: '/stream', label: '监控', icon: VideoCamera },
  { path: '/alert', label: '预警', icon: Bell },
  { path: '/me', label: '我的', icon: User },
]

const tabPaths = tabs.map(t => t.path)

const isTabPage = computed(() => tabPaths.includes(route.path))

const showTabBar = computed(() => isTabPage.value)

const pageTitle = computed(() => {
  return (route.meta?.title as string) || 'Fly AI'
})

function isTabActive(tabPath: string) {
  if (tabPath === '/') return route.path === '/'
  return route.path.startsWith(tabPath)
}

const handleCommand = async (command: string) => {
  if (command === 'logout') {
    await authStore.logout()
    router.push('/login')
  }
}

function onResize() { windowWidth.value = window.innerWidth }
onMounted(() => window.addEventListener('resize', onResize))
onUnmounted(() => window.removeEventListener('resize', onResize))
</script>

<style scoped>
/* ========== PC 桌面端 ========== */
.layout-container {
  height: 100vh;
}

.layout-aside {
  background: var(--el-bg-color);
  border-right: 1px solid var(--el-border-color);
  transition: width 0.3s;
  overflow: hidden;
}

.logo {
  height: 60px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 18px;
  font-weight: 600;
  color: var(--el-color-primary);
  border-bottom: 1px solid var(--el-border-color-lighter);
}

.layout-menu {
  border-right: none;
}

.layout-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 20px;
  background: var(--el-bg-color);
  border-bottom: 1px solid var(--el-border-color-lighter);
}

.header-right {
  display: flex;
  align-items: center;
}

.user-dropdown {
  display: flex;
  align-items: center;
  gap: 8px;
  cursor: pointer;
}

.user-avatar {
  background: var(--el-color-primary-light-7);
  color: var(--el-color-primary);
}

.user-name {
  font-size: 14px;
}

.layout-main {
  padding: 20px;
  background: var(--el-bg-color-page);
  overflow: auto;
}

/* ========== 移动端 iOS 风格 ========== */
.mobile-layout {
  display: flex;
  flex-direction: column;
  height: 100vh;
  height: 100dvh;
  background: var(--ios-bg, #f2f2f7);
}

.ios-navbar {
  position: sticky;
  top: 0;
  z-index: 100;
  display: flex;
  align-items: center;
  height: 48px;
  padding: 0 8px;
  background: rgba(249, 249, 249, 0.94);
  backdrop-filter: saturate(180%) blur(20px);
  -webkit-backdrop-filter: saturate(180%) blur(20px);
  border-bottom: 0.5px solid rgba(60, 60, 67, 0.12);
  flex-shrink: 0;
}

.ios-nav-back {
  display: flex;
  align-items: center;
  gap: 2px;
  border: none;
  background: none;
  cursor: pointer;
  color: #007AFF;
  font-size: 17px;
  font-family: inherit;
  padding: 8px 4px;
  min-width: 60px;
}

.ios-nav-back:active {
  opacity: 0.5;
}

.ios-nav-title {
  flex: 1;
  font-size: 17px;
  font-weight: 600;
  color: #000;
  text-align: center;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.ios-nav-right {
  min-width: 60px;
}

.mobile-content {
  flex: 1;
  overflow-y: auto;
  -webkit-overflow-scrolling: touch;
}

.mobile-content.has-tabbar {
  padding-bottom: 0;
}

.mobile-content.has-navbar {
  /* navbar already takes space via sticky */
}

.ios-tabbar {
  position: sticky;
  bottom: 0;
  z-index: 100;
  display: flex;
  height: 56px;
  background: rgba(249, 249, 249, 0.94);
  backdrop-filter: saturate(180%) blur(20px);
  -webkit-backdrop-filter: saturate(180%) blur(20px);
  border-top: 0.5px solid rgba(60, 60, 67, 0.12);
  flex-shrink: 0;
  padding-bottom: env(safe-area-inset-bottom, 0);
}

.ios-tab-item {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 2px;
  cursor: pointer;
  color: #8E8E93;
  transition: color 0.15s;
}

.ios-tab-item.active {
  color: #007AFF;
}

.ios-tab-label {
  font-size: 10px;
  font-weight: 500;
  line-height: 1;
}
</style>
