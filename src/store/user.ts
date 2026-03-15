import { defineStore } from 'pinia'
import { ref } from 'vue'

export const useUserStore = defineStore('user', () => {
  const token = ref(localStorage.getItem('token') || '')
  const role = ref(localStorage.getItem('role') || '') // ADMIN or COMMANDER
  const userId = ref(Number(localStorage.getItem('userId')) || 0)
  const longitude = ref(Number(localStorage.getItem('longitude')) || 121.4737)
  const latitude = ref(Number(localStorage.getItem('latitude')) || 31.2304)

  const setToken = (newToken: string) => {
    token.value = newToken
    localStorage.setItem('token', newToken)
  }

  const setLocation = (lng: number, lat: number) => {
    longitude.value = lng || 121.4737
    latitude.value = lat || 31.2304
    localStorage.setItem('longitude', (lng || 121.4737).toString())
    localStorage.setItem('latitude', (lat || 31.2304).toString())
  }

  const setRole = (newRole: string) => {
    role.value = newRole
    localStorage.setItem('role', newRole)
  }

  const setUserId = (id: number) => {
    userId.value = id
    localStorage.setItem('userId', id.toString())
  }

  const logout = () => {
    token.value = ''
    role.value = ''
    userId.value = 0
    longitude.value = 121.4737
    latitude.value = 31.2304
    localStorage.removeItem('token')
    localStorage.removeItem('role')
    localStorage.removeItem('userId')
    localStorage.removeItem('longitude')
    localStorage.removeItem('latitude')
  }

  return { token, role, userId, longitude, latitude, setToken, setRole, setUserId, setLocation, logout }
})
