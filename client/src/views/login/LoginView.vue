<template>
  <div class="login-page">
    <div class="login-bg" />
    <div class="login-card-wrapper">
      <div class="login-card">
        <div class="login-header">
          <div class="logo-icon">
            <el-icon :size="48"><Promotion /></el-icon>
          </div>
          <h1 class="app-title">Fly AI</h1>
          <p class="app-subtitle">无人机智能管控平台</p>
        </div>
        <el-tabs v-model="activeTab" class="login-tabs">
          <el-tab-pane label="手机号登录" name="phone">
            <el-form
              ref="phoneFormRef"
              :model="phoneForm"
              :rules="phoneRules"
              class="login-form"
              @submit.prevent="handlePhoneLogin"
            >
              <el-form-item prop="phone">
                <el-input
                  v-model="phoneForm.phone"
                  placeholder="请输入手机号"
                  size="large"
                  maxlength="11"
                  clearable
                >
                  <template #prefix>
                    <el-icon><Iphone /></el-icon>
                  </template>
                </el-input>
              </el-form-item>
              <el-form-item prop="verifyCode">
                <div class="verify-code-row">
                  <el-input
                    v-model="phoneForm.verifyCode"
                    placeholder="请输入验证码"
                    size="large"
                    maxlength="6"
                    clearable
                  >
                    <template #prefix>
                      <el-icon><Message /></el-icon>
                    </template>
                  </el-input>
                  <el-button
                    type="primary"
                    size="large"
                    :disabled="smsCountdown > 0"
                    :loading="smsLoading"
                    @click="handleSendSms"
                  >
                    {{ smsCountdown > 0 ? `${smsCountdown}s 后重发` : '获取验证码' }}
                  </el-button>
                </div>
              </el-form-item>
              <el-form-item>
                <el-button
                  type="primary"
                  size="large"
                  class="login-btn"
                  :loading="loginLoading"
                  @click="handlePhoneLogin"
                >
                  登录
                </el-button>
              </el-form-item>
              <p class="register-link">
                还没有账号？
                <el-link type="primary" :underline="false" @click="showRegisterDialog">
                  去注册
                </el-link>
              </p>
            </el-form>
          </el-tab-pane>
          <el-tab-pane label="邮箱登录" name="email">
            <el-form
              ref="emailFormRef"
              :model="emailForm"
              :rules="emailRules"
              class="login-form"
              @submit.prevent="handleEmailLogin"
            >
              <el-form-item prop="email">
                <el-input
                  v-model="emailForm.email"
                  placeholder="请输入邮箱"
                  size="large"
                  clearable
                >
                  <template #prefix>
                    <el-icon><Message /></el-icon>
                  </template>
                </el-input>
              </el-form-item>
              <el-form-item prop="password">
                <el-input
                  v-model="emailForm.password"
                  type="password"
                  placeholder="请输入密码"
                  size="large"
                  show-password
                  clearable
                  @keyup.enter="handleEmailLogin"
                >
                  <template #prefix>
                    <el-icon><Lock /></el-icon>
                  </template>
                </el-input>
              </el-form-item>
              <el-form-item>
                <el-button
                  type="primary"
                  size="large"
                  class="login-btn"
                  :loading="loginLoading"
                  @click="handleEmailLogin"
                >
                  登录
                </el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>
          <el-tab-pane label="微信登录" name="wechat">
            <div class="wechat-login-section">
              <el-icon :size="64" color="#07c160"><ChatDotRound /></el-icon>
              <p class="wechat-hint">{{ isMobileView ? '点击下方按钮跳转微信授权' : '点击下方按钮打开微信扫码登录' }}</p>
              <el-button
                type="success"
                size="large"
                class="wechat-btn"
                :loading="wechatLoading"
                @click="handleWechatLogin"
              >
                <el-icon><ChatDotRound /></el-icon>
                微信登录
              </el-button>
            </div>
          </el-tab-pane>
        </el-tabs>
      </div>
    </div>
    <el-dialog
      v-if="!isMobileView"
      v-model="registerDialogVisible"
      title="手机号注册"
      width="400px"
      :close-on-click-modal="false"
      @closed="resetRegisterForm"
    >
      <el-form
        ref="registerFormRef"
        :model="registerForm"
        :rules="registerRules"
        label-position="top"
      >
        <el-form-item label="手机号" prop="phone">
          <el-input v-model="registerForm.phone" placeholder="请输入手机号" maxlength="11" clearable />
        </el-form-item>
        <el-form-item label="验证码" prop="verifyCode">
          <div class="verify-code-row">
            <el-input v-model="registerForm.verifyCode" placeholder="请输入验证码" maxlength="6" clearable />
            <el-button type="primary" :disabled="registerSmsCountdown > 0" :loading="registerSmsLoading" @click="handleRegisterSendSms">
              {{ registerSmsCountdown > 0 ? `${registerSmsCountdown}s 后重发` : '获取验证码' }}
            </el-button>
          </div>
        </el-form-item>
        <el-form-item label="昵称（选填）" prop="nickname">
          <el-input v-model="registerForm.nickname" placeholder="请输入昵称" clearable />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="registerDialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="registerLoading" @click="handleRegister">注册</el-button>
      </template>
    </el-dialog>

    <Transition name="slide-up">
      <div v-if="isMobileView && showMobileRegister" class="mobile-register-page">
        <div class="mobile-register-header">
          <el-button text @click="showMobileRegister = false">
            <el-icon><ArrowLeft /></el-icon> 返回登录
          </el-button>
          <h2>手机号注册</h2>
        </div>
        <el-form
          ref="registerFormRef"
          :model="registerForm"
          :rules="registerRules"
          label-position="top"
          class="mobile-register-form"
        >
          <el-form-item label="手机号" prop="phone">
            <el-input v-model="registerForm.phone" placeholder="请输入手机号" size="large" maxlength="11" clearable>
              <template #prefix><el-icon><Iphone /></el-icon></template>
            </el-input>
          </el-form-item>
          <el-form-item label="验证码" prop="verifyCode">
            <div class="verify-code-row">
              <el-input v-model="registerForm.verifyCode" placeholder="请输入验证码" size="large" maxlength="6" clearable>
                <template #prefix><el-icon><Message /></el-icon></template>
              </el-input>
              <el-button type="primary" size="large" :disabled="registerSmsCountdown > 0" :loading="registerSmsLoading" @click="handleRegisterSendSms">
                {{ registerSmsCountdown > 0 ? `${registerSmsCountdown}s` : '获取验证码' }}
              </el-button>
            </div>
          </el-form-item>
          <el-form-item label="昵称（选填）" prop="nickname">
            <el-input v-model="registerForm.nickname" placeholder="请输入昵称" size="large" clearable>
              <template #prefix><el-icon><User /></el-icon></template>
            </el-input>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" size="large" class="login-btn" :loading="registerLoading" @click="handleRegister">
              注册
            </el-button>
          </el-form-item>
        </el-form>
      </div>
    </Transition>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, type FormInstance, type FormRules } from 'element-plus'
