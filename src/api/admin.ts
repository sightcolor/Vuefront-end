import request from '@/utils/request'

/**
 * 获取待审核团长列表
 */
export function getPendingCommanders() {
  return request({
    url: '/api/admin/commander/pending',
    method: 'get'
  })
}

/**
 * 审核通过团长申请
 * @param id 团长ID
 */
export function approveCommander(id: number) {
  return request({
    url: `/api/admin/commander/approve/${id}`,
    method: 'post'
  })
}

/**
 * 驳回团长申请
 * @param id 团长ID
 */
export function rejectCommander(id: number) {
  return request({
    url: `/api/admin/commander/reject/${id}`,
    method: 'post'
  })
}

/**
 * 管理员注册新管理员 (仅限ID < 10的管理员)
 */
export function registerAdmin(data: any) {
  return request({
    url: '/api/admin/sys-admin',
    method: 'post',
    data
  })
}

/**
 * 车辆资源分页查询
 */
export function getVehiclePage(params: any) {
  return request({
    url: '/api/admin/vehicle/page',
    method: 'get',
    params
  })
}

/**
 * 获取车辆详情
 */
export function getVehicleDetail(id: number) {
  return request({
    url: `/api/admin/vehicle/${id}`,
    method: 'get'
  })
}

/**
 * 新增车辆
 */
export function addVehicle(data: any) {
  return request({
    url: '/api/admin/vehicle',
    method: 'post',
    data
  })
}

/**
 * 修改车辆
 */
export function updateVehicle(data: any) {
  return request({
    url: '/api/admin/vehicle',
    method: 'put',
    data
  })
}

/**
 * 删除车辆
 */
export function deleteVehicle(id: number) {
  return request({
    url: `/api/admin/vehicle/${id}`,
    method: 'delete'
  })
}

/**
 * 订单池聚合查询
 */
export function getOrderPool() {
  return request({
    url: '/api/admin/order/pool',
    method: 'get'
  })
}

/**
 * 触发 AI 算法调度 (一键派单)
 */
export function triggerAIDispatch(data: any) {
  return request({
    url: '/api/admin/dispatch/trigger-ai',
    method: 'post',
    data,
    timeout: 30000 // Configure extended timeout (30s) due to Python model computation time
  })
}

/**
 * 调度批次路线结果查询 (用于地图可视化)
 * @param batchNo 批次号 (作为路径参数以匹配最新后端文档)
 */
export function getDispatchPlan(batchNo: string) {
  return request({
    url: `/api/admin/dispatch/plan/${batchNo}`,
    method: 'get'
  })
}

/**
 * 路线人工微调 (手动拖拽更新顺序)
 */
export function adjustRoutePlan(data: any) {
  return request({
    url: '/api/admin/dispatch/plan/adjust',
    method: 'put',
    data
  })
}

/**
 * 获取仓库起点信息
 */
export function getDepot() {
  return request({
    url: '/api/admin/depot',
    method: 'get'
  })
}

/**
 * 更新仓库起点信息
 */
export function updateDepot(data: any) {
  return request({
    url: '/api/admin/depot',
    method: 'post',
    data
  })
}
/**
 * 历史订单分页查询 (管理员用)
 */
export function getOrderPage(params: any) {
  return request({
    url: '/api/admin/order/page',
    method: 'get',
    params
  })
}

/**
 * 获取商品列表 (分页)
 */
export function getProductPage(params: any) {
  return request({
    url: '/api/admin/product/page',
    method: 'get',
    params
  })
}

/**
 * 新增商品
 */
export function addProduct(data: any) {
  return request({
    url: '/api/admin/product',
    method: 'post',
    data
  })
}

/**
 * 修改商品
 */
export function updateProduct(data: any) {
  return request({
    url: '/api/admin/product',
    method: 'put',
    data
  })
}

/**
 * 删除商品
 */
export function deleteProduct(id: number) {
  return request({
    url: `/api/admin/product/${id}`,
    method: 'delete'
  })
}

/**
 * 获取系统操作审计日志 (分页)
 */
export function getSysLogPage(params: any) {
  return request({
    url: '/api/admin/log/page',
    method: 'get',
    params
  })
}

/**
 * 获取配送异常列表 (分页)
 */
export function getExceptionPage(params: any) {
  return request({
    url: '/api/delivery-exception/page',
    method: 'get',
    params
  })
}

/**
 * 更新异常处理状态
 */
export function updateExceptionStatus(id: number, status: number) {
  return request({
    url: `/api/delivery-exception/handle/${id}`,
    method: 'put'
  })
}
