<template>
  <div class="admin-dashboard text-[var(--el-text-color-primary)] overflow-hidden bg-[var(--el-bg-color-page)] h-screen w-screen relative font-sans flex flex-col">
    <!-- Navbar -->
    <header class="h-16 border-b border-[var(--el-border-color-light)] bg-[var(--glass-bg)] backdrop-blur flex items-center justify-between px-6 z-20 shadow-sm">
      <div class="flex items-center gap-3">
        <div class="h-8 w-8 rounded-lg bg-gradient-to-br from-indigo-500 to-purple-600 flex items-center justify-center font-bold">DRL</div>
        <h1 class="text-xl font-bold tracking-wider text-indigo-600 dark:text-indigo-400">
          智能调度中心
        </h1>
      </div>
      <div class="flex items-center gap-4">
        <el-tag type="success" effect="dark" class="animate-pulse mr-2">系统运行中</el-tag>
        
        <el-icon v-if="isLight" @click="toggleTheme" class="cursor-pointer text-xl hover:text-indigo-400 transition-colors"><Moon /></el-icon>
        <el-icon v-else @click="toggleTheme" class="cursor-pointer text-xl hover:text-indigo-400 transition-colors text-orange-400"><Sunny /></el-icon>

        <el-button @click="logout" type="danger" link class="ml-2">
          <el-icon class="mr-1"><SwitchButton /></el-icon> 退出登录
        </el-button>
      </div>
    </header>

    <div class="flex flex-1 relative overflow-hidden h-full z-10">
      <!-- Left Sidebar Navigation -->
      <nav class="w-20 bg-[var(--el-bg-color)] border-r border-[var(--el-border-color-light)] flex flex-col items-center py-6 gap-8 z-30 shadow-sm">
        <div 
          class="nav-item" 
          :class="{ active: currentView === 'dispatch' }"
          @click="currentView = 'dispatch'"
        >
          <el-tooltip content="智能调度" placement="right">
            <el-icon :size="24"><Cpu /></el-icon>
          </el-tooltip>
        </div>
        <div 
          class="nav-item" 
          :class="{ active: currentView === 'audit' }"
          @click="currentView = 'audit'"
        >
          <el-tooltip content="团长审核" placement="right">
            <el-icon :size="24"><Checked /></el-icon>
          </el-tooltip>
        </div>
        <div 
          class="nav-item" 
          :class="{ active: currentView === 'vehicle' }"
          @click="currentView = 'vehicle'"
        >
          <el-tooltip content="运力管理" placement="right">
            <el-icon :size="24"><Van /></el-icon>
          </el-tooltip>
        </div>
        <div 
          class="nav-item" 
          :class="{ active: currentView === 'order' }"
          @click="currentView = 'order'"
        >
          <el-tooltip content="历史订单" placement="right">
            <el-icon :size="24"><Tickets /></el-icon>
          </el-tooltip>
        </div>
        
        <div 
          class="nav-item" 
          :class="{ active: currentView === 'product' }"
          @click="currentView = 'product'"
        >
          <el-tooltip content="商品与SKU" placement="right">
            <el-icon :size="24"><Goods /></el-icon>
          </el-tooltip>
        </div>
        
        <div 
          class="nav-item" 
          :class="{ active: currentView === 'exception' }"
          @click="currentView = 'exception'"
        >
          <el-tooltip content="异常工单看板" placement="right">
            <el-icon :size="24"><Warning /></el-icon>
          </el-tooltip>
        </div>

        <div 
          class="nav-item" 
          :class="{ active: currentView === 'log' }"
          @click="currentView = 'log'"
        >
          <el-tooltip content="管理员审计日志" placement="right">
            <el-icon :size="24"><Document /></el-icon>
          </el-tooltip>
        </div>

        <div 
          class="nav-item depot-nav" 
          :class="{ 'editing-active': showDepotDialog }"
          @click="openDepotDialog"
        >
          <el-tooltip content="配置仓库/起点" placement="right">
            <el-icon :size="24"><Location /></el-icon>
          </el-tooltip>
        </div>
        
        <div 
          class="nav-item"
          @click="toggleTheme"
        >
          <el-tooltip content="明暗主题切换" placement="right">
            <el-icon :size="24">
              <Sunny v-if="!isLight" />
              <Moon v-else />
            </el-icon>
          </el-tooltip>
        </div>
        
        <!-- Super Admin Only: Register Admin -->
        <div 
          v-if="userStore.userId < 10"
          class="nav-item mt-auto text-yellow-500/80 hover:text-yellow-400"
          @click="showAdminReg = true"
        >
          <el-tooltip content="新增管理员" placement="right">
            <el-icon :size="24"><UserFilled /></el-icon>
          </el-tooltip>
        </div>
      </nav>

      <div class="flex-1 flex overflow-hidden relative">
        <!-- Dispatch View -->
        <template v-if="currentView === 'dispatch'">
          <!-- Left Panel: Pool & Vehicles -->
          <aside class="w-[360px] h-full flex flex-col bg-[#111827]/90 backdrop-blur-md border-r border-indigo-500/20 shadow-xl shadow-black/80 z-20">
        
        <!-- Vehicles List -->
        <div class="flex-1 overflow-y-auto p-4 custom-scrollbar">
          <h2 class="text-sm uppercase tracking-widest text-indigo-400 mb-4 font-semibold flex items-center gap-2">
            <el-icon><Van /></el-icon> 运力池状态
          </h2>
          <div v-for="v in vehicles" :key="v.id" class="p-3 mb-3 rounded-xl bg-[var(--glass-bg)] border border-[var(--el-border-color-light)] hover:border-indigo-400/30 transition-colors cursor-pointer" :class="{ 'ring-1 ring-indigo-500': selectedVehicles.includes(v.id) }" @click="toggleVehicle(v.id)">
            <div class="flex justify-between items-center mb-1">
              <span class="font-bold text-[var(--el-text-color-primary)]">{{ v.plateNo }} <span v-if="v.driverName" class="text-xs text-[var(--el-text-color-secondary)] font-normal ml-1">({{ v.driverName }})</span></span>
              <el-tag size="small" type="primary" effect="dark">最大容量: {{ v.maxCapacity || 500 }}k</el-tag>
            </div>
            <div class="w-full bg-[var(--el-fill-color-dark)] dark:bg-gray-700/50 rounded-full h-1.5 mt-2 overflow-hidden">
              <div class="bg-indigo-500 h-1.5 rounded-full" style="width: 100%"></div>
            </div>
          </div>
          <el-empty v-if="!vehicles.length" :image-size="60" description="暂无可用车辆" />
        </div>

        <!-- Orders Pool -->
        <div class="flex-1 overflow-y-auto p-4 custom-scrollbar border-t border-[var(--el-border-color-light)]">
          <div class="flex justify-between items-center mb-4">
            <h2 class="text-sm uppercase tracking-widest text-purple-400 font-semibold flex items-center gap-2">
              <el-icon><Tickets /></el-icon> 待规划订单
            </h2>
            <el-tag size="small" type="info" effect="dark">共 {{ orders.length }} 项</el-tag>
          </div>
          
          <div v-for="o in orders" :key="o.orderId" class="p-3 mb-3 rounded-xl bg-[var(--glass-bg)] border border-[var(--el-border-color-light)] hover:border-purple-400/30 transition-colors relative shadow-sm">
            <h3 class="font-semibold text-[var(--el-text-color-primary)] text-sm mb-1">{{ o.address || o.communityName }}</h3>
            <p class="text-xs text-gray-400 flex items-center gap-1 mb-1">
              <el-icon><User /></el-icon> {{ o.commanderName }} - 需求: {{ o.demandWeight }}
            </p>
            <p class="text-[10px] text-purple-300">
              <el-icon><Clock /></el-icon> {{ o.windowStartTime?.split(' ')[1] }} ~ {{ o.windowEndTime?.split(' ')[1] }}
            </p>
          </div>
          <el-empty v-if="!orders.length" :image-size="60" description="暂无待规划订单" />
        </div>

        <!-- Dispatch Action -->
        <div class="p-6 bg-[var(--el-bg-color)] border-t border-[var(--el-border-color-light)] flex flex-col items-center">
          <el-button 
            type="primary" 
            size="large" 
            class="w-full h-14 font-bold tracking-wider text-lg overflow-hidden relative"
            @click="handleTriggerAI"
            :loading="dispatching"
            :disabled="!vehicles.length || !orders.length"
          >
            <span class="relative z-10 flex items-center justify-center gap-2">
              <el-icon><Cpu /></el-icon> 一键 AI 智能排班
            </span>
          </el-button>
          <p class="text-xs text-gray-500 mt-3 text-center">深度强化学习(DRL)引擎将计算最优 VRP 路径</p>
        </div>
      </aside>

      <!-- Center Map Container -->
      <main class="flex-1 relative h-full z-0" id="map-container">
        <!-- Render Map Here -->

        <!-- Lottie Overlay (While computing) -->
        <div v-if="dispatching" class="absolute inset-0 bg-[var(--glass-bg-deep)] backdrop-blur-md z-30 flex flex-col items-center justify-center">
          <div id="lottie-container" class="w-64 h-64"></div>
          <h2 class="text-2xl font-bold text-indigo-300 tracking-widest mt-4 animate-pulse">DRL 引擎规划运算中...</h2>
          <p class="text-gray-400 mt-2">正在基于车辆载重与时间窗约束进行全局路径优化</p>
        </div>
      </main>

      <!-- Depot Setting Dialog (Redesigned Map Picker) -->
      <el-dialog
        v-model="showDepotDialog"
        title="地图定位"
        width="900px"
        class="location-picker-dialog"
        destroy-on-close
        @opened="initDialogMap"
        @closed="destroyDialogMap"
        append-to-body
      >
        <div class="relative w-full h-[500px] rounded-xl overflow-hidden border border-white/10 group">
          <!-- Search Bar Overlay -->
          <div class="absolute top-4 left-4 right-4 z-50">
            <el-input
              id="depot-search-input"
              v-model="searchKeyword"
              placeholder="搜索地点/社区/楼盘..."
              class="dialog-search-input shadow-2xl"
              clearable
            >
              <template #prefix><el-icon class="text-gray-400"><Search /></el-icon></template>
            </el-input>
          </div>

          <!-- Dialog Map Container -->
          <div id="dialog-map-container" class="w-full h-full"></div>

          <!-- Selection Info Overlay -->
          <div v-if="tempDepotSelection" class="absolute bottom-6 left-6 z-50 bg-[var(--glass-bg-deep)] backdrop-blur-md border border-[var(--var-el-border-color-light)] p-4 rounded-xl shadow-lg">
             <div class="text-[10px] text-gray-500 font-bold uppercase tracking-widest mb-1">已选坐标:</div>
             <div class="text-sm font-mono text-indigo-300 font-bold mb-2">
                {{ tempDepotSelection.lng.toFixed(6) }}, {{ tempDepotSelection.lat.toFixed(6) }}
             </div>
             <div class="text-xs text-gray-400 flex items-center gap-1">
               <el-icon><Location /></el-icon> {{ tempDepotSelection.name || '请选择或搜索中心点' }}
             </div>
             <div class="text-[10px] text-gray-500 mt-2 italic">请在地图上点击或搜索</div>
          </div>
          <div v-else class="absolute bottom-6 left-6 z-50 bg-white/80 dark:bg-[#0f172a]/80 p-3 rounded-lg border border-[var(--el-border-color-light)] text-[10px] text-gray-500">
             请在地图上点击或使用上方搜索框选取仓库中心点
          </div>
        </div>

        <template #footer>
          <div class="flex justify-end gap-3 pt-4 border-t border-white/5">
            <el-button @click="showDepotDialog = false" class="px-6 rounded-lg bg-gray-500/10 border-white/5 hover:bg-gray-500/20 text-gray-400">取消</el-button>
            <el-button 
              type="primary" 
              class="px-8 rounded-lg font-bold bg-[#10b981] border-none hover:bg-[#059669] shadow-lg shadow-green-900/30" 
              @click="confirmSearchDepot"
              :disabled="!tempDepotSelection"
              :loading="savingDepot"
            >
              确认该位置
            </el-button>
          </div>
        </template>
      </el-dialog>

      <!-- Right/Bottom Panel: Route Step Management (Drag & Drop) -->
      <transition name="slide">
        <aside v-if="activeRouteNodes.length > 0 && !dispatching" class="absolute right-0 top-0 bottom-0 w-[300px] bg-[#111827]/90 backdrop-blur-md border-l border-indigo-500/20 shadow-xl shadow-black/80 z-20 flex flex-col">
          <div class="p-4 border-b border-white/10 flex justify-between items-center">
            <h3 class="font-bold text-gray-200">路线人工微调</h3>
            <el-button size="small" type="primary" plain @click="saveAdjustment">保存调整</el-button>
          </div>
          
          <div class="flex-1 overflow-y-auto p-4 custom-scrollbar">
            <!-- Route nodes draggable list (data from backend dispatch result) -->
            <div
              v-for="(node, index) in activeRouteNodes"
              :key="node.recordId"
              draggable="true"
              @dragstart="onDragStart($event, index)"
              @dragenter.prevent
              @dragover.prevent
              @drop="onDrop($event, index)"
              class="bg-[#1e293b] p-3 rounded-lg mb-2 border border-white/10 cursor-move hover:border-indigo-400/50 shadow-md relative pl-10"
            >
              <div class="absolute left-3 top-1/2 -translate-y-1/2 text-gray-500">
                <el-icon><Grid /></el-icon>
              </div>
              <div class="flex justify-between items-center text-sm mb-1">
                <span class="font-bold text-white break-all">{{ node.address || node.communityName }}</span>
                <span class="bg-indigo-500/20 text-indigo-300 text-[10px] px-1.5 py-0.5 rounded flex-shrink-0">第 {{ index + 1 }} 站</span>
              </div>
              <div class="text-[11px] text-gray-400 flex justify-between">
                <span>预期到达(ETA): {{ extractTime(node.eta) }}</span>
                <span>订单: {{ node.orderId }}</span>
              </div>
            </div>
          </div>
        </aside>
        </transition>
        </template>

        <!-- Audit View -->
        <template v-else-if="currentView === 'audit'">
          <main class="flex-1 overflow-y-auto">
            <CommanderAudit />
          </main>
        </template>

        <!-- Vehicle Management View -->
        <template v-else-if="currentView === 'vehicle'">
          <main class="flex-1 overflow-hidden">
            <VehicleManagement />
          </main>
        </template>
        <!-- Order Management View -->
        <template v-else-if="currentView === 'order'">
          <main class="flex-1 overflow-hidden theme-transition w-full">
            <OrderManagement />
          </main>
        </template>
        <!-- Product List View -->
        <template v-else-if="currentView === 'product'">
          <main class="flex-1 overflow-hidden theme-transition w-full">
            <ProductList />
          </main>
        </template>
        <!-- Exception Board View -->
        <template v-else-if="currentView === 'exception'">
          <main class="flex-1 overflow-hidden theme-transition w-full">
            <ExceptionBoard />
          </main>
        </template>
        <!-- Audit Log View -->
        <template v-else-if="currentView === 'log'">
          <main class="flex-1 overflow-hidden theme-transition w-full">
            <AuditLog />
          </main>
        </template>
      </div>

      <!-- Admin Registration Dialog -->
      <el-dialog
        v-model="showAdminReg"
        title="新增系统管理员 (高权限操作)"
        width="450px"
        class="premium-dialog"
        append-to-body
      >
        <el-form :model="adminForm" label-position="top">
          <el-form-item label="用户名">
            <el-input v-model="adminForm.username" placeholder="请输入管理员账号" />
          </el-form-item>
          <el-form-item label="真实姓名">
            <el-input v-model="adminForm.realName" placeholder="如：系统管理员01" />
          </el-form-item>
          <el-form-item label="初始密码">
            <el-input v-model="adminForm.password" type="password" show-password placeholder="请输入安全密码" />
          </el-form-item>
        </el-form>
        <template #footer>
          <div class="flex justify-end gap-3">
            <el-button @click="showAdminReg = false">取消</el-button>
            <el-button type="primary" :loading="adminRegLoading" @click="handleAdminRegister">确认创建</el-button>
          </div>
        </template>
      </el-dialog>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted, onUnmounted, nextTick, watch } from 'vue'
