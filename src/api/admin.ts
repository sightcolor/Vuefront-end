import request from '@/utils/request'

export function getVehiclePage() {
  return request({
    url: '/api/admin/vehicle/page',
    method: 'get'
  })
}

export function getOrderPool() {
  return request({
    url: '/api/admin/order/pool',
    method: 'get'
  })
}

export function triggerAIDispatch(data: any) {
  return request({
    url: '/api/admin/dispatch/trigger-ai',
    method: 'post',
    data
  })
}

export function getDispatchPlan(batchNo: string) {
  return request({
    url: `/api/admin/dispatch/plan/${batchNo}`,
    method: 'get'
  })
}

export function adjustRoutePlan(data: any) {
  return request({
    url: '/api/admin/dispatch/plan/adjust',
    method: 'put',
    data
  })
}
