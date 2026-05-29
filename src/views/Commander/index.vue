<template>
  <div class="commander-layout p-4 sm:p-6 md:p-8 min-h-screen bg-[var(--el-bg-color-page)] text-[var(--el-text-color-primary)]">
    <!-- Header -->
    <header class="flex justify-between items-center mb-8 bg-[var(--glass-bg)] backdrop-blur-md p-4 rounded-2xl border border-[var(--el-border-color-light)] shadow-sm z-20 relative">
      <div class="flex items-center gap-3">
        <el-avatar :icon="UserFilled" size="large" class="bg-gradient-to-r from-blue-500 to-indigo-500 shadow-inner" />
        <div>
          <h2 class="text-xl font-bold text-[var(--el-text-color-primary)]">欢迎您，团长</h2>
          <p class="text-xs text-indigo-600 dark:text-indigo-300/70 font-mono tracking-widest uppercase">Commander Management Portal</p>
        </div>
      </div>
      <div class="flex items-center gap-4">
        <div class="hidden md:flex flex-col items-end mr-2">
          <span class="text-xs text-gray-400">系统状态</span>
          <span class="text-xs text-green-400 flex items-center gap-1">
            <span class="w-1.5 h-1.5 rounded-full bg-green-400 animate-pulse"></span> 实时同步中
          </span>
        </div>
        <el-button @click="toggleTheme" plain circle class="text-[var(--el-text-color-primary)]">
          <el-icon v-if="isLight"><Moon /></el-icon>
          <el-icon v-else><Sunny /></el-icon>
        </el-button>
        <el-button @click="logout" type="danger" plain circle :icon="SwitchButton" class="hover:rotate-90 transition-transform duration-500" />
      </div>
    </header>

    <div class="grid grid-cols-1 xl:grid-cols-3 gap-8 relative z-10">
      <!-- Left: Order Submission Form -->
      <section class="glass-section rounded-3xl p-6 flex flex-col h-[calc(100vh-250px)]">
        <h3 class="text-xl font-bold mb-6 flex items-center gap-3 text-blue-400">
          <div class="p-2 bg-blue-400/10 rounded-lg"><Position class="w-5 h-5" /></div>
          需求上报中心
        </h3>
        
        <OrderSubmit 
          :longitude="form.longitude" 
          :latitude="form.latitude" 
          :address="form.address"
          @open-map-picker="showOrderMapPicker = true"
          @submit-success="fetchHistory"
        />
      </section>

      <!-- Center: Delivery Real-time Map Tracking (New Feature) -->
      <section class="xl:col-span-1 glass-section rounded-3xl p-6 relative flex flex-col h-[calc(100vh-250px)]">
        <div class="flex justify-between items-center mb-6">
          <h3 class="text-xl font-bold flex items-center gap-3 text-indigo-400">
            <div class="p-2 bg-indigo-400/10 rounded-lg"><MapLocation class="w-5 h-5" /></div>
            实时路径追踪
          </h3>
          <el-tag v-if="activeTask" type="primary" effect="dark" class="animate-pulse">
            {{ getStatusText(activeTask.status) }}
          </el-tag>
        </div>

        <!-- Map Container -->
        <div class="flex-1 rounded-2xl overflow-hidden border border-[var(--el-border-color-light)] relative bg-[var(--el-bg-color)]">
          <div id="commander-map" class="w-full h-full"></div>
          
          <!-- Map Overlay info -->
          <div v-if="activeTask && activeTask.status === 2" class="absolute bottom-4 left-4 right-4 bg-[var(--glass-bg-deep)] backdrop-blur p-3 rounded-xl border border-[var(--el-border-color-light)] flex items-center justify-between shadow-lg">
            <div>
              <p class="text-[10px] text-gray-400 uppercase tracking-tighter">最晚送达时间</p>
              <p class="text-sm font-bold text-indigo-300">{{ extractTime(activeTask.windowEndTime) }}</p>
            </div>
            <div class="text-right">
              <p class="text-[10px] text-gray-400 uppercase tracking-tighter">订单编号</p>
              <p class="text-sm font-bold text-indigo-300">#{{ activeTask.orderId }}</p>
            </div>
          </div>
          
          <div v-if="!activeTask" class="absolute inset-0 flex items-center justify-center bg-[var(--glass-bg)] backdrop-blur-sm z-10">
            <div class="text-center p-6">
              <el-icon class="text-4xl text-gray-500 mb-2"><Van /></el-icon>
              <p class="text-gray-400 text-sm">暂无进行中的配送任务</p>
            </div>
          </div>
        </div>
      </section>

      <!-- Right: History & Tracking -->
      <section class="glass-section rounded-3xl p-6 flex flex-col h-[calc(100vh-250px)]">
        <div class="flex justify-between items-center mb-6">
          <h3 class="text-xl font-bold flex items-center gap-3 text-purple-400">
            <div class="p-2 bg-purple-400/10 rounded-lg"><VideoCamera class="w-5 h-5" /></div>
            近期履约流水
          </h3>
          <el-button link type="primary" class="text-purple-400 hover:text-purple-300" @click="showAllHistory = true">
            查看全部历史
          </el-button>
        </div>

        <div class="flex-1 overflow-y-auto custom-scrollbar pr-2">
          <div v-if="history.length === 0" class="text-center py-20 text-gray-500">
            <el-empty description="暂无历史记录" :image-size="80" />
          </div>
          
          <el-timeline class="custom-timeline">
            <el-timeline-item
              v-for="(task, index) in history.slice(0, 6)"
              :key="index"
              :type="getStatusType(task.status)"
              :hollow="task.status !== 3"
              placement="top"
            >
              <div class="bg-[var(--glass-bg)] p-4 rounded-xl border border-[var(--el-border-color-light)] transition-all group shadow-sm">
                <div class="flex justify-between items-center mb-3">
                  <span class="text-xs font-mono text-indigo-300">#{{ task.orderId }}</span>
                  <el-tag :type="getStatusType(task.status)" effect="plain" size="small" round>
                    {{ getStatusText(task.status) }}
                  </el-tag>
                </div>
                <div class="flex items-center gap-2 text-xs text-gray-400 mb-1">
                  <el-icon><Clock /></el-icon> {{ extractTime(task.windowStartTime) }} ~ {{ extractTime(task.windowEndTime) }}
                </div>
                <div class="flex justify-between items-center mt-3">
                  <span class="text-xs font-bold text-gray-700 dark:text-gray-200">载荷: {{ task.demandWeight }}kg</span>
                </div>
              </div>
            </el-timeline-item>
          </el-timeline>
        </div>
      </section>
    </div>

    <!-- Order Location Picker Dialog -->
    <el-dialog
      v-model="showOrderMapPicker"
      title="确认报单配送位置"
      width="800px"
      class="premium-dialog"
      destroy-on-close
      @opened="initOrderPickerMap"
      @closed="handleOrderDialogClose"
    >
      <div class="relative h-[450px] w-full rounded-xl overflow-hidden border border-white/10">
        <div id="order-picker-map" class="w-full h-full"></div>
        <div class="absolute top-4 left-4 right-4 z-10">
          <el-input
            id="order-map-keyword"
            v-model="orderMapKeyword"
            placeholder="搜索附近标志物或精确地址..."
            size="large"
            class="search-overlay-input"
            clearable
          >
            <template #prefix>
              <el-icon><Search /></el-icon>
            </template>
          </el-input>
        </div>
        <div class="absolute bottom-4 left-4 z-10 bg-[var(--glass-bg-deep)] backdrop-blur p-4 rounded-xl border border-[var(--el-border-color-light)] text-xs shadow-lg">
          <p class="text-blue-500 dark:text-blue-400 mb-1 font-bold">报单位置确认：</p>
          <p class="text-[var(--el-text-color-primary)] mb-2">{{ form.address || '请点击地图确认位置' }}</p>
          <code class="text-gray-400">{{ form.longitude ? form.longitude.toFixed(6) : '--' }}, {{ form.latitude ? form.latitude.toFixed(6) : '--' }}</code>
        </div>
      </div>
      <template #footer>
        <div class="flex justify-end gap-3">
          <el-button @click="showOrderMapPicker = false">取消</el-button>
          <el-button type="primary" @click="showOrderMapPicker = false" class="confirm-btn">确认该位置</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- Full History View Dialog -->
    <el-dialog
      v-model="showAllHistory"
      title="全部历史订单记录"
      width="800px"
      class="premium-dialog"
      append-to-body
    >
      <div class="h-[450px] flex flex-col">
        <el-table :data="history" style="width: 100%" class="flex-1" height="100%">
          <el-table-column prop="orderNo" label="订单号" width="220" />
          <el-table-column prop="demandWeight" label="货物(重/体)" width="120" />
          <el-table-column label="期望时间窗" min-width="180">
            <template #default="scope">
              <span class="text-xs">{{ extractTime(scope.row.windowStartTime) }} - {{ extractTime(scope.row.windowEndTime) }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="status" label="状态" width="100" fixed="right">
            <template #default="scope">
              <el-tag :type="getStatusType(scope.row.status)" effect="dark" size="small">
                {{ getStatusText(scope.row.status) }}
              </el-tag>
            </template>
          </el-table-column>
        </el-table>
        <div class="flex justify-end pt-4 pb-2">
          <el-pagination
            v-model:current-page="historyQuery.page"
            v-model:page-size="historyQuery.size"
            :page-sizes="[10, 20, 50]"
            layout="prev, pager, next"
            :total="historyTotal"
            @current-change="fetchHistory"
            @size-change="fetchHistory"
          />
        </div>
      </div>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted, computed, watch } from 'vue'