import { Promotion, Iphone, Message, Lock, ChatDotRound, ArrowLeft, User } from '@element-plus/icons-vue'
import { useAuthStore } from '@/store/auth'

const router = useRouter()
const authStore = useAuthStore()

const windowWidth = ref(window.innerWidth)
const isMobileView = computed(() => windowWidth.value < 768)

function onResize() { windowWidth.value = window.innerWidth }
onMounted(() => window.addEventListener('resize', onResize))
onUnmounted(() => window.removeEventListener('resize', onResize))

const activeTab = ref('phone')
const loginLoading = ref(false)
const smsLoading = ref(false)
const smsCountdown = ref(0)
const wechatLoading = ref(false)
const registerDialogVisible = ref(false)
const showMobileRegister = ref(false)
const registerLoading = ref(false)
const registerSmsLoading = ref(false)
const registerSmsCountdown = ref(0)

const phoneFormRef = ref<FormInstance>()
const emailFormRef = ref<FormInstance>()
const registerFormRef = ref<FormInstance>()

const phoneForm = reactive({
  phone: '',
  verifyCode: '',
})

const emailForm = reactive({
  email: '',
  password: '',
})

const registerForm = reactive({
  phone: '',
  verifyCode: '',
  nickname: '',
})

const phoneRules: FormRules = {
  phone: [
    { required: true, message: '请输入手机号', trigger: 'blur' },
    { pattern: /^1[3-9]\d{9}$/, message: '手机号格式不正确', trigger: 'blur' },
  ],
  verifyCode: [
    { required: true, message: '请输入验证码', trigger: 'blur' },
    { len: 6, message: '验证码为6位数字', trigger: 'blur' },
  ],
}

