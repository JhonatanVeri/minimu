/** Validadores de formularios de autenticación (puros, sin React). */

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/

export function isValidEmail(value: string): boolean {
  return EMAIL_RE.test(value.trim())
}

export const PASSWORD_MIN = 8

export interface PasswordChecks {
  min: boolean
  mix: boolean
}

export function passwordChecks(pw: string): PasswordChecks {
  return {
    min: pw.length >= PASSWORD_MIN,
    mix: /[A-Za-z]/.test(pw) && /\d/.test(pw),
  }
}

/** 0 (muy débil) … 4 (excelente). Solo orientativo: la regla dura es PASSWORD_MIN. */
export function passwordStrength(pw: string): 0 | 1 | 2 | 3 | 4 {
  if (!pw) return 0
  let score = 0
  if (pw.length >= PASSWORD_MIN) score++
  if (pw.length >= 12) score++
  if (/[a-z]/.test(pw) && /[A-Z]/.test(pw)) score++
  if (/\d/.test(pw) && /[A-Za-z]/.test(pw)) score++
  if (/[^A-Za-z0-9]/.test(pw)) score++
  if (pw.length < PASSWORD_MIN) return score > 1 ? 1 : 0
  return Math.min(4, score) as 0 | 1 | 2 | 3 | 4
}

/** Solo dígitos, recortado a `length`. */
export function sanitizeOtp(raw: string, length = 6): string {
  return raw.replace(/\D/g, '').slice(0, length)
}

/** 125 → "02:05" */
export function formatMmSs(totalSeconds: number): string {
  const s = Math.max(0, Math.floor(totalSeconds))
  const m = Math.floor(s / 60).toString().padStart(2, '0')
  const r = (s % 60).toString().padStart(2, '0')
  return `${m}:${r}`
}