import { SwitchButton, Tickets, Clock, User, Van, Cpu, Grid, Checked, UserFilled, Search, Sunny, Moon, Goods, Warning, Document } from '@element-plus/icons-vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { useUserStore } from '@/store/user'
import { getVehiclePage, getOrderPool, triggerAIDispatch, getDispatchPlan, adjustRoutePlan } from '@/api/admin'
import { registerAdmin, getDepot, updateDepot } from '@/api/admin'
import CommanderAudit from './CommanderAudit.vue'
import VehicleManagement from './VehicleManagement.vue'
import OrderManagement from './OrderManagement.vue'
import ProductList from './ProductList.vue'
import ExceptionBoard from './ExceptionBoard.vue'
import AuditLog from './AuditLog.vue'
import AMapLoader from '@amap/amap-jsapi-loader'
import { Location } from '@element-plus/icons-vue'
import lottie from 'lottie-web'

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
  // Respect current theme state, default to light if not explicitly dark
  isLight.value = !document.documentElement.classList.contains('dark')
})

const currentView = ref('dispatch')
watch(currentView, (newView) => {
  if (newView === 'dispatch') {
    nextTick(() => initMap())
  }
})
const showAdminReg = ref(false)
const adminRegLoading = ref(false)
const adminForm = reactive({
  username: '',
  password: '',
  realName: '',
  role: 'ADMIN'
})

