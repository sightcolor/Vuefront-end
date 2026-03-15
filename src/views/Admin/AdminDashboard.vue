<template>
  <div class="admin-dashboard text-white overflow-hidden bg-[#0a0f18] h-screen w-screen relative font-sans flex flex-col">
    <!-- Navbar -->
    <header class="h-16 border-b border-indigo-500/30 bg-[#0f172a]/80 backdrop-blur flex items-center justify-between px-6 z-20 shadow-lg shadow-indigo-900/20">
      <div class="flex items-center gap-3">
        <div class="h-8 w-8 rounded-lg bg-gradient-to-br from-indigo-500 to-purple-600 flex items-center justify-center font-bold">DRL</div>
        <h1 class="text-xl font-bold tracking-wider bg-clip-text text-transparent bg-gradient-to-r from-blue-300 to-indigo-100">
          智能调度中心
        </h1>
      </div>
      <div class="flex items-center gap-4">
        <el-tag type="success" effect="dark" class="animate-pulse">系统运行中</el-tag>
        <el-button @click="logout" type="danger" link>
          <el-icon class="mr-1"><SwitchButton /></el-icon> 退出登录
        </el-button>
      </div>
    </header>

    <div class="flex flex-1 relative overflow-hidden h-full z-10">
      <!-- Left Sidebar Navigation -->
      <nav class="w-20 bg-[#0f172a] border-r border-indigo-500/20 flex flex-col items-center py-6 gap-8 z-30">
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
          <div v-for="v in vehicles" :key="v.id" class="p-3 mb-3 rounded-xl bg-[#1e293b]/50 border border-white/5 hover:border-indigo-400/30 transition-colors cursor-pointer" :class="{ 'ring-1 ring-indigo-500': selectedVehicles.includes(v.id) }" @click="toggleVehicle(v.id)">
            <div class="flex justify-between items-center mb-1">
              <span class="font-bold text-gray-200">{{ v.plateNo }} <span v-if="v.driverName" class="text-xs text-gray-500 font-normal ml-1">({{ v.driverName }})</span></span>
              <el-tag size="small" type="primary" effect="dark">最大容量: {{ v.maxCapacity || 500 }}k</el-tag>
            </div>
            <div class="w-full bg-gray-700/50 rounded-full h-1.5 mt-2 overflow-hidden">
              <div class="bg-indigo-500 h-1.5 rounded-full" style="width: 100%"></div>
            </div>
          </div>
          <el-empty v-if="!vehicles.length" :image-size="60" description="暂无可用车辆" />
        </div>

        <!-- Orders Pool -->
        <div class="flex-1 overflow-y-auto p-4 custom-scrollbar border-t border-indigo-500/20 bg-gradient-to-b from-transparent to-[#0a0f18]/50">
          <div class="flex justify-between items-center mb-4">
            <h2 class="text-sm uppercase tracking-widest text-purple-400 font-semibold flex items-center gap-2">
              <el-icon><Tickets /></el-icon> 待规划订单
            </h2>
            <el-tag size="small" type="info" effect="dark">共 {{ orders.length }} 项</el-tag>
          </div>
          
          <div v-for="o in orders" :key="o.orderId" class="p-3 mb-3 rounded-xl bg-[#1e293b]/50 border border-white/5 hover:border-purple-400/30 transition-colors relative">
            <h3 class="font-semibold text-gray-200 text-sm mb-1">{{ o.communityName }}</h3>
            <p class="text-xs text-gray-400 flex items-center gap-1 mb-1">
              <el-icon><User /></el-icon> {{ o.commanderName }} - 需求量: {{ o.demandWeight }}
            </p>
            <p class="text-[10px] text-purple-300">
              <el-icon><Clock /></el-icon> {{ o.windowStartTime?.split(' ')[1] }} ~ {{ o.windowEndTime?.split(' ')[1] }}
            </p>
          </div>
          <el-empty v-if="!orders.length" :image-size="60" description="暂无待规划订单" />
        </div>

        <!-- Dispatch Action -->
        <div class="p-6 bg-[#0f172a] border-t border-indigo-500/20 flex flex-col items-center">
          <el-button 
            type="primary" 
            size="large" 
            class="w-full h-14 font-bold tracking-wider text-lg shadow-lg shadow-indigo-600/40 trigger-btn group overflow-hidden relative"
            @click="handleTriggerAI"
            :loading="dispatching"
            :disabled="!vehicles.length || !orders.length"
          >
            <!-- BTN GLOW FX -->
            <div class="absolute inset-0 bg-white/20 -translate-x-full group-hover:animate-[shimmer_1.5s_infinite]"></div>
            <span class="relative z-10 flex items-center justify-center gap-2">
              <el-icon><Cpu /></el-icon> 🚀 一键 AI 智能排班
            </span>
          </el-button>
          <p class="text-xs text-gray-500 mt-3 text-center">深度强化学习(DRL)引擎将计算最优 VRP 路径</p>
        </div>
      </aside>

      <!-- Center Map Container -->
      <main class="flex-1 relative h-full bg-[#0a0f18] z-0" id="map-container">
        <!-- Render Map Here -->

        <!-- Lottie Overlay (While computing) -->
        <div v-if="dispatching" class="absolute inset-0 bg-[#0a0f18]/80 backdrop-blur-md z-30 flex flex-col items-center justify-center">
          <div id="lottie-container" class="w-64 h-64"></div>
          <h2 class="text-2xl font-bold text-indigo-300 tracking-widest mt-4 animate-pulse">DRL 引擎规划运算中...</h2>
          <p class="text-gray-400 mt-2">正在基于车辆载重与时间窗约束进行全局路径优化</p>
        </div>
      </main>

      <!-- Right/Bottom Panel: Route Step Management (Drag & Drop) -->
      <transition name="slide">
        <aside v-if="activeRouteNodes.length > 0 && !dispatching" class="absolute right-0 top-0 bottom-0 w-[300px] bg-[#111827]/90 backdrop-blur-md border-l border-indigo-500/20 shadow-xl shadow-black/80 z-20 flex flex-col">
          <div class="p-4 border-b border-white/10 flex justify-between items-center">
            <h3 class="font-bold text-gray-200">路线人工微调</h3>
            <el-button size="small" type="primary" plain @click="saveAdjustment">保存调整</el-button>
          </div>
          
          <div class="flex-1 overflow-y-auto p-4 custom-scrollbar">
            <!-- Simulated draggable list -->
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
                <span class="font-bold text-white">{{ node.communityName }}</span>
                <span class="bg-indigo-500/20 text-indigo-300 text-[10px] px-1.5 py-0.5 rounded">第 {{ index + 1 }} 站</span>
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
          <main class="flex-1 bg-[#0a0f18] overflow-y-auto">
            <CommanderAudit />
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
import { SwitchButton, Tickets, Clock, User, Van, Cpu, Grid, Checked, UserFilled } from '@element-plus/icons-vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { useUserStore } from '@/store/user'
import { getVehiclePage, getOrderPool, triggerAIDispatch, getDispatchPlan, adjustRoutePlan } from '@/api/admin'
import { registerAdmin } from '@/api/admin'
import CommanderAudit from './CommanderAudit.vue'
import AMapLoader from '@amap/amap-jsapi-loader'
import lottie from 'lottie-web'

