<template>
  <div class="h-full flex flex-col p-6 relative w-full overflow-hidden text-[var(--el-text-color-primary)]">
    <div class="flex justify-between items-center mb-6">
      <h2 class="text-2xl font-bold text-indigo-500 flex items-center gap-2">
        <el-icon><Warning /></el-icon> 配送异常工单
      </h2>
      <div class="flex gap-4">
        <el-select v-model="queryParams.handleStatus" placeholder="处理状态" clearable class="w-32 premium-input" @change="handleSearch">
          <el-option label="待处理" :value="0" />
          <el-option label="已解决" :value="1" />
        </el-select>
        <el-select v-model="queryParams.exceptionType" placeholder="异常类型" clearable class="w-32 premium-input" @change="handleSearch">
          <el-option label="超时配送" :value="1" />
          <el-option label="货物破损" :value="2" />
          <el-option label="用户拒收" :value="3" />
          <el-option label="车辆故障" :value="4" />
        </el-select>
        <el-button :icon="Refresh" circle @click="handleSearch" class="bg-white/5 border-white/10 hover:bg-white/10 text-gray-300" />
      </div>
    </div>

    <!-- Table -->
    <div class="glass-table-container flex-1 flex flex-col">
      <el-table
        :data="exceptionList"
        style="width: 100%"
        class="custom-table flex-1"
        v-loading="loading"
        height="100%"
      >
        <el-table-column prop="deliveryRecordId" label="关联记录ID" width="120" />
        <el-table-column prop="vehicleId" label="关联车辆ID" width="120" />
        <el-table-column label="异常类型" width="120">
          <template #default="scope">
            <el-tag :type="getTypeColor(scope.row.exceptionType)" effect="dark">
              {{ getTypeText(scope.row.exceptionType) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="description" label="异常描述" min-width="200" show-overflow-tooltip />
        <el-table-column prop="createTime" label="上报时间" width="180">
          <template #default="scope">
            <span class="text-xs text-gray-400 font-mono">{{ scope.row.createTime }}</span>
          </template>
        </el-table-column>
        <el-table-column label="状态" width="100" fixed="right">
          <template #default="scope">
            <el-tag :type="scope.row.handleStatus === 1 ? 'success' : 'danger'" effect="plain">
              {{ scope.row.handleStatus === 1 ? '已解决' : '待处理' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="120" fixed="right" align="center">
          <template #default="scope">
            <el-popconfirm 
              v-if="scope.row.handleStatus === 0"
              title="确认该异常已处理完毕?" 
              @confirm="handleResolve(scope.row.id)" 
              confirm-button-type="success"
            >
              <template #reference>
                <el-button link type="success" :icon="Check">设为已处理</el-button>
              </template>
            </el-popconfirm>
            <span v-else class="text-xs text-gray-500">已归档</span>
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
import { Refresh, Check, Warning } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { getExceptionPage, updateExceptionStatus } from '@/api/admin'

const loading = ref(false)
const exceptionList = ref<any[]>([])
const total = ref(0)
const queryParams = reactive({
  page: 1,
  size: 10,
  handleStatus: undefined as number | undefined,
  exceptionType: undefined as number | undefined
})

const getTypeText = (type: number) => {
  const map: any = { 1: '超时配送', 2: '货物破损', 3: '用户拒收', 4: '车辆故障' }
  return map[type] || '其他异常'
}

const getTypeColor = (type: number) => {
  const map: any = { 1: 'warning', 2: 'danger', 3: 'info', 4: 'danger' }
  return map[type] || 'warning'
}

const fetchData = async () => {
  loading.value = true
  try {
    const res: any = await getExceptionPage(queryParams)
    exceptionList.value = res?.records || []
    total.value = res?.total || 0
  } catch (err) {
    ElMessage.error('获取异常列表失败')
  } finally {
    loading.value = false
  }
}

const handleSearch = () => {
  queryParams.page = 1
  fetchData()
}

const handleResolve = async (id: number) => {
  try {
    await updateExceptionStatus(id, 1)
    ElMessage.success('操作成功，工单已闭环')
    fetchData()
  } catch (err) {
    ElMessage.error('操作失败')
  }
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
