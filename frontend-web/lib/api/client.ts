/**
 * Archivo:      lib/api/client.ts
 * Descripción:  Instancia global de Axios preconfigurada para el API de MINIMU.
 *               El interceptor de request inyecta el Bearer token desde el store.
 *               El interceptor de response captura 401, intenta renovar el
 *               refresh token y reintenta la petición original; si falla,
 *               redirige al login.
 * Autor:        Jhonatan Felipe Vera Rico
 * Creado:       2026-05-25
 * Modificado:   2026-05-25
 * Dependencias: axios, stores/auth.store
 */
import axios from 'axios'
import { useAuthStore } from '@/stores/auth.store'

const API_URL = process.env.NEXT_PUBLIC_API_URL || 'http://127.0.0.1:8000/api'

export const apiClient = axios.create({
  baseURL: API_URL,
  headers: {
    'Content-Type': 'application/json',
  },
})

// Interceptor — agrega el token en cada request
apiClient.interceptors.request.use((config) => {
  const token = useAuthStore.getState().accessToken
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})

// Las pantallas muestran "sin datos" cuando una carga falla: se avisa aparte para no confundir
export const LOAD_ERROR_EVENT = 'minimu:load-error'
apiClient.interceptors.response.use(undefined, (error) => {
  const status = error.response?.status
  const failed = !error.response || status === 403 || status >= 500
  if (typeof window !== 'undefined' && error.config?.method === 'get' && failed) {
    window.dispatchEvent(new Event(LOAD_ERROR_EVENT))
  }
  return Promise.reject(error)
})

// Interceptor — refresca el token si expira (401)
apiClient.interceptors.response.use(
  (response) => response,
  async (error) => {
    const original = error.config

    // Un 401 en un endpoint de autenticación (login, OTP, recuperación) significa
    // "credenciales/código incorrectos", no "sesión expirada": no hay nada que
    // renovar ni que redirigir, y la pantalla debe poder mostrar el error.
    const isAuthEndpoint = /\/auth\/(login|2fa|password|refresh)\//.test(original?.url ?? '')

    if (error.response?.status === 401 && !original._retry && !isAuthEndpoint) {
      original._retry = true

      const refreshToken = useAuthStore.getState().refreshToken

      if (!refreshToken) {
        useAuthStore.getState().logout()
        window.location.href = '/login'
        return Promise.reject(error)
      }

      try {
        const { data } = await axios.post(`${API_URL}/auth/refresh/`, {
          refresh: refreshToken,
        })

        const store = useAuthStore.getState()
        store.setAuth(store.user!, data.access, refreshToken)

        original.headers.Authorization = `Bearer ${data.access}`
        return apiClient(original)
      } catch {
        useAuthStore.getState().logout()
        window.location.href = '/login'
        return Promise.reject(error)
      }
    }

    return Promise.reject(error)
  }
)