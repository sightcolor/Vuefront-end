<template>
  <div class="h-full flex flex-col p-6">
    <div class="flex justify-between items-center mb-6">
      <h2 class="text-2xl font-bold text-blue-400">
        历史订单管理
      </h2>
      <div class="flex gap-4">
        <el-input
          v-model="queryParams.orderNo"
          placeholder="按业务订单号搜索"
          clearable
          class="w-64 premium-input"
          @keyup.enter="handleSearch"
        >
          <template #prefix>
            <el-icon><Search /></el-icon>
          </template>
        </el-input>
        <el-select v-model="queryParams.status" placeholder="状态过滤" clearable class="w-32 premium-input" @change="handleSearch">
          <el-option label="待规划" :value="0" />
          <el-option label="已规划" :value="1" />
          <el-option label="配送中" :value="2" />
          <el-option label="已完成" :value="3" />
        </el-select>
        <el-button type="primary" :icon="Refresh" circle @click="handleSearch" class="shadow-lg shadow-blue-500/30" />
      </div>
    </div>

    <!-- Table -->
    <div class="glass-table-container flex-1 flex flex-col">
      <el-table
        :data="orderList"
        style="width: 100%"
        class="custom-table flex-1"
        v-loading="loading"
        height="100%"
      >
        <el-table-column prop="orderNo" label="订单号" width="220" />
        <el-table-column prop="demandWeight" label="预估货物(尺寸/重)" width="150" />
        <el-table-column label="位置(经纬度)" width="200">
          <template #default="scope">
            <span class="text-xs font-mono text-gray-400">{{ scope.row.lng }}, {{ scope.row.lat }}</span>
          </template>
        </el-table-column>
        <el-table-column label="期望送达时间" min-width="200">
          <template #default="scope">
            <span class="text-xs">{{ extractTime(scope.row.windowStartTime) }} - {{ extractTime(scope.row.windowEndTime) }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="remark" label="备注" show-overflow-tooltip />
        <el-table-column prop="status" label="状态" width="100" fixed="right">
          <template #default="scope">
            <el-tag :type="getStatusType(scope.row.status)" effect="dark" size="small">
              {{ getStatusText(scope.row.status) }}
            </el-tag>
          </template>
        </el-table-column>
      </el-table>

      <div class="flex justify-end pt-4 pb-2 pr-4 bg-[var(--glass-bg)] backdrop-blur">
        <el-pagination
          v-model:current-page="queryParams.page"
          v-model:page-size="queryParams.size"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          :total="total"
          @size-change="handleSearch"
          @current-change="fetchData"
        />
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { Search, Refresh } from '@element-plus/icons-vue'
import { getOrderPage } from '@/api/admin'
import { ElMessage } from 'element-plus'

const loading = ref(false)
const orderList = ref<any[]>([])
const total = ref(0)
const queryParams = reactive({
  page: 1,
  size: 10,
  status: undefined as number | undefined,
  orderNo: ''
})

const getStatusText = (status: number) => {
  const map: any = { 0: '待规划', 1: '已规划', 2: '配送中', 3: '已完成', 4: '异常' }
  return map[status] || '未知'
}

const getStatusType = (status: number) => {
  const map: any = { 0: 'info', 1: 'warning', 2: 'primary', 3: 'success', 4: 'danger' }
  return map[status] || 'info'
}

const extractTime = (dt: string) => dt ? dt.split(' ')[1] : '--:--:--'

const fetchData = async () => {
  loading.value = true
  try {
    const res: any = await getOrderPage(queryParams)
    orderList.value = res?.records || []
    total.value = res?.total || 0
  } catch (err) {
    ElMessage.error('获取历史订单失败')
  } finally {
    loading.value = false
  }
}

const handleSearch = () => {
  queryParams.page = 1
  fetchData()
}

onMounted(() => {
  fetchData()
})
</script>

<style scoped>
.glass-table-container {
  background: var(--el-bg-color);
  backdrop-filter: blur(12px);
  border: 1px solid var(--el-border-color-light);
  border-radius: 16px;
  padding: 1px;
  overflow: hidden;
}
</style>
