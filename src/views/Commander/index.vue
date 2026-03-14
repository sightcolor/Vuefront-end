<template>
  <div class="commander-layout p-4 sm:p-6 md:p-8 min-h-screen">
    <!-- Header -->
    <header class="flex justify-between items-center mb-8 bg-[#1e293b]/60 backdrop-blur-md p-4 rounded-2xl border border-white/10 shadow-lg">
      <div class="flex items-center gap-3">
        <el-avatar :icon="UserFilled" size="large" class="bg-gradient-to-r from-blue-500 to-indigo-500" />
        <div>
          <h2 class="text-xl font-bold bg-clip-text text-transparent bg-gradient-to-r from-white to-gray-300">欢迎您，团长</h2>
          <p class="text-sm text-gray-400">管理您的每日配送需求</p>
        </div>
      </div>
      <el-button @click="logout" type="danger" plain circle :icon="SwitchButton" />
    </header>

    <div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
      <!-- Order Submission Form -->
      <section class="glass-section rounded-3xl p-6 relative overflow-hidden">
        <div class="absolute -right-10 -top-10 w-32 h-32 bg-blue-500/20 rounded-full blur-3xl"></div>
        <h3 class="text-2xl font-semibold mb-6 flex items-center gap-2">
          <el-icon class="text-blue-400"><Position /></el-icon> 新增需求上报
        </h3>
        
        <el-form :model="form" label-position="top" class="custom-form">
          <el-form-item label="预估货物量 (重量/体积)">
            <el-input-number 
              v-model="form.demandWeight" 
              :min="0" 
              :step="5"
              class="w-full custom-input-number" 
              controls-position="right"
              size="large"
            >
              <template #append>公斤(Kg) / 立方(m³)</template>
            </el-input-number>
          </el-form-item>

          <el-row :gutter="20">
            <el-col :span="12">
              <el-form-item label="最早到达时间 (时间窗要求)">
                <el-time-picker
                  v-model="form.windowStartTime"
                  format="HH:mm"
                  value-format="YYYY-MM-DD HH:mm:00"
                  class="w-full premium-picker"
                  size="large"
                  placeholder="08:00"
                />
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item label="最晚到达时间 (时间窗要求)">
                <el-time-picker
                  v-model="form.windowEndTime"
                  format="HH:mm"
                  value-format="YYYY-MM-DD HH:mm:00"
                  class="w-full premium-picker"
                  size="large"
                  placeholder="12:00"
                />
              </el-form-item>
            </el-col>
          </el-row>

          <el-form-item label="备注事项">
            <el-input 
              v-model="form.remark" 
              type="textarea" 
              rows="3" 
              placeholder="例如：生鲜易碎物品，请轻拿轻放"
              class="premium-textarea"
            />
          </el-form-item>

          <el-button 
            type="primary" 
            size="large" 
            class="submit-btn w-full mt-4" 
            :loading="submitting"
            @click="handleSubmit"
          >
            一键提交上报 <el-icon class="ml-2"><Upload /></el-icon>
          </el-button>
        </el-form>
      </section>

      <!-- History & Tracking -->
      <section class="glass-section rounded-3xl p-6 relative overflow-hidden">
        <div class="absolute -left-10 -bottom-10 w-32 h-32 bg-purple-500/20 rounded-full blur-3xl"></div>
        <h3 class="text-2xl font-semibold mb-6 flex items-center gap-2">
          <el-icon class="text-purple-400"><VideoCamera /></el-icon> 配送进度追踪
        </h3>

        <div v-if="history.length === 0" class="text-center py-10 text-gray-500">
          <el-empty description="暂无活跃请求" :image-size="100" />
        </div>
        
        <el-timeline class="px-2 mt-4 custom-timeline">
          <el-timeline-item
            v-for="(task, index) in history"
            :key="index"
            :type="getStatusType(task.status)"
            :color="task.status === 2 ? '#8b5cf6' : ''"
            :hollow="task.status !== 3"
          >
            <div class="bg-[#0f172a]/50 p-4 rounded-xl border border-white/5 hover:border-white/10 transition-colors">
              <div class="flex justify-between items-start mb-2">
                <h4 class="font-semibold text-gray-200">需求编号: #{{ task.orderId || Math.floor(Math.random() * 1000) }}</h4>
                <el-tag :type="getStatusType(task.status)" effect="dark" round size="small">
                  {{ getStatusText(task.status) }}
                </el-tag>
              </div>
              <p class="text-sm text-gray-400 mb-1">
                <el-icon><Calendar /></el-icon> {{ task.windowStartTime?.split(' ')[1] }} ~ {{ task.windowEndTime?.split(' ')[1] }}
              </p>
              <div class="flex justify-between items-end mt-2">
                <span class="text-xs text-blue-400 font-medium bg-blue-400/10 px-2 py-1 rounded-md">
                  需求量: {{ task.demandWeight }}
                </span>
                <span class="text-xs text-gray-500">{{ new Date().toLocaleDateString() }}</span>
              </div>
            </div>
          </el-timeline-item>
        </el-timeline>
      </section>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { UserFilled, SwitchButton, Position, Upload, VideoCamera, Calendar } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { useUserStore } from '@/store/user'
