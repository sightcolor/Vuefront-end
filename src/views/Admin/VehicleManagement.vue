<template>
  <div class="vehicle-management h-full flex flex-col bg-[#0a0f18] text-gray-200">
    <!-- Header Area -->
    <div class="p-6 flex justify-between items-center bg-[#111827]/50 backdrop-blur border-b border-indigo-500/20">
      <div>
        <h2 class="text-xl font-bold bg-clip-text text-transparent bg-gradient-to-r from-indigo-400 to-purple-300">
          运力资源调度中心
        </h2>
        <p class="text-xs text-gray-400 mt-1 uppercase tracking-widest">Vehicle & Driver Asset Management</p>
      </div>
      <el-button type="primary" class="premium-btn" @click="handleAdd">
        <el-icon class="mr-1"><Plus /></el-icon>录入新运力
      </el-button>
    </div>

    <!-- Stats Overview (Optional but looks premium) -->
    <div class="grid grid-cols-4 gap-4 p-6 pt-4">
      <div class="stat-card">
        <div class="text-gray-400 text-xs">总运力</div>
        <div class="text-2xl font-bold text-indigo-400">{{ total }}</div>
      </div>
      <div class="stat-card">
        <div class="text-gray-400 text-xs">空闲中</div>
        <div class="text-2xl font-bold text-green-400">{{ vehicleList.filter(v => v.status === 1).length }}</div>
      </div>
      <div class="stat-card">
        <div class="text-gray-400 text-xs">配送中</div>
        <div class="text-2xl font-bold text-orange-400">{{ vehicleList.filter(v => v.status === 2).length }}</div>
      </div>
      <div class="stat-card">
        <div class="text-gray-400 text-xs">维修/报备</div>
        <div class="text-2xl font-bold text-gray-500">{{ vehicleList.filter(v => v.status === 0).length }}</div>
      </div>
    </div>

    <!-- Search & Filter -->
    <div class="px-6 mb-4 flex gap-4 items-center">
      <el-input 
        v-model="queryParams.plateNo" 
        placeholder="搜索车牌号..." 
        class="premium-input max-w-xs"
        clearable
        @keyup.enter="handleSearch"
      >
        <template #prefix><el-icon><Search /></el-icon></template>
      </el-input>
      <el-select v-model="queryParams.status" placeholder="所有状态" clearable class="premium-input w-40">
        <el-option label="维修/休息" :value="0" />
        <el-option label="空闲可用" :value="1" />
        <el-option label="配送中" :value="2" />
      </el-select>
      <el-button @click="handleSearch" class="search-btn">筛选</el-button>
      <el-button link @click="resetQuery" class="text-gray-500">重置</el-button>
    </div>

    <!-- Table Container -->
    <div class="flex-1 overflow-hidden px-6 pb-6">
      <div class="h-full bg-[#111827]/80 rounded-2xl border border-indigo-500/10 shadow-2xl flex flex-col">
        <el-table 
          :data="vehicleList" 
          v-loading="loading" 
          height="100%"
          class="premium-table"
        >
          <el-table-column prop="plateNo" label="车牌号" min-width="120">
            <template #default="{ row }">
              <span class="font-mono text-indigo-300 font-bold">{{ row.plateNo }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="vehicleModel" label="车型/品牌" min-width="120" />
          <el-table-column prop="driverName" label="司机" min-width="100" />
          <el-table-column prop="driverPhone" label="联系方式" min-width="130">
             <template #default="{ row }">
              <span class="text-gray-400 text-sm">{{ row.driverPhone }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="maxCapacity" label="载重上限" min-width="120">
             <template #default="{ row }">
              <span class="text-indigo-400 font-bold">{{ row.maxCapacity }} <span class="text-[10px] font-normal text-gray-500">kg</span></span>
            </template>
          </el-table-column>
          <el-table-column prop="status" label="状态" width="120">
            <template #default="{ row }">
              <div class="flex items-center gap-2">
                <span :class="['w-2 h-2 rounded-full animate-pulse', getStatusDotClass(row.status)]"></span>
                <span :class="getStatusTextClass(row.status)">{{ getStatusLabel(row.status) }}</span>
              </div>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="140" fixed="right">
            <template #default="{ row }">
              <div class="flex gap-2">
                <el-button link type="primary" @click="handleEdit(row)">
                  <el-icon><EditPen /></el-icon>
                </el-button>
                <el-button link type="danger" @click="handleDelete(row)">
                  <el-icon><Delete /></el-icon>
                </el-button>
              </div>
            </template>
          </el-table-column>
        </el-table>

        <!-- Pagination -->
        <div class="p-4 border-t border-white/5 flex justify-between items-center">
          <span class="text-xs text-gray-500 tracking-wider">SYSTEM CONNECTED: ONLINE</span>
          <el-pagination
            v-model:current-page="queryParams.page"
            v-model:page-size="queryParams.size"
            :total="total"
            :page-sizes="[10, 20, 50]"
            layout="total, sizes, prev, pager, next"
            class="premium-pagination"
            @size-change="handleSizeChange"
            @current-change="handleCurrentChange"
          />
        </div>
      </div>
    </div>

    <!-- Premium Dialogs -->
    <el-dialog
      v-model="dialogVisible"
      :title="dialogType === 'add' ? '增补运力' : '修订运力档案'"
      width="550px"
      class="premium-modal"
      destroy-on-close
    >
      <el-form :model="form" :rules="rules" ref="formRef" label-position="top">
        <div class="grid grid-cols-2 gap-4">
          <el-form-item label="官方车牌号" prop="plateNo">
            <el-input v-model="form.plateNo" placeholder="如：京A·88888" />
          </el-form-item>
          <el-form-item label="品牌型号" prop="vehicleModel">
            <el-input v-model="form.vehicleModel" placeholder="如：福田时代" />
          </el-form-item>
          <el-form-item label="核心编号(发动机)" prop="engineNo">
            <el-input v-model="form.engineNo" placeholder="系统备案号" />
          </el-form-item>
          <el-form-item label="投运日期" prop="buyDate">
            <el-date-picker
              v-model="form.buyDate"
              type="date"
              style="width: 100%"
              value-format="YYYY-MM-DD"
            />
          </el-form-item>
          <el-form-item label="执证司机" prop="driverName">
            <el-input v-model="form.driverName" placeholder="姓名" />
          </el-form-item>
          <el-form-item label="联系频率" prop="driverPhone">
            <el-input v-model="form.driverPhone" placeholder="手机号" />
          </el-form-item>
          <el-form-item label="算法约束载重 (kg)" prop="maxCapacity">
            <el-input-number v-model="form.maxCapacity" :min="0" :step="100" class="w-full" />
          </el-form-item>
          <el-form-item v-if="dialogType === 'edit'" label="实时状态" prop="status">
            <el-select v-model="form.status" class="w-full">
              <el-option label="维修/休息" :value="0" />
              <el-option label="空闲可用" :value="1" />
              <el-option label="配送中" :value="2" />
            </el-select>
          </el-form-item>
        </div>
      </el-form>
      <template #footer>
        <div class="flex justify-end gap-3 pb-2">
          <el-button @click="dialogVisible = false" class="bg-transparent border-white/10 text-gray-400">取消</el-button>
          <el-button type="primary" class="premium-btn px-8" :loading="submitting" @click="submitForm">确认归档</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { Plus, Search, EditPen, Delete } from '@element-plus/icons-vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import { getVehiclePage, addVehicle, updateVehicle, deleteVehicle } from '@/api/admin'

const loading = ref(false)
const submitting = ref(false)
const vehicleList = ref<any[]>([])
const total = ref(0)

const queryParams = reactive({
  page: 1,
  size: 10,
  plateNo: '',
  driverName: '',
  status: null as number | null
})

const getList = async () => {
  loading.value = true
  try {
    const res: any = await getVehiclePage(queryParams)
    if (res.data && res.data.records) {
      vehicleList.value = res.data.records
      total.value = res.data.total
    } else {
      vehicleList.value = res.records || []
      total.value = res.total || 0
    }
  } catch (error) {
    console.error('Failed to fetch vehicle list:', error)
  } finally {
    loading.value = false
  }
}

const handleSearch = () => {
  queryParams.page = 1
  getList()
}

const resetQuery = () => {
  queryParams.plateNo = ''
  queryParams.driverName = ''
  queryParams.status = null
  handleSearch()
}

const handleSizeChange = (val: number) => {
  queryParams.size = val
  getList()
}

const handleCurrentChange = (val: number) => {
  queryParams.page = val
  getList()
}

const getStatusDotClass = (status: number) => {
  switch (status) {
    case 0: return 'bg-gray-500 shadow-[0_0_8px_rgba(107,114,128,0.5)]'
    case 1: return 'bg-green-500 shadow-[0_0_8px_rgba(34,197,94,0.5)]'
    case 2: return 'bg-orange-500 shadow-[0_0_8px_rgba(249,115,22,0.5)]'
    default: return 'bg-gray-500'
  }
}

const getStatusTextClass = (status: number) => {
  switch (status) {
    case 0: return 'text-gray-500'
    case 1: return 'text-green-400'
    case 2: return 'text-orange-400'
    default: return 'text-gray-500'
  }
}

const getStatusLabel = (status: number) => {
  switch (status) {
    case 0: return '维修/休息'
    case 1: return '空闲可用'
    case 2: return '配送中'
    default: return '未知'
  }
}

// Dialog Logic
const dialogVisible = ref(false)
const dialogType = ref<'add' | 'edit'>('add')
const formRef = ref<FormInstance>()
const form = reactive({
  id: null as number | null,
  plateNo: '',
  vehicleModel: '',
  engineNo: '',
  buyDate: '',
  driverName: '',
  driverPhone: '',
  maxCapacity: 1000,
  status: 1
})

const rules = reactive<FormRules>({
  plateNo: [{ required: true, message: '请输入车牌号', trigger: 'blur' }],
  driverName: [{ required: true, message: '请输入司机姓名', trigger: 'blur' }],
  driverPhone: [{ required: true, message: '请输入司机电话', trigger: 'blur' }],
  maxCapacity: [{ required: true, message: '请输入最大载重', trigger: 'blur' }]
})

const handleAdd = () => {
  dialogType.value = 'add'
  Object.assign(form, {
    id: null, plateNo: '', vehicleModel: '', engineNo: '', buyDate: '',
    driverName: '', driverPhone: '', maxCapacity: 1000, status: 1
  })
  dialogVisible.value = true
}

const handleEdit = (row: any) => {
  dialogType.value = 'edit'
  Object.assign(form, { ...row })
  dialogVisible.value = true
}

const submitForm = async () => {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (valid) {
      submitting.value = true
      try {
        if (dialogType.value === 'add') {
          await addVehicle(form)
          ElMessage.success('录入成功')
        } else {
          await updateVehicle(form)
          ElMessage.success('归档更新完成')
        }
        dialogVisible.value = false
        getList()
      } catch (error) {
        console.error('Failed to submit form:', error)
      } finally {
        submitting.value = false
      }
    }
  })
}

