<template>
  <div class="min-h-screen flex items-center justify-center p-4 relative overflow-hidden">
    <!-- Futuristic animated background elements -->
    <div class="absolute top-[-10%] left-[-10%] w-[40%] h-[40%] bg-blue-600/20 rounded-full blur-[120px] animate-pulse"></div>
    <div class="absolute bottom-[-10%] right-[-10%] w-[40%] h-[40%] bg-purple-600/20 rounded-full blur-[120px] animate-pulse" style="animation-delay: 2s;"></div>

    <div class="absolute top-6 right-8 z-50">
      <el-button 
        circle 
        class="theme-toggle-btn w-12 h-12 text-xl shadow-xl backdrop-blur-md bg-[var(--glass-bg)] border-[var(--el-border-color-light)] text-[var(--el-text-color-primary)]"
        @click="toggleTheme"
      >
        <el-icon v-if="isLight"><Moon /></el-icon>
        <el-icon v-else><Sunny /></el-icon>
      </el-button>
    </div>

    <div :class="['w-full transition-all duration-500 relative z-10 glass-card', isRegister ? 'max-w-2xl' : 'max-w-lg']">
      <div class="text-center mb-8">
        <h1 class="text-3xl font-bold bg-clip-text text-transparent bg-gradient-to-r from-blue-400 to-purple-500">
          智能物流配送平台
        </h1>
        <p class="text-gray-400 mt-2 text-sm">{{ isRegister ? '团长入驻注册' : '基于深度强化学习驱动 (DRL)' }}</p>
      </div>

      <el-form ref="formRef" :model="form" :rules="rules" label-position="top" @keyup.enter="handleSubmit">
        <el-row :gutter="20">
          <el-col :span="isRegister ? 12 : 24">
            <el-form-item prop="username">
              <el-input 
                v-model="form.username" 
                placeholder="用户名" 
                :prefix-icon="User"
                size="large"
                class="premium-input"
              />
            </el-form-item>
          </el-col>
          <el-col :span="isRegister ? 12 : 24">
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
          </el-col>
        </el-row>

        <template v-if="isRegister">
          <el-row :gutter="20">
            <el-col :span="12">
              <el-form-item prop="confirmPassword">
                <el-input 
                  v-model="form.confirmPassword" 
                  type="password" 
                  placeholder="确认密码" 
                  :prefix-icon="Lock"
                  show-password
                  size="large"
                  class="premium-input"
                />
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item prop="realName">
                <el-input 
                  v-model="form.realName" 
                  placeholder="真实姓名" 
                  :prefix-icon="Avatar"
                  size="large"
                  class="premium-input"
                />
              </el-form-item>
            </el-col>
          </el-row>

          <el-row :gutter="20">
            <el-col :span="12">
              <el-form-item prop="phone">
                <el-input 
                  v-model="form.phone" 
                  placeholder="手机号" 
                  :prefix-icon="Phone"
                  size="large"
                  class="premium-input"
                />
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item prop="communityName">
                <el-input 
                  v-model="form.communityName" 
                  placeholder="所属社区" 
                  :prefix-icon="House"
                  size="large"
                  class="premium-input"
                />
              </el-form-item>
            </el-col>
          </el-row>

          <el-form-item prop="address">
            <div class="flex gap-2">
              <el-input 
                v-model="form.address" 
                placeholder="详细地址 (或在地图中点击选择)" 
                :prefix-icon="Location"
                size="large"
                class="premium-input flex-1"
                id="registration-address-input"
              />
              <el-button type="primary" size="large" @click="showMapPicker = true" class="map-picker-btn">
                <el-icon><MapLocation /></el-icon>
              </el-button>
            </div>
          </el-form-item>

          <!-- Hidden coordinated fields - still submitted but filled via map -->
          <div class="hidden">
            <el-input-number v-model="form.longitude" />
            <el-input-number v-model="form.latitude" />
          </div>

          <!-- Map Picker Dialog -->
          <el-dialog
            v-model="showMapPicker"
            title="地图定位"
            width="90%"
            top="8vh"
            class="premium-dialog"
            destroy-on-close
            append-to-body
            @opened="initPickerMap"
            @closed="handleDialogClose"
          >
            <div class="relative h-[500px] w-full rounded-xl overflow-hidden border border-white/10">
              <div id="picker-map-container" class="w-full h-full"></div>
              <div class="absolute top-4 left-4 right-4 z-10">
                <el-input
                  id="map-keyword-input"
                  v-model="mapKeyword"
                  placeholder="搜索地点/社区/楼盘..."
                  size="large"
                  class="search-overlay-input"
                  clearable
                >
                  <template #prefix>
                    <el-icon><Search /></el-icon>
                  </template>
                </el-input>
              </div>
              <div class="absolute bottom-4 left-4 z-10 bg-[var(--glass-bg-deep)] backdrop-blur p-4 rounded-xl border border-blue-500/30 text-xs shadow-2xl">
                <p class="text-blue-400 mb-1 font-bold">已选坐标：</p>
                <code class="text-[var(--el-text-color-primary)]">{{ form.longitude.toFixed(6) }}, {{ form.latitude.toFixed(6) }}</code>
                <p class="text-[var(--el-text-color-secondary)] mt-2 max-w-[200px]">{{ form.address || '请在地图上点击或搜索' }}</p>
              </div>
            </div>
            <template #footer>
              <div class="flex justify-end gap-3 mt-4">
                <el-button @click="showMapPicker = false">取消</el-button>
                <el-button type="primary" @click="showMapPicker = false" class="confirm-btn">确认该位置</el-button>
              </div>
            </template>
          </el-dialog>
        </template>

        <el-form-item prop="role" v-if="!isRegister">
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
            @click="handleSubmit"
          >
            {{ loading ? (isRegister ? '注册中...' : '认证中...') : (isRegister ? '立即注册' : '安全登录') }}
          </el-button>
        </div>

        <div class="mt-4 text-center">
          <el-button link type="primary" @click="toggleMode">
            {{ isRegister ? '已有账号？返回登录' : '没有账号？申请加入' }}
          </el-button>
        </div>
      </el-form>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted, watch } from 'vue'