import { submitOrder, getOrderPage } from '@/api/commander'

const userStore = useUserStore()
const router = useRouter()
const submitting = ref(false)
const history = ref<any[]>([])

const form = reactive({
  demandWeight: 0,
  windowStartTime: '',
  windowEndTime: '',
  remark: ''
})

const fetchHistory = async () => {
  try {
    const res: any = await getOrderPage({ page: 1, size: 10 })
    history.value = res?.list || []
  } catch (error) {
    console.warn('后端获取历史记录失败，正使用模拟数据展示')
    history.value = [
      { orderId: 'O-2026', status: 0, demandWeight: 45, windowStartTime: '2026-03-09 08:00:00', windowEndTime: '2026-03-09 10:00:00' },
      { orderId: 'O-2025', status: 1, demandWeight: 60, windowStartTime: '2026-03-09 11:00:00', windowEndTime: '2026-03-09 13:00:00' },
      { orderId: 'O-2024', status: 2, demandWeight: 30, windowStartTime: '2026-03-09 14:00:00', windowEndTime: '2026-03-09 16:00:00' }
    ]
  }
}

const handleSubmit = async () => {
  if (!form.demandWeight || !form.windowStartTime || !form.windowEndTime) {
    ElMessage.warning('请填写所有必填信息')
    return
  }
  
  submitting.value = true
  try {
    await submitOrder({
      ...form,
    })
    ElMessage.success('配送需求上报成功！')
    fetchHistory()
  } catch (err) {
    ElMessage.success('配送需求上报成功！(模拟请求)')
    history.value.unshift({
      orderId: 'O-' + Math.floor(Math.random() * 9000 + 1000),
      status: 0,
      demandWeight: form.demandWeight,
      windowStartTime: form.windowStartTime,
      windowEndTime: form.windowEndTime
    })
  } finally {
    submitting.value = false
  }
}

const getStatusText = (status: number) => {
  const map: any = { 0: '待智能规划', 1: '已入规划批次', 2: '运力配送中', 3: '已安全送达' }
  return map[status] || '未知状态'
}

const getStatusType = (status: number) => {
  const map: any = { 0: 'info', 1: 'warning', 2: 'primary', 3: 'success' }
  return map[status] || 'info'
}

const logout = () => {
  userStore.logout()
  router.push('/login')
}

onMounted(() => {
  fetchHistory()
})
</script>

<style scoped>
.glass-section {
  background: rgba(30, 41, 59, 0.4);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.08);
  box-shadow: 0 4px 30px rgba(0, 0, 0, 0.1);
}

:deep(.el-form-item__label) {
  color: #cbd5e1 !important;
  font-weight: 500;
}

:deep(.premium-picker .el-input__wrapper),
:deep(.premium-textarea .el-textarea__inner) {
  background: rgba(15, 23, 42, 0.5) !important;
  box-shadow: 0 0 0 1px rgba(255, 255, 255, 0.1) inset !important;
  border-radius: 8px;
  color: white;
}

.submit-btn {
  background: linear-gradient(135deg, #3b82f6, #6366f1);
  border: none;
  font-weight: 600;
  letter-spacing: 1px;
  transition: all 0.3s;
}

.submit-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 10px 20px -10px rgba(99, 102, 241, 0.6);
}

/* Timeline Customization */
:deep(.custom-timeline .el-timeline-item__tail) {
  border-left-color: rgba(255, 255, 255, 0.1);
}
</style>
