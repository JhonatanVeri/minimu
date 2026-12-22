/**
 * Convierte un error de la API de autenticación en una clave de traducción
 * (namespace `auth.errors`) más sus valores. Usa el `code` estable del backend
 * y, como respaldo, el estado HTTP; nunca muestra el texto crudo del servidor.
 */
export interface ApiErrorLike {
  response?: {
    status?: number
    data?: {
      code?: string
      error?: string
      attempts_left?: number
      lockout_minutes?: number
      retry_after?: number
    }
  }
}

export interface AuthErrorInfo {
  key: string
  values?: Record<string, string | number>
  /** Cuenta bloqueada: la UI debe mostrar el aviso destacado de bloqueo. */
  locked?: boolean
  /** Segundos restantes del bloqueo, si el servidor los informó. */
  retryAfter?: number
}

export function authErrorInfo(err: unknown, fallback = 'generic'): AuthErrorInfo {
  const e = err as ApiErrorLike
  if (!e?.response) return { key: 'network' }
  const { status, data } = e.response
  const code = data?.code

  switch (code) {
    case 'ACCOUNT_LOCKED':
      return {
        key: 'locked',
        values: { minutes: data?.lockout_minutes ?? 15 },
        locked: true,
        retryAfter: data?.retry_after,
      }
    case 'ACCOUNT_INACTIVE':
      return { key: 'inactive' }
    case 'INVALID_OTP':
      return { key: 'invalidOtp' }
    case 'INVALID_CREDENTIALS': {
      const left = data?.attempts_left
      if (left === 0) {
        return { key: 'locked', values: { minutes: data?.lockout_minutes ?? 15 }, locked: true }
      }
      if (typeof left === 'number' && left <= 3) {
        return left === 1 ? { key: 'attemptsLeftOne' } : { key: 'attemptsLeft', values: { count: left } }
      }
      return { key: 'invalidCredentials' }
    }
  }

  if (status === 401) return { key: 'invalidCredentials' }
  if (status === 403) {
    return /bloquead/i.test(data?.error ?? '')
      ? { key: 'locked', values: { minutes: 15 }, locked: true, retryAfter: data?.retry_after }
      : { key: 'inactive' }
  }
  return { key: fallback }
}