const vehicles = ref<any[]>([])
const orders = ref<any[]>([])
const dispatching = ref(false)
const selectedVehicles = ref<number[]>([])

// Routing plan result
const routePlanResult = ref<any[]>([])
const activeRouteNodes = ref<any[]>([])
const currentRoutePlanId = ref<number | null>(null)

// Map instances
let mainMap: any = null
let AMapInstance: any = null
const markers: any[] = []
const orderMarkers = ref<any[]>([])
const polylines: any[] = []
let depotMarker: any = null

// Dialog Map instances
let dialogMap: any = null
let dialogMarker: any = null

// Depot State
const depotInfo = ref<any>({ name: '配送中心', lng: 121.4737, lat: 31.2304, address: '' })
const savingDepot = ref(false)
const showDepotDialog = ref(false)
const searchKeyword = ref('')
const tempDepotSelection = ref<any>(null)


const openDepotDialog = () => {
  showDepotDialog.value = true
  searchKeyword.value = ''
  tempDepotSelection.value = {
    lng: depotInfo.value.lng,
    lat: depotInfo.value.lat,
    name: depotInfo.value.name,
    address: depotInfo.value.address
  }
}

const initDialogMap = async () => {
  if (!AMapInstance) await initAMapLoader()
  
  await nextTick()
  const container = document.getElementById('dialog-map-container')
  if (!container) return

  dialogMap = new AMapInstance.Map('dialog-map-container', {
    zoom: 14,
    center: [tempDepotSelection.value.lng, tempDepotSelection.value.lat],
    mapStyle: isLight.value ? 'amap://styles/normal' : 'amap://styles/darkblue'
  })

  // 1. Initial Marker
  updateDialogMarker(tempDepotSelection.value.lng, tempDepotSelection.value.lat)

  // 2. Click to Pick
  dialogMap.on('click', (e: any) => {
    const lng = e.lnglat.getLng()
    const lat = e.lnglat.getLat()
    
    tempDepotSelection.value = {
      ...tempDepotSelection.value,
      lng,
      lat,
      name: '自定义位置'
    }
    updateDialogMarker(lng, lat)
    
    // Reverse Geocoding to get address (Optional but nice)
    const geocoder = new AMapInstance.Geocoder()
    geocoder.getAddress([lng, lat], (status: string, result: any) => {
      if (status === 'complete' && result.regeocode) {
        tempDepotSelection.value.address = result.regeocode.formattedAddress
        tempDepotSelection.value.name = result.regeocode.addressComponent.neighborhood || result.regeocode.addressComponent.street
      }
    })
  })

  // 3. Autocomplete Search
  const auto = new AMapInstance.Autocomplete({
    input: 'depot-search-input'
  })

  auto.on('select', (e: any) => {
    const { poi } = e
    if (poi && poi.location) {
      const lng = poi.location.lng
      const lat = poi.location.lat
      tempDepotSelection.value = {
        name: poi.name,
        address: poi.district + poi.address,
        lng,
        lat
      }
      dialogMap.setCenter([lng, lat])
      dialogMap.setZoom(16)
      updateDialogMarker(lng, lat)
    }
  })
}

