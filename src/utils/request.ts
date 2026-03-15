import axios from 'axios'
import type { AxiosInstance, InternalAxiosRequestConfig, AxiosResponse } from 'axios'
import { ElMessage } from 'element-plus'

// Define the standard response structure based on the Java API spec
export interface Result<T = any> {
  code: number
  message: string
  data: T
}

const service: AxiosInstance = axios.create({
  baseURL: import.meta.env.VITE_API_URL || '', // Empty to use proxy
  timeout: 10000,
  headers: {
    'X-Requested-With': 'XMLHttpRequest' // Helps avoid native browser auth dialogs
  }
})

// Request interceptor
service.interceptors.request.use(
  (config: InternalAxiosRequestConfig) => {
    const token = localStorage.getItem('token')
    if (token && token !== 'undefined') {
      config.headers['Authorization'] = `Bearer ${token}`
    }
    return config
  },
  (error) => {
    return Promise.reject(error)
  }
)

// Response interceptor
service.interceptors.response.use(
  (response: AxiosResponse<Result>) => {
    const res = response.data
    // 200 means success
    if (res.code === 200) {
      return res.data
    } else {
      ElMessage.error(res.message || '业务执行错误')
      if (res.code === 401) {
        handleUnauthorized()
      }
      return Promise.reject(new Error(res.message || 'Error'))
    }
  },
  (error) => {
    console.error('Network/Server Error:', error)
    
    // Handle HTTP status errors (like 401 Unauthorized via HTTP header)
    if (error.response) {
      if (error.response.status === 401) {
        handleUnauthorized()
        ElMessage.error('登录状态已过期，请重新登录')
      } else {
        ElMessage.error(error.response.data?.message || `服务器错误: ${error.response.status}`)
      }
    } else {
      ElMessage.error(error.message || '网络连接失败，请检查后端服务是否启动')
    }
    return Promise.reject(error)
  }
)

function handleUnauthorized() {
  localStorage.removeItem('token')
  localStorage.removeItem('role')
  if (window.location.pathname !== '/login') {
    window.location.href = '/login'
  }
}

export default service

