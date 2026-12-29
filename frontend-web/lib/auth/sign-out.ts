import { authService } from '@/lib/api/auth.service'
import { useAuthStore } from '@/stores/auth.store'

/** Revoca el refresh token en el servidor y borra la sesión local, pase lo que pase. */
export async function signOut(): Promise<void> {
  const { refreshToken, logout } = useAuthStore.getState()
  try {
    if (refreshToken) await authService.logout(refreshToken)
  } catch {
    // sin red o token ya vencido: igual se sale
  } finally {
    logout()
    window.location.href = '/login'
  }
}
