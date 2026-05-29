<template>
  <div class="order-submit-panel h-full flex flex-col">
    <!-- Items Selection area -->
    <div class="flex-1 overflow-y-auto custom-scrollbar pr-2 mb-4 space-y-4">
      <div 
        v-for="(item, index) in orderItems" 
        :key="index"
        class="bg-[var(--glass-bg)] border border-[var(--el-border-color-light)] p-4 rounded-xl relative group hover:border-blue-500/30 transition-all shadow-sm"
      >
        <el-button 
          type="danger" 
          link 
          :icon="Delete" 
          class="absolute top-2 right-2 opacity-0 group-hover:opacity-100 transition-opacity"
          @click="removeItem(index)"
        />
        
        <div class="grid grid-cols-[1fr_110px] gap-4 items-center">
          <div>
            <span class="text-xs text-gray-400 mb-1 block">选择商品</span>
            <el-select 
              v-model="item.productId" 
              placeholder="请下拉选择"
              class="w-full premium-select"
              filterable
              @change="(val) => handleProductChange(val, index)"
            >
              <el-option
                v-for="p in productOptions"
                :key="p.id"
                :label="p.productName"
                :value="p.id"
              >
                <div class="flex justify-between items-center w-full">
                  <span>{{ p.productName }}</span>
                  <span class="text-gray-500 text-xs">{{ p.unitWeight }}kg | ¥{{ p.price }}</span>
                </div>
              </el-option>
            </el-select>
          </div>
          <div>
            <span class="text-xs text-gray-400 mb-1 block">数量</span>
            <el-input-number 
              v-model="item.quantity" 
              :min="1" 
              controls-position="right"
              style="width: 110px"
              class="premium-input-number"
            />
          </div>
        </div>
        
        <div class="mt-2 text-right text-xs text-indigo-300 flex justify-end gap-3">
          <span v-if="item.product">单件: {{ item.product.unitWeight }}kg</span>
          <span v-if="item.product" class="font-bold text-blue-400">
            小计: {{ (item.product.unitWeight * item.quantity).toFixed(2) }}kg
          </span>
        </div>
      </div>
      
      <!-- Add Button -->
      <el-button 
        type="primary" 
        plain 
        class="w-full border-dashed border-blue-500/50 hover:bg-blue-500/10 h-12"
        @click="addItem"
        :icon="Plus"
      >
        新增商品明细
      </el-button>
    </div>

    <!-- Summary & Order Context Form -->
    <div class="mt-auto bg-[var(--glass-bg-deep)] backdrop-blur rounded-2xl p-4 border border-[var(--el-border-color-light)] space-y-4 shadow-xl">
      <div class="flex justify-between items-end border-b border-[var(--el-border-color-light)] pb-3">
        <span class="text-sm text-gray-400">预计包裹总重:</span>
        <span class="text-2xl font-bold text-blue-400 font-mono">{{ totalWeight.toFixed(2) }} <span class="text-sm text-gray-500">kg</span></span>
      </div>

      <div class="grid grid-cols-2 gap-3 mt-2">
        <div>
          <span class="text-xs text-gray-400 mb-1 block">最早送达</span>
          <el-time-picker
            v-model="formData.windowStartTime"
            format="HH:mm"
            value-format="YYYY-MM-DD HH:mm:00"
            class="w-full premium-picker"
          />
        </div>
        <div>
          <span class="text-xs text-gray-400 mb-1 block">最晚送达</span>
          <el-time-picker
            v-model="formData.windowEndTime"
            format="HH:mm"
            value-format="YYYY-MM-DD HH:mm:00"
            class="w-full premium-picker"
          />
        </div>
      </div>
      
      <div>
        <span class="text-xs text-gray-400 mb-1 block flex justify-between">
          <span>送货位置</span>
          <span v-if="props.longitude" class="text-[10px] text-blue-400 font-mono">
            {{ props.longitude.toFixed(4) }}, {{ props.latitude.toFixed(4) }}
          </span>
        </span>
        <div class="flex gap-2">
          <el-input 
            :model-value="props.address || '点击右侧图标在地图选点'" 
            readonly
            class="premium-input flex-1 pointer-events-none text-xs"
          />
          <el-button type="primary" @click="emit('open-map-picker')" class="border-none shadow-lg shadow-blue-500/30">
            <el-icon><MapLocation /></el-icon>
          </el-button>
        </div>
      </div>

      <div>
        <span class="text-xs text-gray-400 mb-1 block">附加备注</span>
        <el-input 
          v-model="formData.remark" 
          placeholder="例如：生鲜需要冷藏等" 
          class="premium-input w-full"
        />
      </div>

      <el-button 
        type="primary" 
        class="w-full h-12 shadow-[0_0_20px_rgba(59,130,246,0.3)] mt-2"
        :loading="submitting"
        @click="submit"
      >
        确认提交增强订单 <el-icon class="ml-2"><UploadFilled /></el-icon>
      </el-button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted } from 'vue'
import { Plus, Delete, UploadFilled, MapLocation } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { getProductList, submitOrderWithItems } from '@/api/commander'

// Props emitting for map location passing
const props = defineProps({
  longitude: { type: Number, required: true },
  latitude: { type: Number, required: true },
  address: { type: String, default: '' }
})

const emit = defineEmits(['submit-success', 'open-map-picker'])

const submitting = ref(false)
const productOptions = ref<any[]>([])

const orderItems = ref<any[]>([
  { productId: undefined, quantity: 1, product: null }
])

const formData = reactive({
  windowStartTime: '',
  windowEndTime: '',
  remark: ''
})

const totalWeight = computed(() => {
  return orderItems.value.reduce((sum, item) => {
    const weight = item.product ? item.product.unitWeight : 0
    return sum + (weight * item.quantity)
  }, 0)
})

const addItem = () => {
  orderItems.value.push({ productId: undefined, quantity: 1, product: null })
}

const removeItem = (index: number) => {
  orderItems.value.splice(index, 1)
}

const handleProductChange = (productId: number, index: number) => {
  const product = productOptions.value.find(p => p.id === productId)
  orderItems.value[index].product = product || null
}

const loadProducts = async () => {
  try {
    const res: any = await getProductList()
    productOptions.value = res?.data || res || []
  } catch (err) {
    ElMessage.error('无法加载商品库')
  }
}

const submit = async () => {
  // Setup validation
  const validItems = orderItems.value.filter(item => item.productId)
  if (validItems.length === 0) {
    return ElMessage.warning('请至少添加一件商品')
  }

  submitting.value = true
  const payload = {
    items: validItems.map(item => ({
      productId: item.productId,
      quantity: item.quantity
    })),
    windowStartTime: formData.windowStartTime,
    windowEndTime: formData.windowEndTime,
    remark: formData.remark,
    longitude: props.longitude,
    latitude: props.latitude
  }

  try {
    await submitOrderWithItems(payload)
    ElMessage.success('订单及提货明细上报成功！')
    
    // Reset form
    orderItems.value = [{ productId: undefined, quantity: 1, product: null }]
    formData.remark = ''
    formData.windowStartTime = ''
    formData.windowEndTime = ''
    
    emit('submit-success')
  } catch (err) {
    ElMessage.error('提交失败，请重试')
  } finally {
    submitting.value = false
  }
}

onMounted(() => {
  loadProducts()
})
</script>

<style scoped>


:deep(.el-select-dropdown__item.hover), 
:deep(.el-select-dropdown__item:hover) {
  background-color: rgba(59, 130, 246, 0.1);
}
</style>
