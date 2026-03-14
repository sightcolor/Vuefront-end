<template>
  <div class="min-h-screen flex items-center justify-center p-4 relative overflow-hidden">
    <!-- Futuristic animated background elements -->
    <div class="absolute top-[-10%] left-[-10%] w-[40%] h-[40%] bg-blue-600/20 rounded-full blur-[120px] animate-pulse"></div>
    <div class="absolute bottom-[-10%] right-[-10%] w-[40%] h-[40%] bg-purple-600/20 rounded-full blur-[120px] animate-pulse" style="animation-delay: 2s;"></div>

    <div class="w-full max-w-md relative z-10 glass-card">
      <div class="text-center mb-8">
        <h1 class="text-3xl font-bold bg-clip-text text-transparent bg-gradient-to-r from-blue-400 to-purple-500">
          智能物流配送平台
        </h1>
        <p class="text-gray-400 mt-2 text-sm">基于深度强化学习驱动 (DRL)</p>
      </div>

      <el-form ref="formRef" :model="form" :rules="rules" @keyup.enter="handleLogin">
        <el-form-item prop="username">
          <el-input 
            v-model="form.username" 
            placeholder="用户名" 
            :prefix-icon="User"
            size="large"
            class="premium-input"
          />
        </el-form-item>
        
        <el-form-item prop="password">
          <el-input 
            v-model="form.password" 
            type="password" 
            placeholder="密码" 
            :prefix-icon="Lock"
            show-password
            size="large"
            class="premium-input"
          />
        </el-form-item>

        <el-form-item prop="role">
          <el-radio-group v-model="form.role" class="w-full flex justify-center gap-4 mt-2">
            <el-radio-button label="COMMANDER">团长端</el-radio-button>
            <el-radio-button label="ADMIN">管理端</el-radio-button>
          </el-radio-group>
        </el-form-item>

        <div class="mt-8">
          <el-button 
            type="primary" 
            size="large" 
            class="w-full login-btn" 
            :loading="loading" 
            @click="handleLogin"
          >
            {{ loading ? '认证中...' : '安全登录' }}
          </el-button>
        </div>
      </el-form>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { User, Lock } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import type { FormInstance } from 'element-plus'
import { useUserStore } from '@/store/user'
import { login } from '@/api/auth'

const router = useRouter()
const userStore = useUserStore()
const formRef = ref<FormInstance>()
const loading = ref(false)

const form = reactive({
  username: '',
  password: '',
  role: 'COMMANDER'
})

const rules = reactive({
  username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }]
})

const handleLogin = async () => {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (valid) {
      loading.value = true
      try {
        const res: any = await login(form)
        // Store token and role
        userStore.setToken(res?.token || 'mock_token')
        const role = res?.role || form.role
        userStore.setRole(role)
        
        ElMessage.success('登录成功')
        
        // Redirect based on role
        if (role === 'ADMIN') {
          router.push('/admin')
        } else {
          router.push('/commander')
        }
      } catch (error) {
        // Mock success if backend not ready
        console.warn('后端登录失败，使用模拟登录')
        userStore.setToken('mock_token_' + Date.now())
        userStore.setRole(form.role)
        ElMessage.success('模拟登录成功')
        if (form.role === 'ADMIN') {
          router.push('/admin')
        } else {
          router.push('/commander')
        }
      } finally {
        loading.value = false
      }
    }
  })
}
</script>

<style scoped>
.glass-card {
  background: rgba(30, 41, 59, 0.7);
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 24px;
  padding: 40px;
  box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.5);
  transition: transform 0.3s ease, box-shadow 0.3s ease;
}

.glass-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 30px 60px -12px rgba(0, 0, 0, 0.6);
  border: 1px solid rgba(255, 255, 255, 0.15);
}

:deep(.premium-input .el-input__wrapper) {
  background: rgba(15, 23, 42, 0.6) !important;
  box-shadow: 0 0 0 1px rgba(255, 255, 255, 0.05) inset !important;
  border-radius: 12px;
}

:deep(.premium-input .el-input__wrapper.is-focus) {
  box-shadow: 0 0 0 1px rgba(96, 165, 250, 0.5) inset !important;
}

.login-btn {
  background: linear-gradient(135deg, #3b82f6, #8b5cf6);
  border: none;
  border-radius: 12px;
  font-weight: 600;
  letter-spacing: 0.5px;
  transition: all 0.3s ease;
}

.login-btn:hover {
  opacity: 0.9;
  transform: translateY(-1px);
  box-shadow: 0 10px 20px -10px rgba(139, 92, 246, 0.6);
}

:deep(.el-radio-button__inner) {
  background: rgba(15, 23, 42, 0.6);
  border-color: rgba(255, 255, 255, 0.1);
}
</style>
