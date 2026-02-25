import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/store/auth'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    {
      path: '/login',
      name: 'Login',
      component: () => import('@/views/login/LoginView.vue'),
    },
    {
      path: '/login/wechat-callback',
      name: 'WechatCallback',
      component: () => import('@/views/login/WechatCallbackView.vue'),
    },
    {
      path: '/',
      component: () => import('@/components/Layout.vue'),
      meta: { requiresAuth: true },
      children: [
        {
          path: '',
          name: 'Home',
          component: () => import('@/views/home/HomeView.vue'),
          meta: { title: '首页' },
        },
        {
          path: 'device',
          name: 'DeviceList',
          component: () => import('@/views/device/DeviceListView.vue'),
          meta: { title: '设备管理' },
        },
        {
          path: 'stream',
          name: 'Stream',
          component: () => import('@/views/stream/StreamView.vue'),
          meta: { title: '视频监控' },
        },
        {
          path: 'alert',
          name: 'AlertList',
          component: () => import('@/views/alert/AlertListView.vue'),
          meta: { title: '预警记录' },
        },
        {
          path: 'me',
          name: 'Me',
          component: () => import('@/views/me/MeView.vue'),
          meta: { title: '我的' },
        },
        {
          path: 'mission',
          name: 'MissionList',
          component: () => import('@/views/mission/MissionListView.vue'),
          meta: { title: '飞行任务' },
        },
        {
          path: 'report',
          name: 'ReportList',
          component: () => import('@/views/report/ReportView.vue'),
          meta: { title: '飞行报告' },
        },
        {
          path: 'report/:id',
          name: 'ReportDetail',
          component: () => import('@/views/report/ReportView.vue'),
          meta: { title: '报告详情' },
        },
        {
          path: 'template',
          name: 'TemplateList',
          component: () => import('@/views/template/TemplateListView.vue'),
          meta: { title: '检测模板' },
        },
        {
          path: 'model',
          name: 'ModelList',
          component: () => import('@/views/model/ModelListView.vue'),
          meta: { title: '模型管理' },
        },
        {
          path: 'model/upload',
          name: 'ModelUpload',
          component: () => import('@/views/model/ModelUploadView.vue'),
          meta: { title: '上传模型' },
        },
        {
          path: 'settings',
          name: 'Settings',
          component: () => import('@/views/settings/NotificationSettingsView.vue'),
          meta: { title: '通知设置' },
        },
      ],
    },
  ],
})

router.beforeEach(async (to, _from, next) => {
  const token = localStorage.getItem('token')
  if (to.meta.requiresAuth && !token) {
    next('/login')
    return
  }
  if (token) {
    const authStore = useAuthStore()
    if (!authStore.user) {
      try {
        await authStore.fetchProfile()
      } catch {
        authStore.clearAuth()
        if (to.meta.requiresAuth) {
          next('/login')
          return
        }
      }
    }
  }
  next()
})

export default router