const router = useRouter()
const userStore = useUserStore()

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
const polylines: any[] = []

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
    const [vRes, oRes] = await Promise.all([
      getVehiclePage(),
      getOrderPool()
    ])
    
    const vResAny: any = vRes;
    const oResAny: any = oRes;
    vehicles.value = vResAny?.list || []
    orders.value = oResAny || []
    selectedVehicles.value = vehicles.value.map(v => v.id)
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
      plugins: ['AMap.Marker', 'AMap.Polyline'],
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
      center: [121.4737, 31.2304],
      mapStyle: 'amap://styles/darkblue'
    })
  } catch (err) {
    console.warn("初始化地图失败", err)
  }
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
    const aiRes: any = await triggerAIDispatch(payload)
    let batchNo = aiRes?.batchNo
    
    if (!batchNo) throw new Error('调度请求未返回批次号')

    // Simulate DRL delay (since this is vibe coding, add a cool delay)
    await new Promise(r => setTimeout(r, 1500))
    
    // Fetch Route Plan
    const planRes: any = await getDispatchPlan(batchNo)
    routePlanResult.value = planRes || []
    ElMessage.success('DRL 算法路径优化完成！')
    
    drawRoutesOnMap()
    
    // Open right panel for the first vehicle
    if (routePlanResult.value.length > 0) {
      activeRouteNodes.value = routePlanResult.value[0].nodes
      currentRoutePlanId.value = routePlanResult.value[0].routePlanId
    }

  } catch (error: any) {
    console.error('调度失败:', error)
    ElMessage.error('调度分配失败，请确保后端服务和算法引擎正常运行')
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
  
  routePlanResult.value.forEach((route, vIndex) => {
    const color = colors[vIndex % colors.length]
    let pathCoordinates: any[] = []

    route.nodes.forEach((node: any, idx: number) => {
      pathCoordinates.push([node.lng, node.lat])
      
      const marker = new AMapInstance.Marker({
        position: [node.lng, node.lat],
        title: `${node.communityName} (第${node.visitSequence}站)`,
        content: `
          <div style="background: ${color}; color: #fff; border-radius: 50%; width: 24px; height: 24px; display: flex; align-items: center; justify-content: center; font-weight: bold; border: 2px solid #fff; box-shadow: 0 0 10px ${color}">
            ${idx + 1}
          </div>
        `,
        offset: new AMapInstance.Pixel(-12, -12)
      })
      markers.push(marker)
      mainMap.add(marker)
    })

    if (pathCoordinates.length > 1) {
      const polyline = new AMapInstance.Polyline({
        path: pathCoordinates,
        isOutline: true,
        outlineColor: '#ffeeff',
        borderWeight: 2,
        strokeColor: color,
        strokeOpacity: 0.8,
        strokeWeight: 6,
        strokeStyle: "solid",
        strokeDasharray: [10, 5],
        lineJoin: 'round',
        lineCap: 'round',
        showDir: true // Shows arrow natively in AMap 2.0
      })
      polylines.push(polyline)
      mainMap.add(polyline)
    }
  })
  
  mainMap.setFitView()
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
  color: #6b7280;
}

.nav-item:hover {
  color: #818cf8;
  background-color: rgba(255, 255, 255, 0.05);
}

.nav-item.active {
  color: #818cf8;
  background-color: rgba(99, 102, 241, 0.1);
  box-shadow: 0 10px 15px -3px rgba(99, 102, 241, 0.2);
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

:deep(.premium-dialog) {
  background: #0f172a !important;
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 20px;
}
</style>
