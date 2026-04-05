<template>
  <div class="audit-container p-6">
    <div class="flex justify-between items-center mb-8">
      <div>
        <h2 class="text-2xl font-bold text-white mb-2">团长入驻审核</h2>
        <p class="text-gray-400 text-sm">在这里处理新的团长申请，审核通过后他们方可登录系统</p>
      </div>
      <div class="flex gap-4">
        <el-tag type="info" effect="dark" round>当前待处理: {{ pendingList.length }}</el-tag>
        <el-button type="primary" :icon="Refresh" circle @click="fetchList" />
      </div>
    </div>

    <!-- Application Table -->
    <div class="glass-table-container">
      <el-table 
        :data="pendingList" 
        style="width: 100%" 
        v-loading="loading"
        class="custom-table"
      >
        <el-table-column prop="realName" label="申请人" width="120" />
        <el-table-column prop="phone" label="联系电话" width="150" />
        <el-table-column prop="communityName" label="所属社区" width="180" />
        <el-table-column prop="address" label="详细地址" show-overflow-tooltip />
        <el-table-column label="位置" width="100">
          <template #default="scope">
            <el-button link type="primary" @click="viewOnMap(scope.row)">查看地图</el-button>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="scope">
            <div class="flex gap-2">
              <el-button 
                type="success" 
                size="small" 
                round 
                @click="handleAudit(scope.row, true)"
              >通过</el-button>
              <el-button 
                type="danger" 
                size="small" 
                round 
                @click="handleAudit(scope.row, false)"
              >驳回</el-button>
            </div>
          </template>
        </el-table-column>
      </el-table>
    </div>

    <!-- Map View Dialog -->
    <el-dialog
      v-model="mapVisible"
      title="查看位置"
      width="600px"
      append-to-body
      class="premium-dialog"
    >
      <div id="audit-map" class="h-[400px] w-full rounded-xl overflow-hidden"></div>
      <div v-if="selectedCommander" class="mt-4 p-4 bg-white/5 rounded-lg border border-white/10">
        <p class="text-sm text-gray-300"><span class="text-blue-400">经度:</span> {{ selectedCommander.longitude }}</p>
        <p class="text-sm text-gray-300"><span class="text-blue-400">纬度:</span> {{ selectedCommander.latitude }}</p>
        <p class="text-sm text-gray-300 mt-2"><span class="text-indigo-400">详细:</span> {{ selectedCommander.address }}</p>
      </div>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { Refresh } from '@element-plus/icons-vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getPendingCommanders, approveCommander, rejectCommander } from '@/api/admin'
import AMapLoader from '@amap/amap-jsapi-loader'

const loading = ref(false)
const pendingList = ref<any[]>([])
const mapVisible = ref(false)
const selectedCommander = ref<any>(null)
let auditMap: any = null

const fetchList = async () => {
  loading.value = true
  try {
    // request.ts 拦截器已解包 Result.data，res 直接是团长数组
    const res: any = await getPendingCommanders()
    pendingList.value = Array.isArray(res) ? res : (res?.records || res?.list || [])
  } catch (err) {
    console.error('Fetch pending list failed', err)
    ElMessage.error('获取待审核列表失败，请检查后端服务')
  } finally {
    loading.value = false
  }
}

const handleAudit = (row: any, pass: boolean) => {
  const title = pass ? '确认通过' : '确认驳回'
  const message = pass ? '确认开启该团长的入驻权限吗？' : '确认拒绝该团长的入驻申请吗？'
  
  ElMessageBox.confirm(message, title, {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: pass ? 'success' : 'warning'
  }).then(async () => {
    try {
      if (pass) {
        await approveCommander(row.id)
        ElMessage.success('已批准入驻')
      } else {
        await rejectCommander(row.id)
        ElMessage.warning('已驳回申请')
      }
      fetchList()
    } catch (err) {
      console.error('Audit failed', err)
    }
  })
}

const viewOnMap = async (row: any) => {
  selectedCommander.value = row
  mapVisible.value = true
  
  // Wait for dialog to open and DOM to be ready
  setTimeout(async () => {
    try {
      if (import.meta.env.VITE_AMAP_SECURITY_CODE) {
        (window as any)._AMapSecurityConfig = {
          securityJsCode: import.meta.env.VITE_AMAP_SECURITY_CODE,
        }
      }

      const AMap = await AMapLoader.load({
        key: import.meta.env.VITE_AMAP_KEY || '',
        version: '2.0',
        plugins: ['AMap.Marker']
      })

      if (auditMap) {
        auditMap.destroy()
      }

      auditMap = new AMap.Map("audit-map", {
        zoom: 15,
        center: [row.longitude, row.latitude],
        mapStyle: 'amap://styles/darkblue'
      })

      new AMap.Marker({
        position: [row.longitude, row.latitude],
        map: auditMap,
        title: row.communityName
      })
    } catch (err) {
      console.error('Dialog map failed', err)
    }
  }, 100)
}

onMounted(() => {
  fetchList()
})
</script>

<style scoped>
.audit-container {
  min-height: 100%;
}

.glass-table-container {
  background: rgba(30, 41, 59, 0.4);
  backdrop-filter: blur(12px);
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 16px;
  padding: 1px;
  overflow: hidden;
}

:deep(.custom-table) {
  --el-table-border-color: rgba(255, 255, 255, 0.05);
  --el-table-header-bg-color: rgba(15, 23, 42, 0.6);
  --el-table-tr-bg-color: transparent;
  --el-table-text-color: #cbd5e1;
  background-color: transparent !important;
}

:deep(.el-table__row:hover > td) {
  background-color: rgba(99, 102, 241, 0.1) !important;
}

:deep(.premium-dialog) {
  background: #0f172a !important;
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 20px;
}
</style>
