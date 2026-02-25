<template>
  <el-dialog
    :model-value="visible"
    :title="dialogTitle"
    :width="isMobile ? undefined : '780px'"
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
      <div class="section-header">
        <span>基本信息</span>
        <el-tag v-if="form.version" size="small" type="info">v{{ form.version }}</el-tag>
      </div>

      <el-form-item label="名称" prop="name">
        <el-input v-model="form.name" placeholder="请输入模板名称" maxlength="100" />
      </el-form-item>
      <el-form-item label="描述" prop="description">
        <el-input
          v-model="form.description"
          type="textarea"
          placeholder="请输入模板描述"
          maxlength="500"
          :rows="3"
        />
      </el-form-item>

      <el-divider />

      <div class="section-header">
        <span>识别目标</span>
        <el-button
          v-if="mode !== 'view'"
          size="small"
          type="primary"
          plain
          @click="addNewTarget"
        >添加目标</el-button>
      </div>

      <template v-if="isMobile">
        <div v-if="targets.length === 0" class="mobile-list-empty">暂无目标</div>
        <div
          v-for="(row, idx) in targets"
          :key="idx"
          class="mobile-card mobile-sub-card"
        >
          <template v-if="!row.saved">
            <el-form-item label="目标名称" label-position="top">
              <el-input v-model="row.target_label" placeholder="目标名称" />
            </el-form-item>
            <el-form-item label="置信度阈值" label-position="top">
              <el-slider
                v-model="row.confidence_threshold"
                :min="0"
                :max="1"
                :step="0.01"
                :show-tooltip="true"
              />
            </el-form-item>
            <el-form-item label="预警目标" label-position="top">
              <el-switch
                v-model="row.is_alert_target"
                :active-value="1"
                :inactive-value="0"
              />
            </el-form-item>
            <div class="mobile-card-actions" v-if="mode !== 'view'">
              <el-button size="small" type="primary" :loading="row.saving" @click="saveTarget(row, idx)">保存</el-button>
              <el-popconfirm title="确定删除？" @confirm="deleteTarget(row, idx)">
                <template #reference>
                  <el-button size="small" type="danger" plain>删除</el-button>
                </template>
              </el-popconfirm>
            </div>
          </template>
          <template v-else>
            <div class="mobile-card-header">
              <span class="mobile-card-title">{{ row.target_label }}</span>
              <el-tag :type="row.is_alert_target === 1 ? 'danger' : 'info'" size="small">
                {{ row.is_alert_target === 1 ? '预警' : '非预警' }}
              </el-tag>
            </div>
            <div class="mobile-card-row">
              <span class="label">置信度</span>
              <span>{{ row.confidence_threshold }}</span>
            </div>
            <div class="mobile-card-actions" v-if="mode !== 'view'">
              <el-popconfirm title="确定删除？" @confirm="deleteTarget(row, idx)">
                <template #reference>
                  <el-button size="small" type="danger" plain>删除</el-button>
                </template>
              </el-popconfirm>
            </div>
          </template>
        </div>
      </template>

      <template v-else>
        <el-table :data="targets" border size="small" style="margin-bottom: 16px">
          <el-table-column label="目标名称" min-width="140">
            <template #default="{ row }">
              <el-input
                v-if="!row.saved"
                v-model="row.target_label"
                placeholder="目标名称"
                size="small"
              />
              <span v-else>{{ row.target_label }}</span>
            </template>
          </el-table-column>
          <el-table-column label="置信度阈值" width="200">
            <template #default="{ row }">
              <el-slider
                v-if="!row.saved"
                v-model="row.confidence_threshold"
                :min="0"
                :max="1"
                :step="0.01"
                :show-tooltip="true"
                style="padding: 0 8px"
              />
              <span v-else>{{ row.confidence_threshold }}</span>
            </template>
          </el-table-column>
          <el-table-column label="预警目标" width="100" align="center">
            <template #default="{ row }">
              <el-switch
                v-if="!row.saved"
                v-model="row.is_alert_target"
                :active-value="1"
                :inactive-value="0"
                size="small"
              />
              <el-tag v-else :type="row.is_alert_target === 1 ? 'danger' : 'info'" size="small">
                {{ row.is_alert_target === 1 ? '是' : '否' }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="120" align="center" v-if="mode !== 'view'">
            <template #default="{ row, $index }">
              <el-button
                v-if="!row.saved"
                link
                type="primary"
                size="small"
                :loading="row.saving"
                @click="saveTarget(row, $index)"
              >保存</el-button>
              <el-popconfirm title="确定删除？" @confirm="deleteTarget(row, $index)">
                <template #reference>
                  <el-button link type="danger" size="small">删除</el-button>
                </template>
              </el-popconfirm>
            </template>
          </el-table-column>
        </el-table>
      </template>

      <el-divider />

      <div class="section-header">
        <span>预警规则</span>
        <el-button
          v-if="mode !== 'view'"
          size="small"
          type="primary"
          plain
          @click="addNewRule"
        >添加规则</el-button>
      </div>

      <template v-if="isMobile">
        <div v-if="alertRules.length === 0" class="mobile-list-empty">暂无规则</div>
        <div
          v-for="(row, idx) in alertRules"
          :key="idx"
          class="mobile-card mobile-sub-card"
        >
          <template v-if="!row.saved">
            <el-form-item label="规则名称" label-position="top">
              <el-input v-model="row.rule_name" placeholder="规则名称" />
            </el-form-item>
            <el-form-item label="预警等级" label-position="top">
              <el-select v-model="row.alert_level" style="width: 100%">
                <el-option label="普通" :value="1" />
                <el-option label="重要" :value="2" />
                <el-option label="紧急" :value="3" />
              </el-select>
            </el-form-item>
            <el-form-item label="条件配置" label-position="top">
              <el-input
                v-model="row.rule_condition_str"
                type="textarea"
                placeholder='JSON 格式，如 {"count": 3}'
                :rows="2"
              />
            </el-form-item>
            <div class="mobile-card-actions" v-if="mode !== 'view'">
              <el-button size="small" type="primary" :loading="row.saving" @click="saveRule(row, idx)">保存</el-button>
              <el-popconfirm title="确定删除？" @confirm="deleteRule(row, idx)">
                <template #reference>
                  <el-button size="small" type="danger" plain>删除</el-button>
                </template>
              </el-popconfirm>
            </div>
          </template>
          <template v-else>
            <div class="mobile-card-header">
              <span class="mobile-card-title">{{ row.rule_name }}</span>
              <el-tag :type="levelTag(row.alert_level)" size="small">
                {{ levelLabel(row.alert_level) }}
              </el-tag>
            </div>
            <div class="mobile-card-row">
              <span class="label">条件</span>
              <code class="condition-code">{{ JSON.stringify(row.rule_condition) }}</code>
            </div>
            <div class="mobile-card-actions" v-if="mode !== 'view'">
              <el-popconfirm title="确定删除？" @confirm="deleteRule(row, idx)">
                <template #reference>
                  <el-button size="small" type="danger" plain>删除</el-button>
                </template>
              </el-popconfirm>
            </div>
          </template>
        </div>
      </template>

      <template v-else>
        <el-table :data="alertRules" border size="small" style="margin-bottom: 16px">
          <el-table-column label="规则名称" min-width="140">
            <template #default="{ row }">
              <el-input
                v-if="!row.saved"
                v-model="row.rule_name"
                placeholder="规则名称"
                size="small"
              />
              <span v-else>{{ row.rule_name }}</span>
            </template>
          </el-table-column>
          <el-table-column label="预警等级" width="140">
            <template #default="{ row }">
              <el-select v-if="!row.saved" v-model="row.alert_level" size="small" style="width: 100%">
                <el-option label="普通" :value="1" />
                <el-option label="重要" :value="2" />
                <el-option label="紧急" :value="3" />
              </el-select>
              <el-tag v-else :type="levelTag(row.alert_level)" size="small">
                {{ levelLabel(row.alert_level) }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="条件配置" min-width="200">
            <template #default="{ row }">
              <el-input
                v-if="!row.saved"
                v-model="row.rule_condition_str"
                type="textarea"
                placeholder='JSON 格式，如 {"count": 3}'
                :rows="2"
                size="small"
              />
              <code v-else class="condition-code">{{ JSON.stringify(row.rule_condition) }}</code>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="120" align="center" v-if="mode !== 'view'">
            <template #default="{ row, $index }">
              <el-button
                v-if="!row.saved"
                link
                type="primary"
                size="small"
                :loading="row.saving"
                @click="saveRule(row, $index)"
              >保存</el-button>
              <el-popconfirm title="确定删除？" @confirm="deleteRule(row, $index)">
                <template #reference>
                  <el-button link type="danger" size="small">删除</el-button>
                </template>
              </el-popconfirm>
            </template>
          </el-table-column>
        </el-table>
      </template>
    </el-form>

    <template #footer v-if="mode !== 'view'">
      <el-button @click="$emit('update:visible', false)">取消</el-button>
      <el-button type="primary" :loading="submitting" @click="handleSubmit">保存模板</el-button>
    </template>
  </el-dialog>
</template>

<script setup lang="ts">
import { ref, reactive, computed, watch } from 'vue'
import type { FormInstance, FormRules } from 'element-plus'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  getTemplate,
  createTemplate,
  updateTemplate,
  addTarget,
  removeTarget,
  addAlertRule,
  removeAlertRule,
} from '@/api/template'

const props = defineProps<{
  visible: boolean
  mode: 'create' | 'edit' | 'view'
  templateId: string | null
  isMobile?: boolean
}>()

const emit = defineEmits<{
  (e: 'update:visible', v: boolean): void
  (e: 'saved'): void
}>()

const formRef = ref<FormInstance>()
const submitting = ref(false)

const form = reactive({
  name: '',
  description: '',
  version: 0,
})

const targets = ref<any[]>([])
const alertRules = ref<any[]>([])

const dialogTitle = computed(() => {
  if (props.mode === 'create') return '新建检测模板'
  if (props.mode === 'edit') return '编辑检测模板'
  return '检测模板详情'
})

const rules: FormRules = {
  name: [{ required: true, message: '请输入模板名称', trigger: 'blur' }],
}

function levelLabel(v: number) {
  return { 1: '普通', 2: '重要', 3: '紧急' }[v] || '未知'
}

function levelTag(v: number): '' | 'success' | 'info' | 'warning' | 'danger' {
  return { 1: 'info', 2: 'warning', 3: 'danger' }[v] as any || 'info'
}

watch(
  () => props.visible,
  async (val) => {
    if (!val) return
    form.name = ''
    form.description = ''
    form.version = 0
    targets.value = []
    alertRules.value = []

    if (props.templateId && props.mode !== 'create') {
      try {
        const res: any = await getTemplate(props.templateId)
        form.name = res.name || ''
        form.description = res.description || ''
        form.version = res.version || 0
        targets.value = (res.targets || []).map((t: any) => ({
          ...t,
          saved: true,
          saving: false,
        }))
        alertRules.value = (res.alert_rules || []).map((r: any) => ({
          ...r,
          rule_condition_str: JSON.stringify(r.rule_condition),
          saved: true,
          saving: false,
        }))
      } catch {
        ElMessage.error('加载模板失败')
      }
    }
  },
)

function addNewTarget() {
  targets.value.push({
    target_label: '',
    confidence_threshold: 0.5,
    is_alert_target: 0,
    saved: false,
    saving: false,
  })
}

async function saveTarget(row: any, idx: number) {
  if (!row.target_label.trim()) {
    ElMessage.warning('请输入目标名称')
    return
  }
  if (!props.templateId) return
  row.saving = true
  try {
    const res: any = await addTarget(props.templateId, {
      target_label: row.target_label,
      confidence_threshold: row.confidence_threshold,
      is_alert_target: row.is_alert_target,
    })
    targets.value[idx] = { ...res, saved: true, saving: false }
    ElMessage.success('目标已保存')
  } catch {
    row.saving = false
  }
}

async function deleteTarget(row: any, idx: number) {
  if (row.id && props.templateId) {
    await removeTarget(props.templateId, row.id)
  }
  targets.value.splice(idx, 1)
  ElMessage.success('目标已删除')
}

function addNewRule() {
  alertRules.value.push({
    rule_name: '',
    alert_level: 1,
    rule_condition: {},
    rule_condition_str: '{}',
    saved: false,
    saving: false,
  })
}

async function saveRule(row: any, idx: number) {
  if (!row.rule_name.trim()) {
    ElMessage.warning('请输入规则名称')
    return
  }
  let condition: Record<string, any>
  try {
    condition = JSON.parse(row.rule_condition_str)
  } catch {
    ElMessage.warning('条件配置必须为有效 JSON')
    return
  }
  if (!props.templateId) return
  row.saving = true
  try {
    const res: any = await addAlertRule(props.templateId, {
      rule_name: row.rule_name,
      rule_condition: condition,
      alert_level: row.alert_level,
    })
    alertRules.value[idx] = {
      ...res,
      rule_condition_str: JSON.stringify(res.rule_condition),
      saved: true,
      saving: false,
    }
    ElMessage.success('规则已保存')
  } catch {
    row.saving = false
  }
}

async function deleteRule(row: any, idx: number) {
  if (row.id && props.templateId) {
    await removeAlertRule(props.templateId, row.id)
  }
  alertRules.value.splice(idx, 1)
  ElMessage.success('规则已删除')
}

async function handleSubmit() {
  const valid = await formRef.value?.validate().catch(() => false)
  if (!valid) return

  submitting.value = true
  try {
    if (props.mode === 'create') {
      await createTemplate({ name: form.name, description: form.description || undefined })
      ElMessage.success('创建成功')
    } else {
      try {
        await updateTemplate(props.templateId!, {
          name: form.name,
          description: form.description || undefined,
          version: form.version,
        })
        ElMessage.success('更新成功')
      } catch (err: any) {
        const code = err?.response?.data?.code
        if (code === 60005) {
          await ElMessageBox.alert(
            '模板已被其他用户修改，请刷新后重试',
            '版本冲突',
            { confirmButtonText: '确定', type: 'warning' },
          )
          return
        }
        throw err
      }
    }
    emit('saved')
  } finally {
    submitting.value = false
  }
}
</script>

<style scoped>
.section-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 12px;
  font-weight: 600;
  font-size: 15px;
  color: var(--el-text-color-primary);
}

.condition-code {
  font-size: 12px;
  background: var(--el-fill-color-light);
  padding: 2px 6px;
  border-radius: 4px;
  word-break: break-all;
}

.mobile-sub-card {
  border: 1px solid var(--el-border-color-lighter);
  border-radius: 10px;
  padding: 12px 14px;
  margin-bottom: 10px;
  background: var(--el-fill-color-blank);
}

.mobile-list-empty {
  text-align: center;
  color: var(--el-text-color-placeholder);
  padding: 20px 0;
  font-size: 14px;
}
</style>