const updateDialogMarker = (lng: number, lat: number) => {
  if (!dialogMap || !AMapInstance) return
  if (dialogMarker) dialogMap.remove(dialogMarker)

  dialogMarker = new AMapInstance.Marker({
    position: [lng, lat],
    content: `
      <div class="relative scale-125">
        <div class="bg-indigo-500 w-4 h-4 rounded-full border-2 border-white shadow-lg animate-pulse"></div>
        <div class="absolute top-0 left-1/2 -translate-x-1/2 -translate-y-full mb-2">
           <div class="bg-white/95 backdrop-blur text-[#4338ca] text-[11px] font-bold px-3 py-1.5 rounded-lg whitespace-nowrap shadow-[0_4px_12px_rgba(0,0,0,0.15)] border-2 border-[#4338ca] transform hover:scale-110 transition-transform">
             仓库选点
           </div>
        </div>
      </div>
    `,
    offset: new AMapInstance.Pixel(-8, -8)
  })
  dialogMap.add(dialogMarker)
}

const destroyDialogMap = () => {
  if (dialogMap) {
    dialogMap.destroy()
    dialogMap = null
  }
  dialogMarker = null
}

const confirmSearchDepot = async () => {
  if (!tempDepotSelection.value) return
  savingDepot.value = true
  try {
    const payload = {
      ...tempDepotSelection.value,
      id: 1 // Assume singleton depot for now
    }
    await updateDepot(payload)
    depotInfo.value = { ...depotInfo.value, ...payload }
    ElMessage.success('仓库位置更新成功')
    showDepotDialog.value = false
    renderDepotOnMap()
  } catch (err) {
    console.error('Update depot failed', err)
  } finally {
    savingDepot.value = false
  }
}