const handleDelete = (row: any) => {
  ElMessageBox.confirm(
    `确定从运力池中移除车辆 [${row.plateNo}] 吗？一旦移除将无法参与 AI 智能调度。`,
    '系统警告',
    {
      confirmButtonText: '确认移除',
      cancelButtonText: '保留',
      type: 'warning',
      customClass: 'premium-confirm'
    }
  ).then(async () => {
    try {
      await deleteVehicle(row.id)
      ElMessage.success('移除成功')
      getList()
    } catch (error) {
      console.error('Failed to delete vehicle:', error)
    }
  })
}

onMounted(() => {
  getList()
})
</script>

<style scoped>
.vehicle-management {
  animation: slideUp 0.6s cubic-bezier(0.23, 1, 0.32, 1);
}

@keyframes slideUp {
  from { opacity: 0; transform: translateY(20px); }
  to { opacity: 1; transform: translateY(0); }
}

.stat-card {
  background: linear-gradient(135deg, rgba(30, 41, 59, 0.6) 0%, rgba(15, 23, 42, 0.8) 100%);
  border: 1px solid rgba(79, 70, 229, 0.2);
  padding: 1.25rem;
  border-radius: 1rem;
  box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
}

.premium-btn {
  background: linear-gradient(135deg, #6366f1 0%, #a855f7 100%);
  border: none;
  font-weight: 600;
  transition: all 0.3s;
}

.premium-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 15px -3px rgba(99, 102, 241, 0.4);
}