import { useRouter } from 'vue-router'
import { UserFilled, SwitchButton, Position, Upload, VideoCamera, Clock, MapLocation, Van, Sunny, Moon } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { useUserStore } from '@/store/user'
import { submitOrder, getOrderPage } from '@/api/commander'
import OrderSubmit from './OrderSubmit.vue'
import AMapLoader from '@amap/amap-jsapi-loader'

const userStore = useUserStore()
const router = useRouter()
const submitting = ref(false)
const history = ref<any[]>([])

const showAllHistory = ref(false)
const historyTotal = ref(0)
const historyQuery = reactive({ page: 1, size: 10 })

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
  // Respect current theme state
  isLight.value = !document.documentElement.classList.contains('dark')
  fetchHistory()
  initMap()
})

// Map related
let mainMap: any = null
let AMapInstance: any = null // Store AMap instance globally for reuse
const markers: any[] = []

// Order Picker related
const showOrderMapPicker = ref(false)
const orderMapKeyword = ref('')
let orderPickerMap: any = null
let orderGeocoder: any = null
let orderActiveMarker: any = null

const form = reactive({
  demandWeight: 0,
  windowStartTime: '',
  windowEndTime: '',
  remark: '',
  address: '',
  longitude: 121.4737,
  latitude: 31.2304
})