import { useRouter } from 'vue-router'
import { User, Lock, Avatar, Phone, Location, House, MapLocation, Search, Sunny, Moon } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import type { FormInstance } from 'element-plus'
import { useUserStore } from '@/store/user'
import { login, register } from '@/api/auth'
import AMapLoader from '@amap/amap-jsapi-loader'

const router = useRouter()
const userStore = useUserStore()

const isLight = ref(!document.documentElement.classList.contains('dark'))
const toggleTheme = () => {
  isLight.value = !isLight.value
  if (isLight.value) {
    document.documentElement.classList.remove('dark')
  } else {
    document.documentElement.classList.add('dark')
  }
}

onMounted(() => {
  // Respect existing theme or default to dark
  isLight.value = !document.documentElement.classList.contains('dark')
})

watch(isLight, (val) => {
  const style = val ? 'amap://styles/normal' : 'amap://styles/darkblue'
  if (pickerMap) pickerMap.setMapStyle(style)
})

const getMapStyle = () => isLight.value ? 'amap://styles/normal' : 'amap://styles/darkblue'
const formRef = ref<FormInstance>()
const loading = ref(false)
const isRegister = ref(false)
const showMapPicker = ref(false)
const mapKeyword = ref('')

let pickerMap: any = null
let geocoder: any = null
let activeMarker: any = null

const form = reactive({
  username: '',
  password: '',
  confirmPassword: '',
  role: 'COMMANDER',
  realName: '',
  phone: '',
  communityName: '',
  address: '',
  longitude: 121.4737,
  latitude: 31.2304
})

const validateConfirmPassword = (_rule: any, value: string, callback: any) => {
  if (isRegister.value && value !== form.password) {
    callback(new Error('两次输入密码不一致'))
  } else {
    callback()
  }
}

const rules = reactive<any>({
  username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }],
  confirmPassword: [
    { required: true, message: '请再次输入密码', trigger: 'blur' },
    { validator: validateConfirmPassword, trigger: 'blur' }
  ],
  realName: [{ required: true, message: '请输入真实姓名', trigger: 'blur' }],
  phone: [{ required: true, message: '请输入手机号', trigger: 'blur' }],
  communityName: [{ required: true, message: '请输入所属社区', trigger: 'blur' }],
  address: [{ required: true, message: '请输入详细地址', trigger: 'blur' }],
  longitude: [{ required: true, message: '请输入经度', trigger: 'blur' }],
  latitude: [{ required: true, message: '请输入纬度', trigger: 'blur' }]
})

