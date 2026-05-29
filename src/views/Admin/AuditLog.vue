<template>
  <div class="h-full flex flex-col p-6 relative w-full overflow-hidden text-[var(--el-text-color-primary)]">
    <div class="flex justify-between items-center mb-6">
      <h2 class="text-2xl font-bold text-indigo-500 flex items-center gap-2">
        <el-icon><Document /></el-icon> 系统操作审计日志
      </h2>
      <div class="flex gap-4">
        <el-input
          v-model="queryParams.module"
          placeholder="操作模块"
          clearable
          class="w-48 premium-input"
          @keyup.enter="handleSearch"
        />
        <el-input
          v-model="queryParams.operator"
          placeholder="操作人账号"
          clearable
          class="w-48 premium-input"
          @keyup.enter="handleSearch"
        />
        <el-button type="primary" :icon="Search" circle @click="handleSearch" class="shadow-lg shadow-teal-500/30 bg-teal-500 border-none" />
      </div>
    </div>

    <!-- Table -->
    <div class="glass-table-container flex-1 flex flex-col">
      <el-table
        :data="logList"
        style="width: 100%"
        class="custom-table flex-1"
        v-loading="loading"
        height="100%"
      >
        <el-table-column prop="operator" label="操作人" width="150" />
        <el-table-column prop="module" label="操作模块" width="180">
          <template #default="scope">
            <el-tag type="info" effect="plain" size="small">{{ scope.row.module }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="action" label="操作动作" min-width="200" show-overflow-tooltip />
        <el-table-column prop="ipAddress" label="IP地址" width="150">
          <template #default="scope">
            <span class="text-xs font-mono text-gray-400">{{ scope.row.ipAddress }}</span>
          </template>
        </el-table-column>
        <!-- Custom slot for costTime emphasizing slow operations -->
        <el-table-column prop="costTime" label="耗时 (ms)" width="120" align="right">
          <template #default="scope">
            <div 
              class="px-2 py-1 rounded inline-block text-center min-w-[60px]"
              :class="scope.row.costTime > 1000 ? 'bg-red-500/20 text-red-400 font-bold border border-red-500/50' : 'text-emerald-400 font-mono'"
            >
              {{ scope.row.costTime }} ms
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="操作时间" width="180">
          <template #default="scope">
            <span class="text-xs text-gray-400">{{ scope.row.createTime }}</span>
          </template>
        </el-table-column>
      </el-table>

      <div class="flex justify-end pt-4 pb-2 pr-4 bg-[var(--glass-bg)] backdrop-blur">
        <el-pagination
          v-model:current-page="queryParams.page"
          v-model:page-size="queryParams.size"
          :page-sizes="[20, 50, 100]"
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
import { Search, Document } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { getSysLogPage } from '@/api/admin'

const loading = ref(false)
const logList = ref<any[]>([])
const total = ref(0)
const queryParams = reactive({
  page: 1,
  size: 20,
  module: '',
  operator: ''
})

const fetchData = async () => {
  loading.value = true
  try {
    const res: any = await getSysLogPage(queryParams)
    logList.value = res?.records || []
    total.value = res?.total || 0
  } catch (err) {
    ElMessage.error('获取审计日志失败')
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
