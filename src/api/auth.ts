import request from '@/utils/request'

export function login(data: any) {
  return request({
    url: '/api/auth/login',
    method: 'post',
    data
  })
}

export function register(data: any) {
  return request({
    url: '/api/auth/register',
    method: 'post',
    data
  })
}