const toggleMode = () => {
  isRegister.value = !isRegister.value
  formRef.value?.resetFields()
}

const handleDialogClose = () => {
  if (pickerMap) {
    pickerMap.destroy()
    pickerMap = null
  }
  activeMarker = null
}

const initPickerMap = async () => {
  // Always recreate because destroy-on-close removes the DOM node
  if (pickerMap) {
    pickerMap.destroy()
    pickerMap = null
  }

  try {
    if (import.meta.env.VITE_AMAP_SECURITY_CODE) {
      (window as any)._AMapSecurityConfig = {
        securityJsCode: import.meta.env.VITE_AMAP_SECURITY_CODE,
      }
    }

    const AMap = await AMapLoader.load({
      key: import.meta.env.VITE_AMAP_KEY || '',
      version: '2.0',
      plugins: ['AMap.Geocoder', 'AMap.AutoComplete', 'AMap.PlaceSearch']
    })

    pickerMap = new AMap.Map("picker-map-container", {
      zoom: 14,
      center: [form.longitude, form.latitude],
      mapStyle: getMapStyle()
    })

    geocoder = new AMap.Geocoder()
    const placeSearch = new AMap.PlaceSearch({
        map: pickerMap
    })

    // Key click listener
    pickerMap.on('click', (e: any) => {
      const { lng, lat } = e.lnglat
      updateLocation(lng, lat)
    })

    // Autocomplete setup - using inner input
    const auto = new AMap.AutoComplete({
      input: document.querySelector('#map-keyword-input input') as HTMLInputElement || 'map-keyword-input'
    })

    auto.on('select', (e: any) => {
      if (e.poi && e.poi.location) {
        const { lng, lat } = e.poi.location
        pickerMap.setCenter([lng, lat])
        pickerMap.setZoom(17)
        updateLocation(lng, lat)
      } else {
          // If no location, search for the text
          placeSearch.search(e.poi.name)
      }
    })
    
    // Also handle PlaceSearch select
    placeSearch.on('markerClick', (e: any) => {
        const { lng, lat } = e.data.location
        updateLocation(lng, lat)
    })

    // Initial marker if values exist
    if (form.longitude && form.latitude) {
      updateLocation(form.longitude, form.latitude, false)
    }

  } catch (err) {
    console.error('Map loading failed:', err)
  }
}

const updateLocation = (lng: number, lat: number, updateAddress = true) => {
  form.longitude = lng
  form.latitude = lat

  if (!activeMarker) {
    activeMarker = new (window as any).AMap.Marker({
      position: [lng, lat],
      map: pickerMap
    })
  } else {
    activeMarker.setPosition([lng, lat])
  }

  if (updateAddress) {
    geocoder.getAddress([lng, lat], (status: string, result: any) => {
      if (status === 'complete' && result.regeocode) {
        form.address = result.regeocode.formattedAddress
        // Also try to guess community name if empty
        if (!form.communityName) {
          form.communityName = result.regeocode.addressComponent.neighborhood || 
                             result.regeocode.addressComponent.building || 
                             result.regeocode.addressComponent.township
        }
      }
    })
  }
}