// Find the most relevant active task (delivering > planning)
const activeTask = computed(() => {
  if (history.value.length === 0) return null
  return history.value.find(t => t.status === 2) || history.value.find(t => t.status < 3) || history.value[0]
})

const extractTime = (dt: string) => dt ? dt.split(' ')[1]?.substring(0, 5) : '--:--'

const initAMapLoader = async () => {
  if (AMapInstance) return AMapInstance; // Return existing instance if already loaded

  try {
    // Check for security code
    if (import.meta.env.VITE_AMAP_SECURITY_CODE) {
      (window as any)._AMapSecurityConfig = {
        securityJsCode: import.meta.env.VITE_AMAP_SECURITY_CODE,
      }
    }

    AMapInstance = await AMapLoader.load({
      key: import.meta.env.VITE_AMAP_KEY || '',
      version: '2.0',
      plugins: ['AMap.Marker', 'AMap.Geocoder', 'AMap.AutoComplete', 'AMap.PlaceSearch']
    })
    return AMapInstance
  } catch (err) {
    console.error("AMapLoader failed to load", err)
    throw err
  }
}

const initMap = async () => {
  try {
    const AMap = await initAMapLoader()

    mainMap = new AMap.Map("commander-map", {
      zoom: 14,
      center: [userStore.longitude, userStore.latitude],
      mapStyle: getMapStyle()
    })

    updateMapMarkers()
  } catch (err) {
    console.warn("Commander Map load failed", err)
  }
}

const handleOrderDialogClose = () => {
  if (orderPickerMap) {
    orderPickerMap.destroy()
    orderPickerMap = null
  }
  orderActiveMarker = null
}

