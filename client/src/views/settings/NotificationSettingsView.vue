<template>
  <div class="notification-settings-view">
    <template v-if="isMobile">
      <div class="mobile-page-content" v-loading="loading">
        <div
          v-for="ch in channels"
          :key="ch.channel"
          class="ios-setting-cell"
        >
          <div class="ios-cell-main" @click="ch.enabled = !ch.enabled; markDirty()">
            <div class="ios-cell-left">
              <el-icon :size="22" class="ios-cell-icon">
                <component :is="channelIcon(ch.channel)" />
              </el-icon>
              <span class="ios-cell-label">{{ channelLabel(ch.channel) }}</span>
            </div>
            <el-switch
              v-model="ch.enabled"
              @click.stop
              @change="markDirty"
            />
          </div>

          <el-collapse-transition>
            <div v-if="ch.enabled" class="ios-cell-expand">
              <template v-if="ch.channel === 'EMAIL'">
                <el-input
                  v-model="ch.configEmail"
                  placeholder="接收通知的邮箱"
                  size="large"
                  @input="markDirty"
                />
              </template>
              <template v-if="ch.channel === 'SMS'">
                <el-input
                  v-model="ch.configPhone"
                  placeholder="接收通知的手机号"
                  size="large"
                  @input="markDirty"
                />
              </template>
              <template v-if="ch.channel === 'WECHAT'">
                <el-input
                  v-model="ch.configOpenid"
                  placeholder="微信 OpenID"
                  size="large"
                  @input="markDirty"
                />
              </template>
              <el-button
                size="small"
                style="margin-top: 10px"
                :loading="ch.testing"
                @click="handleTest(ch)"
              >发送测试通知</el-button>
            </div>
          </el-collapse-transition>
        </div>
      </div>

      <div class="mobile-save-bar">
        <el-button
          type="primary"
          size="large"
          :loading="saving"
          :disabled="!dirty"
          style="width: 100%"
          @click="handleSave"
        >保存设置</el-button>
      </div>
    </template>

    <template v-else>
      <div class="page-header">
        <h2 class="page-title">通知设置</h2>
      </div>

      <el-card shadow="never" v-loading="loading">
        <div class="channel-list">
          <div v-for="ch in channels" :key="ch.channel" class="channel-item">
            <div class="channel-header">
              <div class="channel-info">
                <el-icon :size="20" class="channel-icon">
                  <component :is="channelIcon(ch.channel)" />
                </el-icon>
                <span class="channel-name">{{ channelLabel(ch.channel) }}</span>
              </div>
              <el-switch v-model="ch.enabled" @change="markDirty" />
            </div>

            <el-collapse-transition>
              <div v-if="ch.enabled" class="channel-config">
                <template v-if="ch.channel === 'EMAIL'">
                  <el-form-item label="邮箱地址" label-width="80px">
                    <el-input
                      v-model="ch.configEmail"
                      placeholder="接收通知的邮箱"
                      style="max-width: 320px"
                      @input="markDirty"
                    />
                  </el-form-item>
                </template>
                <template v-if="ch.channel === 'SMS'">
                  <el-form-item label="手机号码" label-width="80px">
                    <el-input
                      v-model="ch.configPhone"
                      placeholder="接收通知的手机号"
                      style="max-width: 320px"
                      @input="markDirty"
                    />
                  </el-form-item>
                </template>
                <template v-if="ch.channel === 'WECHAT'">
                  <el-form-item label="微信 ID" label-width="80px">
                    <el-input
                      v-model="ch.configOpenid"
                      placeholder="微信 OpenID"
                      style="max-width: 320px"
                      @input="markDirty"
                    />
                  </el-form-item>
                </template>

                <el-button
                  size="small"
                  :loading="ch.testing"
                  @click="handleTest(ch)"
                >发送测试通知</el-button>
              </div>
            </el-collapse-transition>
          </div>
        </div>

        <div class="action-bar">
          <el-button type="primary" :loading="saving" :disabled="!dirty" @click="handleSave">
            保存设置
          </el-button>
        </div>
      </el-card>
    </template>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { ChatDotRound, Iphone, Message } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import {
  getNotificationConfig,
  updateNotificationConfig,
  sendTestNotification,
} from '@/api/notification'

