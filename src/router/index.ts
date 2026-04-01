import { createRouter, createWebHistory } from 'vue-router'
import type { RouteRecordRaw } from 'vue-router'

const routes: Array<RouteRecordRaw> = [
  {
    path: '/',
    redirect: '/login'
  },
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/Login.vue'),
    meta: { title: 'User Login' }
  },
  {
    path: '/commander',
    name: 'Commander',
    component: () => import('@/views/Commander/index.vue'),
    meta: { title: 'Commander Portal' }
  },
  {
    path: '/admin',
    name: 'AdminDashboard',
    component: () => import('@/views/Admin/AdminDashboard.vue'),
    meta: { title: 'Dispatch Center' }
  },
  {
    path: '/admin/vehicle',
    name: 'VehicleManagement',
    component: () => import('@/views/Admin/VehicleManagement.vue'),
    meta: { title: 'Vehicle Resource Management' }
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.beforeEach((to, _from, next) => {
  document.title = (to.meta.title as string) || 'Logistics System'
  next()
})

export default router
