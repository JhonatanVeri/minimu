/**
 * Archivo:      lib/api/auth.service.ts
 * Descripción:  Servicio de autenticación. Expone métodos para login, logout,
 *               setup y verificación de 2FA, y recuperación
 *               de contraseña. Todos los métodos delegan en apiClient.
 * Autor:        Jhonatan Felipe Vera Rico
 * Creado:       2026-05-25
 * Modificado:   2026-05-25
 * Dependencias: lib/api/client.ts
 */
import { apiClient, sessionClient } from './client'

export const authService = {
  login: async (email: string, password: string) => {
    const { data } = await apiClient.post('/auth/login/', { email, password })
    return data
  },

  logout: async () => {
    const { data } = await sessionClient.post('/auth/logout/', {})
    return data
  },

  setup2fa: async (userId: string) => {
    const { data } = await apiClient.post('/auth/2fa/setup/', { user_id: userId })
    return data
  },

  verify2fa: async (userId: string, code: string) => {
    const { data } = await sessionClient.post('/auth/2fa/verify/', { user_id: userId, code })
    return data
  },
}