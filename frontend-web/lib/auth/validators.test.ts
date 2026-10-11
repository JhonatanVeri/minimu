import { describe, expect, it } from 'vitest'
import { formatMmSs, isValidEmail, passwordChecks, passwordStrength, sanitizeOtp } from './validators'
import { authErrorInfo } from './errors'

describe('isValidEmail', () => {
  it.each(['a@b.co', 'nombre.apellido@colegio.edu.co', ' x@y.org '])('acepta %s', (v) => {
    expect(isValidEmail(v)).toBe(true)
  })
  it.each(['', 'a', 'a@b', 'a@b.', '@b.co', 'a b@c.co', 'a@b.c'])('rechaza "%s"', (v) => {
    expect(isValidEmail(v)).toBe(false)
  })
})

describe('contraseña', () => {
  it('checks: longitud y mezcla de letras y números', () => {
    expect(passwordChecks('abc')).toEqual({ min: false, mix: false })
    expect(passwordChecks('abcdefgh')).toEqual({ min: true, mix: false })
    expect(passwordChecks('abcd1234')).toEqual({ min: true, mix: true })
  })
  it('strength es monótona con la calidad', () => {
    expect(passwordStrength('')).toBe(0)
    expect(passwordStrength('abc')).toBe(0)
    expect(passwordStrength('abcdefgh')).toBeLessThanOrEqual(2)
    expect(passwordStrength('Abcdefg1')).toBeGreaterThan(passwordStrength('abcdefgh'))
    expect(passwordStrength('Abcdefgh1234!')).toBe(4)
  })
  it('una contraseña corta nunca pasa de 1', () => {
    expect(passwordStrength('Ab1!')).toBeLessThanOrEqual(1)
  })
})

describe('sanitizeOtp / formatMmSs', () => {
  it('deja solo dígitos y recorta a 6', () => {
    expect(sanitizeOtp('12a 34-5678')).toBe('123456')
    expect(sanitizeOtp('abc')).toBe('')
    expect(sanitizeOtp('99', 4)).toBe('99')
  })
  it('formatea mm:ss', () => {
    expect(formatMmSs(0)).toBe('00:00')
    expect(formatMmSs(125)).toBe('02:05')
    expect(formatMmSs(600)).toBe('10:00')
    expect(formatMmSs(-5)).toBe('00:00')
  })
})

describe('authErrorInfo', () => {
  const resp = (status: number, data: object) => ({ response: { status, data } })

  it('sin respuesta → network', () => {
    expect(authErrorInfo(new Error('x')).key).toBe('network')
  })
  it('credenciales inválidas con intentos restantes', () => {
    expect(authErrorInfo(resp(401, { code: 'INVALID_CREDENTIALS', attempts_left: 3 }))).toEqual({
      key: 'attemptsLeft',
      values: { count: 3 },
    })
    expect(authErrorInfo(resp(401, { code: 'INVALID_CREDENTIALS', attempts_left: 1 })).key).toBe('attemptsLeftOne')
    expect(authErrorInfo(resp(401, { code: 'INVALID_CREDENTIALS', attempts_left: 4 })).key).toBe('invalidCredentials')
  })
  it('el quinto intento fallido avisa del bloqueo de 15 minutos', () => {
    const r = authErrorInfo(resp(401, { code: 'INVALID_CREDENTIALS', attempts_left: 0, lockout_minutes: 15 }))
    expect(r.locked).toBe(true)
    expect(r.key).toBe('locked')
    expect(r.values).toEqual({ minutes: 15 })
  })
  it('cuenta bloqueada (403) conserva retry_after', () => {
    const r = authErrorInfo(resp(403, { code: 'ACCOUNT_LOCKED', retry_after: 540 }))
    expect(r).toMatchObject({ key: 'locked', locked: true, retryAfter: 540 })
  })
  it('inactiva y OTP inválido', () => {
    expect(authErrorInfo(resp(403, { code: 'ACCOUNT_INACTIVE' })).key).toBe('inactive')
    expect(authErrorInfo(resp(401, { code: 'INVALID_OTP' })).key).toBe('invalidOtp')
  })
  it('respaldo por estado HTTP cuando no hay code (servidor antiguo)', () => {
    expect(authErrorInfo(resp(401, { error: 'x' })).key).toBe('invalidCredentials')
    expect(authErrorInfo(resp(403, { error: 'Cuenta bloqueada temporalmente' })).locked).toBe(true)
    expect(authErrorInfo(resp(403, { error: 'Usuario inactivo' })).key).toBe('inactive')
    expect(authErrorInfo(resp(500, {}), 'resetSend').key).toBe('resetSend')
  })
})
