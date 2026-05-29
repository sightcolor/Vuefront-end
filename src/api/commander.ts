import request from '@/utils/request'

export function submitOrder(data: any) {
  return request({
    url: '/api/commander/order',
    method: 'post',
    data
  })
}

export function getOrderPage(params: any) {
  return request({
    url: '/api/commander/order/page',
    method: 'get',
    params
  })
}

export function submitOrderWithItems(data: any) {
  return request({
    url: '/api/commander/order/with-items',
    method: 'post',
    data
  })
}

export function getProductList() {
  return request({
    url: '/api/commander/product/list',
    method: 'get'
  })
}