const colors = ['#8b5cf6', '#3b82f6', '#10b981', '#f59e0b', '#ef4444']

const toggleVehicle = (id: number) => {
  if (selectedVehicles.value.includes(id)) {
    selectedVehicles.value = selectedVehicles.value.filter(vId => vId !== id)
  } else {
    selectedVehicles.value.push(id)
  }
}

const extractTime = (datetime: string) => {
  if (!datetime) return ''
  return datetime.split(' ')[1] || datetime
}

const logout = () => {
  userStore.logout()
  router.push('/login')
}

const handleAdminRegister = async () => {
  if (!adminForm.username || !adminForm.password || !adminForm.realName) {
    ElMessage.warning('请填写完整信息')
    return
  }
  adminRegLoading.value = true
  try {
    await registerAdmin(adminForm)
    ElMessage.success('新管理员账号创建成功')
    showAdminReg.value = false
    adminForm.username = ''
    adminForm.password = ''
    adminForm.realName = ''
  } catch (err: any) {
    console.error('Admin registration failed', err)
  } finally {
    adminRegLoading.value = false
  }
}

const fetchData = async () => {
  try {
    const [vRes, oRes, dRes]: any = await Promise.all([
      getVehiclePage({ page: 1, size: 100, status: 1 }),
      getOrderPool(),
      getDepot()
    ])
    
    // request.ts 拦截器已将 Result.data 解包，直接按实际结构取用
    vehicles.value = vRes?.records || []
    orders.value = oRes || []
    if (dRes) {
      depotInfo.value = dRes
    }

    selectedVehicles.value = vehicles.value.map((v: any) => v.id)
    
    // Update map with depot and order pool
    await nextTick()
    renderDepotOnMap()
    drawOrderPoolMarkers()
  } catch (err) {
    console.error("获取系统核心数据失败", err)
    ElMessage.error('获取基础数据失败，请检查后端服务')
  }
}

