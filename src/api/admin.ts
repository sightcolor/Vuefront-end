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
export function getVehiclePage() {
  return request({
    url: '/api/admin/vehicle/page',
    method: 'get'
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
    data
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