const initOrderPickerMap = async () => {
  if (orderPickerMap) {
    orderPickerMap.destroy()
    orderPickerMap = null
  }

  try {
    const AMap = await initAMapLoader()
    
    orderPickerMap = new AMap.Map("order-picker-map", {
      zoom: 15,
      center: [userStore.longitude, userStore.latitude],
      mapStyle: getMapStyle()
    })

    orderGeocoder = new AMap.Geocoder()
    const placeSearch = new AMap.PlaceSearch({
      map: orderPickerMap
    })

    orderPickerMap.on('click', (e: any) => {
      updateOrderLocation(e.lnglat.lng, e.lnglat.lat)
    })

    // Autocomplete setup - using inner input
    const auto = new AMap.AutoComplete({
      input: document.querySelector('#order-map-keyword input') as HTMLInputElement || 'order-map-keyword'
    })

    auto.on('select', (e: any) => {
      if (e.poi && e.poi.location) {
        orderPickerMap.setCenter(e.poi.location)
        orderPickerMap.setZoom(17)
        updateOrderLocation(e.poi.location.lng, e.poi.location.lat)
      } else {
        placeSearch.search(e.poi.name)
      }
    })
    
    placeSearch.on('markerClick', (e: any) => {
      const { lng, lat } = e.data.location
      updateOrderLocation(lng, lat)
    })

    if (form.longitude) {
      updateOrderLocation(form.longitude, form.latitude, false)
    }
  } catch (err) {
    console.error('Order picker map failed', err)
  }
}

const updateOrderLocation = (lng: number, lat: number, updateAddr = true) => {
  form.longitude = lng
  form.latitude = lat

  if (!orderActiveMarker) {
    orderActiveMarker = new AMapInstance.Marker({
      position: [lng, lat],
      map: orderPickerMap
    })
  } else {
    orderActiveMarker.setPosition([lng, lat])
  }

  if (updateAddr) {
    orderGeocoder.getAddress([lng, lat], (status: string, result: any) => {
      if (status === 'complete' && result.regeocode) {
        form.address = result.regeocode.formattedAddress
      }
    })
  }
}

const updateMapMarkers = () => {
  if (!mainMap || !AMapInstance) return
  
  // Clear old markers
  markers.forEach(m => mainMap.remove(m))
  markers.length = 0

  // 1. Add Resident/Commander Location
  const commanderMarker = new AMapInstance.Marker({
    position: [userStore.longitude, userStore.latitude],
    title: '我的社区',
    content: `
      <div class="marker-pulse">
        <div class="inner-dot"></div>
      </div>
    `,
    offset: new AMapInstance.Pixel(-12, -12)
  })
  mainMap.add(commanderMarker)
  markers.push(commanderMarker)

  // 2. If delivering, show delivery status marker at the commander's own location
  // (Real truck GPS tracking is beyond current backend scope, so we show the destination)
  if (activeTask.value?.status === 2) {
    // Use the commander's own location as the delivery destination
    const truckMarker = new AMapInstance.Marker({
      position: [userStore.longitude, userStore.latitude],
      content: `
        <div class="bg-indigo-500 p-2 rounded-full border-2 border-white shadow-lg shadow-indigo-500/50 animate-bounce">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="1" y="3" width="15" height="13"></rect><polygon points="16 8 20 8 23 11 23 16 16 16 16 8"></polygon><circle cx="5.5" cy="18.5" r="2.5"></circle><circle cx="18.5" cy="18.5" r="2.5"></circle></svg>
        </div>
      `,
      offset: new AMapInstance.Pixel(-10, -10)
    })
    mainMap.add(truckMarker)
    markers.push(truckMarker)
    
    // Zoom out to fit markers
    mainMap.setFitView()
  }
}

const fetchHistory = async () => {
  try {
    // request.ts 拦截器已解包 Result.data，res 是分页对象 { records, total, ... }
    const res: any = await getOrderPage(historyQuery)
    history.value = res?.records || []
    historyTotal.value = res?.total || 0
    updateMapMarkers()
  } catch (error) {
    console.error('获取历史记录失败:', error)
    ElMessage.error('获取历史记录失败')
  }
}