const emailRules: FormRules = {
  email: [
    { required: true, message: '请输入邮箱', trigger: 'blur' },
    { type: 'email', message: '邮箱格式不正确', trigger: 'blur' },
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, message: '密码至少6位', trigger: 'blur' },
  ],
}

const registerRules: FormRules = {
  phone: [
    { required: true, message: '请输入手机号', trigger: 'blur' },
    { pattern: /^1[3-9]\d{9}$/, message: '手机号格式不正确', trigger: 'blur' },
  ],
  verifyCode: [
    { required: true, message: '请输入验证码', trigger: 'blur' },
    { len: 6, message: '验证码为6位数字', trigger: 'blur' },
  ],
}

function startSmsCountdown() {
  smsCountdown.value = 60
  const timer = setInterval(() => {
    smsCountdown.value--
    if (smsCountdown.value <= 0) clearInterval(timer)
  }, 1000)
}

function startRegisterSmsCountdown() {
  registerSmsCountdown.value = 60
  const timer = setInterval(() => {
    registerSmsCountdown.value--
    if (registerSmsCountdown.value <= 0) clearInterval(timer)
  }, 1000)
}

async function handleSendSms() {
  const valid = await phoneFormRef.value?.validateField('phone').catch(() => false)
  if (!valid) return
  smsLoading.value = true
  try {
    await authStore.sendSmsCode(phoneForm.phone)
    ElMessage.success('验证码已发送')
    startSmsCountdown()
  } finally {
    smsLoading.value = false
  }
}

async function handlePhoneLogin() {
  const valid = await phoneFormRef.value?.validate().catch(() => false)
  if (!valid) return
  loginLoading.value = true
  try {
    await authStore.loginByPhone(phoneForm.phone, phoneForm.verifyCode)
    ElMessage.success('登录成功')
    router.push('/')
  } finally {
    loginLoading.value = false
  }
}

async function handleEmailLogin() {
  const valid = await emailFormRef.value?.validate().catch(() => false)
  if (!valid) return
  loginLoading.value = true
  try {
    await authStore.loginByEmail(emailForm.email, emailForm.password)
    ElMessage.success('登录成功')
    router.push('/')
  } finally {
    loginLoading.value = false
  }
}

async function handleWechatLogin() {
  wechatLoading.value = true
  try {
    const platform = isMobileView.value ? 'mobile' : 'pc'
    const res = await authStore.getWechatUrl(platform)
    window.location.href = res.url
  } catch {
    ElMessage.error('获取微信登录地址失败')
  } finally {
    wechatLoading.value = false
  }
}

function showRegisterDialog() {
  if (isMobileView.value) {
    showMobileRegister.value = true
  } else {
    registerDialogVisible.value = true
  }
}

async function handleRegisterSendSms() {
  const valid = await registerFormRef.value?.validateField('phone').catch(() => false)
  if (!valid) return
  registerSmsLoading.value = true
  try {
    await authStore.sendSmsCode(registerForm.phone)
    ElMessage.success('验证码已发送')
    startRegisterSmsCountdown()
  } finally {
    registerSmsLoading.value = false
  }
}

async function handleRegister() {
  const valid = await registerFormRef.value?.validate().catch(() => false)
  if (!valid) return
  registerLoading.value = true
  try {
    await authStore.registerByPhone(
      registerForm.phone,
      registerForm.verifyCode,
      registerForm.nickname || undefined
    )
    ElMessage.success('注册成功')
    registerDialogVisible.value = false
    showMobileRegister.value = false
    router.push('/')
  } finally {
    registerLoading.value = false
  }
}

function resetRegisterForm() {
  registerForm.phone = ''
  registerForm.verifyCode = ''
  registerForm.nickname = ''
  registerFormRef.value?.resetFields()
}
</script>