const initAMapLoader = async () => {
  if (AMapInstance) return AMapInstance
  
  try {
    if (import.meta.env.VITE_AMAP_SECURITY_CODE) {
      (window as any)._AMapSecurityConfig = {
        securityJsCode: import.meta.env.VITE_AMAP_SECURITY_CODE,
      }
    }

    AMapInstance = await AMapLoader.load({
      key: import.meta.env.VITE_AMAP_KEY || '', 
      version: '2.0',
      plugins: ['AMap.Marker', 'AMap.Polyline', 'AMap.Driving', 'AMap.Autocomplete', 'AMap.PlaceSearch', 'AMap.Geocoder'],
    })
    return AMapInstance
  } catch (e) {
    console.error("高德地图加载出错", e)
    throw e
  }
}

const initMap = async () => {
  if (mainMap) {
    mainMap.destroy()
    mainMap = null
  }

  try {
    const AMap = await initAMapLoader()
    
    // Ensure container exists
    await nextTick()
    const container = document.getElementById("map-container")
    if (!container) return

    mainMap = new AMap.Map("map-container", {
      zoom: 13,
      center: [depotInfo.value.lng, depotInfo.value.lat],
      mapStyle: isLight.value ? 'amap://styles/normal' : 'amap://styles/darkblue'
    })

    renderDepotOnMap()
  } catch (err) {
    console.warn("初始化地图失败", err)
  }
}

const renderDepotOnMap = () => {
  if (!mainMap || !AMapInstance || !depotInfo.value) return
  
  if (depotMarker) {
    mainMap.remove(depotMarker)
  }

  depotMarker = new AMapInstance.Marker({
    position: [depotInfo.value.lng, depotInfo.value.lat],
    title: depotInfo.value.name,
    content: `
      <div class="depot-marker scale-110">
        <div class="animate-ping absolute inset-0 rounded-full bg-red-400/50 opacity-75"></div>
        <div class="relative bg-red-600 rounded-full p-2 border-2 border-white shadow-[0_0_15px_rgba(239,68,68,0.6)]">
           <svg viewBox="0 0 1024 1024" width="18" height="18" class="fill-white"><path d="M946.5 505L534.6 93.4a31.3 31.3 0 0 0-44.3 0L77.5 505a31.2 31.2 0 0 0 22.2 53.2h81v359.1a31.3 31.3 0 0 0 31.3 31.3h211.5V672.4h177.3V948.7h211.5a31.3 31.3 0 0 0 31.3-31.3V558.2h81a31.2 31.2 0 0 0 22.2-53.2z"></path></svg>
        </div>
      </div>
    `,
    offset: new AMapInstance.Pixel(-10, -10),
    zIndex: 100
  })
  mainMap.add(depotMarker)
}

const drawOrderPoolMarkers = () => {
  if (!mainMap || !AMapInstance) return
  
  // Clear old order markers
  orderMarkers.value.forEach((m: any) => mainMap.remove(m))
  orderMarkers.value = []

  orders.value.forEach(order => {
    if (!order.lng || !order.lat) return
    const marker = new AMapInstance.Marker({
      position: [Number(order.lng), Number(order.lat)],
      title: order.communityName,
      content: `
        <div style="width: 12px; height: 12px; background: rgba(168, 85, 247, 0.4); border: 2px solid rgba(168, 85, 247, 0.8); border-radius: 50%; box-shadow: 0 0 10px rgba(168, 85, 247, 0.3)"></div>
      `,
      offset: new AMapInstance.Pixel(-6, -6)
    })
    orderMarkers.value.push(marker)
    mainMap.add(marker)
  })
}


const renderLottie = () => {
  const container = document.getElementById('lottie-container')
  if (!container) return
  lottie.loadAnimation({
    container,
    renderer: 'svg',
    loop: true,
    autoplay: true,
    // Using an arbitrary basic shape animation or generic link for tech-feel
    path: 'https://assets2.lottiefiles.com/packages/lf20_UJNc2t.json' 
  })
}

const handleTriggerAI = async () => {
  if (!selectedVehicles.value.length) {
    ElMessage.warning('请至少选择一辆调度车辆')
    return
  }
  dispatching.value = true
  activeRouteNodes.value = []
  
  nextTick(() => {
    renderLottie()
  })

  try {
    const payload = {
      orderIds: orders.value.map(o => o.orderId),
      vehicleIds: selectedVehicles.value
    }
    
    // 1. 触发 AI 算法 (拦截器已解包 Result.data，直接拿到 { batchNo, message })
    const aiRes: any = await triggerAIDispatch(payload)
    const batchNo = aiRes?.batchNo
    
    if (!batchNo) {
      throw new Error('未获取到有效的批次号')
    }

    // 2. 拉取最新的路径规划结果 (拦截器已解包，planRes 直接是路线数组)
    const planRes: any = await getDispatchPlan(batchNo)
    routePlanResult.value = Array.isArray(planRes) ? planRes : []

    ElMessage.success('DRL 算法路径优化完成！')
    
    drawRoutesOnMap()
    
    // Open right panel for the first vehicle
    if (routePlanResult.value.length > 0) {
      activeRouteNodes.value = routePlanResult.value[0].nodes
      currentRoutePlanId.value = routePlanResult.value[0].routePlanId
    }

  } catch (error: any) {
    console.error('调度失败:', error)
    ElMessage.error('调度分配发生异常')
  } finally {
    dispatching.value = false
  }
}

