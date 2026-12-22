/**
 * Archivo:      stores/auth.store.ts
 * Descripción:  Store global de autenticación con Zustand + persist. Guarda el
 *               usuario autenticado, la institución activa y los tokens JWT en
 *               localStorage bajo la clave "minimu-auth". Es la fuente de verdad
 *               para todos los layouts y el interceptor Axios.
 * Autor:        Jhonatan Felipe Vera Rico
 * Creado:       2026-05-25
 * Modificado:   2026-05-25
 * Dependencias: zustand, zustand/middleware
 */
import { create } from 'zustand'
import { persist } from 'zustand/middleware'

interface Institution {
  id: string
  name: string
  logo_url: string | null
  primary_color: string
  secondary_color: string
  grading_min: number
  grading_max: number
  period_mode: string
  status: string
}

interface User {
  id: string
  name: string
  email: string
  role: string
  language?: 'es' | 'en' | 'fr' | 'pt'
  theme?: 'light' | 'dark' | 'system'
}

interface AuthState {
  user: User | null
  institution: Institution | null
  accessToken: string | null
  refreshToken: string | null
  isAuthenticated: boolean
  setAuth: (user: User, accessToken: string, refreshToken: string) => void
  setInstitution: (institution: Institution) => void
  logout: () => void
}

export const useAuthStore = create<AuthState>()(
  persist(
    (set) => ({
      user: null,
      institution: null,
      accessToken: null,
      refreshToken: null,
      isAuthenticated: false,

      setAuth: (user, accessToken, refreshToken) =>
        set({ user, accessToken, refreshToken, isAuthenticated: true }),

      setInstitution: (institution) =>
        set({ institution }),

      logout: () =>
        set({
          user: null,
          institution: null,
          accessToken: null,
          refreshToken: null,
          isAuthenticated: false,
        }),
    }),
    {
      name: 'minimu-auth',
      partialize: (state) => ({
        user: state.user,
        institution: state.institution,
        accessToken: state.accessToken,
        refreshToken: state.refreshToken,
        isAuthenticated: state.isAuthenticated,
      }),
    }
  )
)