<style scoped>
.login-page {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
  overflow: hidden;
}

.login-bg {
  position: absolute;
  inset: 0;
  background: linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
}

.login-bg::before {
  content: '';
  position: absolute;
  inset: 0;
  background: radial-gradient(ellipse at 20% 80%, rgba(64, 158, 255, 0.15) 0%, transparent 50%),
    radial-gradient(ellipse at 80% 20%, rgba(103, 194, 58, 0.08) 0%, transparent 50%);
  pointer-events: none;
}

.login-card-wrapper {
  position: relative;
  z-index: 1;
  width: 100%;
  max-width: 420px;
  padding: 24px;
}

.login-card {
  background: rgba(255, 255, 255, 0.98);
  border-radius: 16px;
  padding: 40px 36px;
  box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.4);
}

.login-header {
  text-align: center;
  margin-bottom: 32px;
}

.logo-icon {
  width: 80px;
  height: 80px;
  margin: 0 auto 16px;
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  border-radius: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
}

.app-title {
  font-size: 28px;
  font-weight: 700;
  color: #1a1a2e;
  margin: 0 0 8px;
}

.app-subtitle {
  font-size: 14px;
  color: #909399;
  margin: 0;
}

.login-tabs :deep(.el-tabs__header) {
  margin-bottom: 24px;
}

.login-tabs :deep(.el-tabs__item) {
  font-size: 15px;
}

.login-tabs :deep(.el-tabs__item.is-active) {
  font-weight: 600;
}

.login-tabs :deep(.el-tabs__indicator) {
  background: linear-gradient(90deg, #409eff, #66b1ff);
}

.login-tabs :deep(.el-tabs__header) {
  border-bottom: 1px solid var(--el-border-color-lighter);
}

.login-form {
  margin-top: 8px;
}

.verify-code-row {
  display: flex;
  gap: 12px;
  width: 100%;
}

.verify-code-row .el-input {
  flex: 1;
}

.login-btn {
  width: 100%;
  height: 44px;
  font-size: 16px;
}

.register-link {
  text-align: center;
  margin-top: 16px;
  font-size: 14px;
  color: #909399;
}

.wechat-login-section {
  padding: 32px 24px;
  text-align: center;
}

.wechat-hint {
  margin: 16px 0 24px;
  font-size: 14px;
  color: #909399;
}

.wechat-btn {
  width: 100%;
  height: 44px;
  font-size: 16px;
  background: #07c160;
  border-color: #07c160;
}

.wechat-btn:hover {
  background: #06ad56;
  border-color: #06ad56;
}

.register-dialog .verify-code-row {
  width: 100%;
}

.mobile-register-page {
  position: fixed;
  inset: 0;
  z-index: 2000;
  background: #fff;
  display: flex;
  flex-direction: column;
  overflow-y: auto;
}

.mobile-register-header {
  padding: 12px 16px;
  border-bottom: 1px solid var(--el-border-color-lighter);
}

.mobile-register-header h2 {
  text-align: center;
  font-size: 20px;
  font-weight: 600;
  margin: 12px 0 0;
}

.mobile-register-form {
  padding: 24px 20px;
  flex: 1;
}

.slide-up-enter-active,
.slide-up-leave-active {
  transition: transform 0.3s ease;
}

.slide-up-enter-from {
  transform: translateY(100%);
}

.slide-up-leave-to {
  transform: translateY(100%);
}

@media (max-width: 768px) {
  .login-card-wrapper {
    padding: 16px;
    max-width: 100%;
  }

  .login-card {
    padding: 28px 20px;
    border-radius: 12px;
  }

  .logo-icon {
    width: 64px;
    height: 64px;
    border-radius: 16px;
  }

  .logo-icon .el-icon {
    font-size: 36px !important;
  }

  .app-title {
    font-size: 22px;
  }

  .login-header {
    margin-bottom: 24px;
  }

  .login-tabs :deep(.el-tabs__item) {
    font-size: 14px;
    padding: 0 12px;
  }

  .verify-code-row {
    flex-direction: column;
    gap: 8px;
  }
}
</style>