const clearMapElements = () => {
  if (mainMap) {
    mainMap.remove(markers)
    mainMap.remove(polylines)
  }
  markers.length = 0
  polylines.length = 0
}

const drawRoutesOnMap = () => {
  if (!mainMap || !AMapInstance) return
  clearMapElements()
  
  const driving = new AMapInstance.Driving({
    // 移除 map: mainMap，避免高德原生的蓝色路线自动渲染导致重叠覆盖我们自定义颜色的线
    hideMarkers: true, 
    autoFitView: false
  })

  routePlanResult.value.forEach((route, vIndex) => {
    const color = colors[vIndex % colors.length]
    
    // Tracking overlapping coordinates to apply an offset
    const coordinateCounts: Record<string, number> = {}
    
    // 1. Draw markers for each node
    route.nodes.forEach((node: any, idx: number) => {
      const coordKey = `${node.lng},${node.lat}`
      const overlapIndex = coordinateCounts[coordKey] || 0
      coordinateCounts[coordKey] = overlapIndex + 1

      // Cascade identical coords so they don't cover each other completely
      const offsetX = -12 + (overlapIndex * 8)
      const offsetY = -12 - (overlapIndex * 8)

      const marker = new AMapInstance.Marker({
        position: [node.lng, node.lat],
        title: `${node.communityName} (第${node.visitSequence || idx + 1}站)`,
        content: `
          <div style="background: ${color}; color: #fff; border-radius: 50%; width: 24px; height: 24px; display: flex; align-items: center; justify-content: center; font-weight: bold; border: 2px solid #fff; box-shadow: 0 0 10px ${color}">
            ${idx + 1}
          </div>
        `,
        offset: new AMapInstance.Pixel(offsetX, offsetY),
        zIndex: 100 + idx
      })
      markers.push(marker)
      mainMap.add(marker)
    })

    // 2. Clear previous polylines if any from the driving service
    // (Actually the driving instance will manage its own paths if we let it,
    // but here we manually call search to get precise paths)

    if (route.nodes.length >= 1) {
      const start = [Number(depotInfo.value.lng), Number(depotInfo.value.lat)]
      const end = [Number(route.nodes[route.nodes.length - 1].lng), Number(route.nodes[route.nodes.length - 1].lat)]
      const waypoints = route.nodes.slice(0, -1).map((n: any) => [Number(n.lng), Number(n.lat)])

      driving.search(start, end, { waypoints }, (status: string, result: any) => {
        if (status === 'complete' && result.routes && result.routes.length) {
          const path = result.routes[0].steps.reduce((acc: any[], step: any) => {
            return acc.concat(step.path)
          }, [])

          const polyline = new AMapInstance.Polyline({
            path: path,
            strokeColor: color,
            strokeOpacity: 0.9,
            strokeWeight: 8,
            isOutline: true,
            outlineColor: '#ffffff',
            borderWeight: 2,
            lineJoin: 'round',
            lineCap: 'round',
            showDir: true
          })
          polylines.push(polyline)
          mainMap.add(polyline)
          
          // Force view adjustment after route is drawn
          mainMap.setFitView([polyline, ...markers], false, [50, 50, 50, 50])
        } else if (status === 'no_data') {
           console.warn('Driving search returned no data. Check if coordinates are in China and valid.')
        }
      })
    }
  })
  
  // Initial adjustment for markers immediately
  setTimeout(() => { if(mainMap && markers.length) mainMap.setFitView(markers) }, 300)
}

// Drag & Drop Handling for Route Tuning
let draggedItemIndex: number | null = null

const onDragStart = (e: DragEvent, index: number) => {
  draggedItemIndex = index
  if (e.dataTransfer) {
    e.dataTransfer.effectAllowed = 'move'
    e.dataTransfer.dropEffect = 'move'
  }
}

const onDrop = (_e: DragEvent, dropIndex: number) => {
  if (draggedItemIndex === null || draggedItemIndex === dropIndex) return
  
  const items = [...activeRouteNodes.value]
  const [removed] = items.splice(draggedItemIndex, 1)
  items.splice(dropIndex, 0, removed)
  
  // Reassign sequence numbers
  items.forEach((item, idx) => {
    item.visitSequence = idx + 1
  })
  
  activeRouteNodes.value = items
  
  // sync to result & redraw
  const currentPlan = routePlanResult.value.find(p => p.routePlanId === currentRoutePlanId.value)
  if (currentPlan) {
    currentPlan.nodes = items
    drawRoutesOnMap()
  }
  
  draggedItemIndex = null
}

