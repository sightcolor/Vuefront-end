<template>
  <div class="h-full flex flex-col p-6 relative z-10 w-full overflow-hidden text-[var(--el-text-color-primary)]">
    <div class="flex justify-between items-center mb-6">
      <h2 class="text-2xl font-bold text-indigo-500">
        团购商品管理
      </h2>
      <div class="flex gap-4">
        <el-input
          v-model="queryParams.productName"
          placeholder="搜索商品名称"
          clearable
          class="w-64 premium-input"
          @keyup.enter="handleSearch"
        >
          <template #prefix>
            <el-icon><Search /></el-icon>
          </template>
        </el-input>
        <el-button type="primary" :icon="Plus" @click="openDialog(null)" class="shadow-lg shadow-blue-500/30">
          新增商品
        </el-button>
        <el-button :icon="Refresh" circle @click="handleSearch" class="bg-white/5 border-white/10 hover:bg-white/10 text-gray-300" />
      </div>
    </div>

    <!-- Table -->
    <div class="glass-table-container flex-1 flex flex-col">
      <el-table
        :data="productList"
        style="width: 100%"
        class="custom-table flex-1"
        v-loading="loading"
        height="100%"
      >
        <el-table-column prop="productName" label="商品名称" min-width="180" />
        <el-table-column label="单价 (元)" width="150" align="right">
          <template #default="scope">
            <span class="text-green-400 font-bold">¥ {{ scope.row.price.toFixed(2) }}</span>
          </template>
        </el-table-column>
        <el-table-column label="单件重量 (kg)" width="150" align="right">
          <template #default="scope">
            <span class="text-indigo-300">{{ scope.row.unitWeight }}</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="180" fixed="right" align="center">
          <template #default="scope">
            <el-button link type="primary" :icon="Edit" @click="openDialog(scope.row)">编辑</el-button>
            <el-popconfirm title="确定要删除该商品吗?" @confirm="handleDelete(scope.row.id)" confirm-button-type="danger">
              <template #reference>
                <el-button link type="danger" :icon="Delete">删除</el-button>
              </template>
            </el-popconfirm>
          </template>
        </el-table-column>
      </el-table>

      <!-- Pagination -->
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

    <!-- Dialog -->
    <el-dialog
      v-model="dialogVisible"
      :title="form.id ? '编辑商品' : '新增商品'"
      width="500px"
      class="premium-dialog"
      append-to-body
      destroy-on-close
    >
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px" label-position="left">
        <el-form-item label="商品名称" prop="productName">
          <el-input v-model="form.productName" placeholder="请输入商品名称" class="premium-input w-full" />
        </el-form-item>
        <el-form-item label="单件重量" prop="unitWeight">
          <el-input-number 
            v-model="form.unitWeight" 
            :min="0.01" 
            :step="0.5" 
            class="premium-input-number w-full" 
            controls-position="right"
          />
          <span class="text-xs text-gray-400 ml-2">千克 (kg)</span>
        </el-form-item>
        <el-form-item label="商品售价" prop="price">
          <el-input-number 
            v-model="form.price" 
            :min="0.01" 
            :step="1" 
            class="premium-input-number w-full" 
            controls-position="right"
          />
          <span class="text-xs text-gray-400 ml-2">元</span>
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="flex justify-end gap-3 mt-4">
          <el-button @click="dialogVisible = false">取消</el-button>
          <el-button type="primary" :loading="submitLoading" @click="handleSubmit" class="shadow-lg shadow-blue-500/30">确认</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { Search, Plus, Refresh, Edit, Delete } from '@element-plus/icons-vue'
import { ElMessage, FormInstance } from 'element-plus'
import { getProductPage, addProduct, updateProduct, deleteProduct } from '@/api/admin'

const loading = ref(false)
const submitLoading = ref(false)
const productList = ref<any[]>([])
const total = ref(0)

const queryParams = reactive({
  page: 1,
  size: 10,
  productName: ''
})

const dialogVisible = ref(false)
const formRef = ref<FormInstance>()
const form = reactive({
  id: undefined,
  productName: '',
  unitWeight: 1,
  price: 9.9
})

const rules = {
  productName: [{ required: true, message: '商品名称不能为空', trigger: 'blur' }],
  unitWeight: [{ required: true, message: '重量不能为空', trigger: 'blur' }],
  price: [{ required: true, message: '价格不能为空', trigger: 'blur' }]
}

const fetchData = async () => {
  loading.value = true
  try {
    const res: any = await getProductPage(queryParams)
    productList.value = res?.records || []
    total.value = res?.total || 0
  } catch (err) {
    ElMessage.error('获取商品列表失败')
  } finally {
    loading.value = false
  }
}

const handleSearch = () => {
  queryParams.page = 1
  fetchData()
}

const openDialog = (row: any) => {
  if (row) {
    form.id = row.id
    form.productName = row.productName
    form.unitWeight = row.unitWeight
    form.price = row.price
  } else {
    form.id = undefined
    form.productName = ''
    form.unitWeight = 1
    form.price = 9.9
  }
  dialogVisible.value = true
}

const handleSubmit = async () => {
  if (!formRef.value) return
  await formRef.value.validate(async (valid) => {
    if (valid) {
      submitLoading.value = true
      try {
        if (form.id) {
          await updateProduct(form)
          ElMessage.success('更新成功')
        } else {
          await addProduct(form)
          ElMessage.success('新增成功')
        }
        dialogVisible.value = false
        fetchData()
      } catch (err) {
        ElMessage.error('操作失败')
      } finally {
        submitLoading.value = false
      }
    }
  })
}

const handleDelete = async (id: number) => {
  try {
    await deleteProduct(id)
    ElMessage.success('删除成功')
    fetchData()
  } catch (err) {
    ElMessage.error('删除失败')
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
