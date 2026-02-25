import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import request from '@/api/request'

interface UserProfile {
  id: string
  nickname: string
  avatar_url: string | null
  phone: string | null
  email: string | null
  role: number
  status: number
}

export const useAuthStore = defineStore('auth', () => {
  const token = ref<string | null>(localStorage.getItem('token'))
  const user = ref<UserProfile | null>(null)
  const isLoggedIn = computed(() => !!token.value)
  const isAdmin = computed(() => user.value?.role === 1)

  async function loginByPhone(phone: string, verifyCode: string) {
    const data: any = await request.post('/auth/login/phone', {
      phone,
      verify_code: verifyCode,
    })
    setToken(data.access_token || data.token)
    await fetchProfile()
  }

  async function loginByEmail(email: string, password: string) {
    const data: any = await request.post('/auth/login/email', {
      email,
      password,
    })
    setToken(data.access_token || data.token)
    await fetchProfile()
  }

  async function registerByPhone(phone: string, verifyCode: string, nickname?: string) {
    const data: any = await request.post('/auth/register/phone', {
      phone,
      verify_code: verifyCode,
      nickname,
    })
    setToken(data.access_token || data.token)
    await fetchProfile()
  }

  async function sendSmsCode(phone: string) {
    await request.post('/auth/sms/send', { phone })
  }

  async function getWechatUrl(platform: string = 'pc'): Promise<{ url: string }> {
    return await request.get('/auth/wechat/url', { params: { platform } }) as any
  }

  function loginWithToken(t: string) {
    setToken(t)
    return fetchProfile()
  }

  async function fetchProfile() {
    const data: any = await request.get('/auth/profile')
    user.value = {
      id: String(data.id),
      nickname: data.nickname,
      avatar_url: data.avatar_url,
      phone: data.phone,
      email: data.email,
      role: data.role,
      status: data.status,
    }
  }

  async function logout() {
    try {
      await request.post('/auth/logout')
    } finally {
      clearAuth()
    }
  }

  function setToken(t: string) {
    token.value = t
    localStorage.setItem('token', t)
  }

  function clearAuth() {
    token.value = null
    user.value = null
    localStorage.removeItem('token')
  }

  return {
    token,
    user,
    isLoggedIn,
    isAdmin,
    loginByPhone,
    loginByEmail,
    registerByPhone,
    sendSmsCode,
    getWechatUrl,
    loginWithToken,
    fetchProfile,
    logout,
    clearAuth,
  }
})