const handleSubmit = async () => {
  if (!form.demandWeight || !form.windowStartTime || !form.windowEndTime) {
    ElMessage.warning('请补全需求信息')
    return
  }
  
  submitting.value = true
  try {
    await submitOrder({ ...form })
    ElMessage.success('需求上报成功，正在同步至调度引擎')
    fetchHistory()
  } catch (err) {
    console.error('提交失败:', err)
  } finally {
    submitting.value = false
  }
}

const getStatusText = (status: number) => {
  const map: any = { 0: '待规划', 1: '规划中', 2: '配送中', 3: '已送达' }
  return map[status] || '处理中'
}

const getStatusType = (status: number) => {
  const map: any = { 0: 'info', 1: 'warning', 2: 'primary', 3: 'success' }
  return map[status] || 'info'
}

const logout = () => {
  userStore.logout()
  router.push('/login')
}

// Map Style Helper
const getMapStyle = () => isLight.value ? 'amap://styles/normal' : 'amap://styles/darkblue'

watch(isLight, (val) => {
  const style = val ? 'amap://styles/normal' : 'amap://styles/darkblue'
  if (mainMap) mainMap.setMapStyle(style)
  if (orderPickerMap) orderPickerMap.setMapStyle(style)
})
</script>

<style scoped>
.glass-section {
  background: rgba(30, 41, 59, 0.4);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.08);
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.2);
}

.custom-scrollbar::-webkit-scrollbar {
  width: 4px;
}
.custom-scrollbar::-webkit-scrollbar-thumb {
  background: rgba(99, 102, 241, 0.3);
  border-radius: 10px;
}

:deep(.el-form-item__label) {
  color: #94a3b8 !important;
  font-size: 13px;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.05em;
}

:deep(.premium-input .el-input__wrapper),
:deep(.premium-select .el-input__wrapper),
:deep(.premium-picker .el-input__wrapper),
:deep(.premium-textarea .el-textarea__inner),
:deep(.premium-input-number .el-input__wrapper) {
  background: var(--el-fill-color-blank) !important;
  box-shadow: 0 0 0 1px var(--el-border-color-light) inset !important;
  border-radius: 12px;
  color: var(--el-text-color-primary);
}

.submit-btn {
  background: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%);
  border: none;
  font-weight: 700;
  font-size: 16px;
  box-shadow: 0 10px 15px -3px rgba(79, 70, 229, 0.3);
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

.submit-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 20px 25px -5px rgba(79, 70, 229, 0.4);
}

.map-picker-btn {
  background: linear-gradient(135deg, #3b82f6, #6366f1) !important;
  border: none !important;
  border-radius: 12px !important;
}

:deep(.premium-dialog) {
  background: var(--el-bg-color) !important;
  border: 1px solid var(--el-border-color-light);
  border-radius: 20px;
}

:deep(.premium-dialog .el-dialog__header),
:deep(.premium-dialog .el-dialog__title) {
  color: var(--el-text-color-primary) !important;
}

.search-overlay-input :deep(.el-input__wrapper) {
  background: var(--el-fill-color-blank) !important;
  backdrop-filter: blur(10px);
  border: 1px solid var(--el-border-color-light);
  box-shadow: var(--el-box-shadow-light) !important;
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
  color: var(--el-text-color-primary) !important;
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
  color: #94a3b8 !important;
}

:deep(.custom-timeline .el-timeline-item__tail) {
  border-left-color: rgba(99, 102, 241, 0.2);
}

/* Custom Map Marker Styling */
:deep(.marker-pulse) {
  width: 24px;
  height: 24px;
  background: rgba(59, 130, 246, 0.4);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 0 0 0 rgba(59, 130, 246, 0.7);
  animation: pulse 2s infinite;
}

:deep(.inner-dot) {
  width: 8px;
  height: 8px;
  background: white;
  border-radius: 50%;
}

@keyframes pulse {
  0% { transform: scale(0.95); shadow: 0 0 0 0 rgba(59, 130, 246, 0.7); }
  70% { transform: scale(1); shadow: 0 0 0 10px rgba(59, 130, 246, 0); }
  100% { transform: scale(0.95); shadow: 0 0 0 0 rgba(59, 130, 246, 0); }
}
</style>