const saveAdjustment = async () => {
  if (!currentRoutePlanId.value) return
  const payload = {
    routePlanId: currentRoutePlanId.value,
    adjustedNodes: activeRouteNodes.value.map(n => ({
      recordId: n.recordId,
      newSequence: n.visitSequence
    }))
  }
  try {
    await adjustRoutePlan(payload)
    ElMessage.success('人工微调顺序保存成功(已同步至后端)。')
  } catch(err) {
    console.error('保存调整失败:', err)
    ElMessage.error('人工微调顺序保存失败，请检查服务')
  }
}

onMounted(() => {
  fetchData()
  initMap()
})

watch(isLight, (val) => {
  const style = val ? 'amap://styles/normal' : 'amap://styles/darkblue'
  if (mainMap) mainMap.setMapStyle(style)
  if (dialogMap) dialogMap.setMapStyle(style)
})

onUnmounted(() => {
  if (mainMap) {
    mainMap.destroy()
    mainMap = null
  }
})

</script>

<style scoped>
.custom-scrollbar::-webkit-scrollbar {
  width: 6px;
}
.custom-scrollbar::-webkit-scrollbar-track {
  background: transparent;
}
.custom-scrollbar::-webkit-scrollbar-thumb {
  background-color: rgba(99, 102, 241, 0.4);
  border-radius: 10px;
}

.trigger-btn {
  background: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%);
  border: none;
}

@keyframes shimmer {
  100% {
    transform: translateX(100%);
  }
}

.nav-item {
  padding: 0.75rem;
  border-radius: 0.75rem;
  cursor: pointer;
  transition: all 0.3s ease;
  color: var(--el-text-color-regular);
}

.nav-item:hover {
  color: var(--el-color-primary);
  background-color: var(--el-fill-color-light);
}

.nav-item.active {
  color: #fff !important;
  background-color: var(--el-color-primary);
  box-shadow: 0 4px 12px rgba(99, 102, 241, 0.4);
}

.slide-enter-active,
.slide-leave-active {
  transition: transform 0.3s ease, opacity 0.3s ease;
}
.slide-enter-from,
.slide-leave-to {
  transform: translateX(100%);
  opacity: 0;
}

.depot-nav.editing-active {
  color: #ef4444;
  background-color: rgba(239, 68, 68, 0.1);
  box-shadow: 0 0 20px rgba(239, 68, 68, 0.3);
}

.depot-marker {
  cursor: pointer;
  z-index: 100;
  transition: transform 0.2s cubic-bezier(0.175, 0.885, 0.32, 1.275);
}

:deep(.search-input) .el-input__wrapper {
  background-color: var(--el-fill-color-blank) !important;
  box-shadow: 0 0 0 1px var(--el-border-color-light) inset !important;
  border-radius: 12px;
  padding: 8px 12px;
}

:deep(.el-autocomplete-suggestion) {
  background-color: var(--el-bg-color) !important;
  border: 1px solid var(--el-border-color-light) !important;
  border-radius: 12px !important;
}

:deep(.el-autocomplete-suggestion li) {
  color: var(--el-text-color-primary) !important;
  padding: 10px 15px !important;
}

:deep(.el-autocomplete-suggestion li:hover) {
  background-color: var(--el-fill-color) !important;
}

:deep(.premium-dialog) {
  background: var(--el-bg-color) !important;
  border: 1px solid rgba(99, 102, 241, 0.2);
  border-radius: 1.5rem !important;
}

:deep(.premium-dialog .el-dialog__title) {
  color: var(--el-text-color-primary);
  font-weight: 700;
}

/* Redesigned Location Picker Dialog */
:deep(.location-picker-dialog) {
  background: var(--el-bg-color) !important;
  border: 1px solid var(--el-border-color-light);
  border-radius: 1.5rem !important;
}

:deep(.location-picker-dialog .el-dialog__header) {
  margin-right: 0;
  padding: 20px 24px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.05);
}

:deep(.location-picker-dialog .el-dialog__title) {
  color: var(--el-text-color-primary);
  font-size: 16px;
  font-weight: 600;
}

:deep(.location-picker-dialog .el-dialog__body) {
  padding: 0;
}

:deep(.location-picker-dialog .el-dialog__footer) {
  padding: 16px 24px 24px;
}

:deep(.dialog-search-input) .el-input__wrapper {
  background-color: white !important;
  border-radius: 99px !important;
  padding: 10px 20px !important;
  box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.5) !important;
}

:deep(.dialog-search-input) .el-input__inner {
  color: #1e293b !important;
  font-size: 14px;
}

:deep(.dialog-search-input) .el-input__inner::placeholder {
  color: #94a3b8;
}

</style>