.search-btn {
  background: rgba(99, 102, 241, 0.1);
  border: 1px solid rgba(99, 102, 241, 0.3);
  color: #818cf8;
}

/* Table Style Overrides */
:deep(.premium-table) {
  --el-table-bg-color: transparent;
  --el-table-tr-bg-color: transparent;
  --el-table-header-bg-color: rgba(30, 41, 59, 0.5);
  --el-table-border-color: rgba(255, 255, 255, 0.05);
  --el-table-header-text-color: #94a3b8;
  --el-table-text-color: #cbd5e1;
  border: none;
}

:deep(.el-table__header) th {
  text-transform: uppercase;
  font-size: 11px;
  letter-spacing: 0.1em;
  padding: 12px 0;
}

:deep(.el-table__row) td {
  padding: 12px 0;
}

:deep(.el-table__row:hover) td {
  background-color: rgba(99, 102, 241, 0.05) !important;
}

/* Input & Select */
:deep(.premium-input) .el-input__wrapper,
:deep(.premium-input) .el-select__wrapper {
  background-color: rgba(15, 23, 42, 0.8);
  box-shadow: 0 0 0 1px rgba(99, 102, 241, 0.2) inset !important;
  border-radius: 8px;
}

/* Pagination */
:deep(.premium-pagination) button,
:deep(.premium-pagination) .el-pager li {
  background-color: transparent;
  color: #64748b;
}

:deep(.premium-pagination) .el-pager li.is-active {
  color: #818cf8;
  font-weight: bold;
}
</style>

<style>
/* Global styles for dark modal */
.premium-modal {
  background: #0f172a !important;
  border: 1px solid rgba(99, 102, 241, 0.2);
  border-radius: 1.5rem !important;
}

.premium-modal .el-dialog__title {
  color: #e2e8f0;
  font-weight: 700;
  letter-spacing: 0.5px;
}

.premium-modal .el-form-item__label {
  color: #94a3b8 !important;
  font-size: 12px;
  font-weight: 600;
}

.premium-modal .el-input__wrapper {
  background-color: rgba(2, 6, 23, 0.5) !important;
  box-shadow: 0 0 0 1px rgba(255, 255, 255, 0.05) inset !important;
}

.premium-confirm {
  background: #0f172a !important;
  border: 1px solid rgba(239, 68, 68, 0.3) !important;
  border-radius: 1rem !important;
}
</style>