const windowWidth = ref(window.innerWidth)
const isMobile = computed(() => windowWidth.value < 768)
function onResize() { windowWidth.value = window.innerWidth }

interface ChannelRow {
  channel: string
  enabled: boolean
  configEmail: string
  configPhone: string
  configOpenid: string
  testing: boolean
}

const loading = ref(false)
const saving = ref(false)
const dirty = ref(false)
const channels = ref<ChannelRow[]>([])

function channelLabel(ch: string): string {
  const map: Record<string, string> = { WECHAT: '微信通知', SMS: '短信通知', EMAIL: '邮件通知' }
  return map[ch] || ch
}

function channelIcon(ch: string) {
  const map: Record<string, any> = { WECHAT: ChatDotRound, SMS: Iphone, EMAIL: Message }
  return map[ch] || Message
}

function markDirty() {
  dirty.value = true
}

async function fetchConfig() {
  loading.value = true
  try {
    const res: any = await getNotificationConfig()
    channels.value = (res.channels || []).map((c: any) => ({
      channel: c.channel,
      enabled: c.enabled,
      configEmail: c.config_json?.email || '',
      configPhone: c.config_json?.phone || '',
      configOpenid: c.config_json?.openid || '',
      testing: false,
    }))
    dirty.value = false
  } finally {
    loading.value = false
  }
}

async function handleSave() {
  saving.value = true
  try {
    const payload = channels.value.map(ch => ({
      channel: ch.channel,
      enabled: ch.enabled,
      config_json: buildConfigJson(ch),
    }))
    await updateNotificationConfig({ channels: payload })
    ElMessage.success('保存成功')
    dirty.value = false
  } finally {
    saving.value = false
  }
}

function buildConfigJson(ch: ChannelRow): Record<string, string> | null {
  if (ch.channel === 'EMAIL' && ch.configEmail) return { email: ch.configEmail }
  if (ch.channel === 'SMS' && ch.configPhone) return { phone: ch.configPhone }
  if (ch.channel === 'WECHAT' && ch.configOpenid) return { openid: ch.configOpenid }
  return null
}

async function handleTest(ch: ChannelRow) {
  ch.testing = true
  try {
    await sendTestNotification({ channel: ch.channel })
    ElMessage.success(`${channelLabel(ch.channel)}测试已发送`)
  } catch {
    ElMessage.error('测试通知发送失败')
  } finally {
    ch.testing = false
  }
}

onMounted(() => {
  window.addEventListener('resize', onResize)
  fetchConfig()
})

onUnmounted(() => {
  window.removeEventListener('resize', onResize)
})
</script>

<style scoped>
.notification-settings-view {
  max-width: 800px;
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

.channel-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.channel-item {
  border: 1px solid var(--el-border-color-lighter);
  border-radius: 8px;
  padding: 16px;
}

.channel-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.channel-info {
  display: flex;
  align-items: center;
  gap: 8px;
}

.channel-icon {
  color: var(--el-color-primary);
}

.channel-name {
  font-size: 16px;
  font-weight: 500;
}

.channel-config {
  margin-top: 12px;
  padding-top: 12px;
  border-top: 1px solid var(--el-border-color-extra-light);
}

.action-bar {
  margin-top: 24px;
  display: flex;
  justify-content: flex-end;
}

.ios-setting-cell {
  background: #fff;
  border-bottom: 0.5px solid var(--ios-separator, rgba(60, 60, 67, 0.12));
}

.ios-cell-main {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 14px 16px;
  min-height: 44px;
}

.ios-cell-left {
  display: flex;
  align-items: center;
  gap: 14px;
}

.ios-cell-icon {
  color: var(--ios-blue, #007AFF);
}

.ios-cell-label {
  font-size: 17px;
  font-weight: 500;
  color: var(--ios-label, #000);
}

.ios-cell-expand {
  padding: 0 16px 14px;
}

.mobile-save-bar {
  position: fixed;
  left: 0;
  right: 0;
  bottom: 56px;
  padding: 10px 16px;
  background: var(--ios-nav-bg, rgba(249, 249, 249, 0.94));
  backdrop-filter: saturate(180%) blur(20px);
  -webkit-backdrop-filter: saturate(180%) blur(20px);
  border-top: 0.5px solid var(--ios-separator, rgba(60, 60, 67, 0.12));
  z-index: 90;
}
</style>