const handleSubmit = async () => {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (valid) {
      loading.value = true
      try {
        if (isRegister.value) {
          // Prepare data matching RegisterDTO
          const regData = {
            username: form.username,
            password: form.password,
            realName: form.realName,
            phone: form.phone,
            communityName: form.communityName,
            address: form.address,
            longitude: form.longitude,
            latitude: form.latitude
          }
          await register(regData)
          ElMessage({
            message: '申请已提交！您的信息进入审核队列，请等待管理员通过后登录。',
            type: 'success',
            duration: 5000
          })
          // Save location now so it's ready for login
          userStore.setLocation(form.longitude, form.latitude)
          isRegister.value = false
        } else {
          const res: any = await login({
            username: form.username,
            password: form.password,
            role: form.role
          })
          // Store token, role and userId
          userStore.setToken(res?.token)
          const role = res?.role || form.role
          userStore.setRole(role)
          userStore.setUserId(res?.userId || 0)
          
          // Store coordinates if returned by backend (crucial for map centering)
          if (res?.longitude && res?.latitude) {
            userStore.setLocation(res.longitude, res.latitude)
          }
          
          ElMessage.success('登录成功')
          
          // Redirect based on role
          if (role === 'ADMIN') {
            router.push('/admin')
          } else {
            router.push('/commander')
          }
        }
      } catch (error: any) {
        console.error('业务操作失败:', error)
        // Global request interceptor handles ElMessage, component logic can handle focus/state here
        if (error.message?.includes('用户名已存在')) {
          // Keep isRegister true so user can fix the username
          // Optional: formRef.value?.scrollToField('username')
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
  background: var(--glass-bg-deep);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid var(--el-border-color-light);
  border-radius: 28px;
  padding: 48px;
  box-shadow: var(--el-box-shadow-dark);
  color: var(--el-text-color-primary);
}

.glass-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 30px 60px -12px rgba(0, 0, 0, 0.6);
  border: 1px solid rgba(255, 255, 255, 0.15);
}

:deep(.premium-input .el-input__wrapper),
:deep(.premium-input-number .el-input__wrapper) {
  background: var(--el-fill-color-blank) !important;
  box-shadow: 0 0 0 1px var(--el-border-color-light) inset !important;
  border-radius: 12px;
}

:deep(.premium-input .el-input__wrapper.is-focus),
:deep(.premium-input-number .el-input__wrapper.is-focus) {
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
  background: var(--el-fill-color-blank);
  border-color: var(--el-border-color-light);
  color: var(--el-text-color-primary);
}

.map-picker-btn {
  background: linear-gradient(135deg, #3b82f6, #6366f1) !important;
  border: none !important;
  border-radius: 12px !important;
}

:deep(.premium-dialog) {
  background: var(--el-bg-color) !important;
  border: 1px solid var(--el-border-color-light);
  border-radius: 24px;
  overflow: hidden;
  max-width: 900px !important;
  box-shadow: 0 0 100px rgba(0, 0, 0, 0.8) !important;
}

:deep(.premium-dialog .el-dialog__header) {
  margin-right: 0;
  padding: 20px 25px 0;
}

:deep(.premium-dialog .el-dialog__title) {
  color: var(--el-text-color-primary) !important;
  font-weight: 700;
  font-size: 1.25rem;
}

:deep(.premium-dialog .el-dialog__body) {
  padding: 20px;
}

:deep(.premium-dialog .el-dialog__footer) {
  padding: 0 25px 25px;
}

.search-overlay-input {
  box-shadow: 0 10px 30px rgba(0, 0, 0, 0.5);
  border-radius: 12px;
}

.confirm-btn {
  background: linear-gradient(135deg, #10b981, #059669) !important;
  border: none !important;
  font-weight: bold;
}

/* Force AMap autocomplete results to be visible and themed correctly */
:global(.amap-sug-result) {
  z-index: 9999 !important;
  visibility: visible !important;
  background-color: var(--el-bg-color) !important;
  border: 1px solid var(--el-border-color-light) !important;
  border-radius: 12px !important;
  box-shadow: var(--el-box-shadow-light) !important;
  padding: 8px 0 !important;
}

:global(.auto-item) {
  padding: 10px 15px !important;
  background-color: transparent !important;
  color: var(--el-text-color-primary) !important;
  font-size: 14px !important;
  cursor: pointer !important;
}

:global(.auto-item:hover) {
  background-color: rgba(59, 130, 246, 0.2) !important;
}

:global(.auto-item-span) {
  color: #94a3b8 !important; /* Secondary text like city name */
}

:deep(.custom-timeline .el-timeline-item__tail) {
  border: 1px solid rgba(255, 255, 255, 0.1) !important;
  border-radius: 12px !important;
  box-shadow: 0 10px 25px rgba(0, 0, 0, 0.5) !important;
  padding: 8px 0 !important;
}
</style>
