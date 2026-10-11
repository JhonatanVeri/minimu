'use client'

import { useRef } from 'react'
import { sanitizeOtp } from '@/lib/auth/validators'
import { cn } from '@/lib/utils'

interface OtpInputProps {
  value: string
  onChange: (value: string) => void
  /** Se llama una sola vez cuando se completan todas las casillas. */
  onComplete?: (value: string) => void
  length?: number
  disabled?: boolean
  invalid?: boolean
  autoFocus?: boolean
  /** Etiqueta accesible de cada casilla, p. ej. "Dígito 2 de 6". */
  getLabel: (index: number) => string
}

/**
 * Casillas de código OTP: autoavance al escribir, retroceso con Backspace,
 * flechas, y pegado del código completo (también autocompletado del SO).
 */
export function OtpInput({
  value,
  onChange,
  onComplete,
  length = 6,
  disabled,
  invalid,
  autoFocus,
  getLabel,
}: OtpInputProps) {
  const refs = useRef<(HTMLInputElement | null)[]>([])
  const digits = Array.from({ length }, (_, i) => value[i] ?? '')

  const focus = (i: number) => refs.current[Math.min(Math.max(i, 0), length - 1)]?.focus()

  const commit = (next: string) => {
    const clean = sanitizeOtp(next, length)
    onChange(clean)
    if (clean.length === length) onComplete?.(clean)
    return clean
  }

  const handleChange = (i: number, raw: string) => {
    const typed = sanitizeOtp(raw, length)
    if (!typed) {
      commit(value.slice(0, i) + value.slice(i + 1))
      return
    }
    // Autocompletado del SO o varios dígitos a la vez: reparte desde la casilla i
    const next = commit(value.slice(0, i) + typed + value.slice(i + typed.length))
    focus(Math.min(i + typed.length, length - 1, next.length))
  }

  const handleKeyDown = (i: number, e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Backspace' && !digits[i]) {
      e.preventDefault()
      commit(value.slice(0, Math.max(0, i - 1)) + value.slice(i))
      focus(i - 1)
    } else if (e.key === 'ArrowLeft') {
      e.preventDefault()
      focus(i - 1)
    } else if (e.key === 'ArrowRight') {
      e.preventDefault()
      focus(i + 1)
    }
  }

  const handlePaste = (e: React.ClipboardEvent<HTMLInputElement>) => {
    const pasted = sanitizeOtp(e.clipboardData.getData('text'), length)
    if (!pasted) return
    e.preventDefault()
    const next = commit(pasted)
    focus(Math.min(next.length, length - 1))
  }

  return (
    <div role="group" className="flex justify-center gap-2 sm:gap-3">
      {digits.map((d, i) => (
        <input
          key={i}
          ref={(el) => {
            refs.current[i] = el
          }}
          value={d}
          inputMode="numeric"
          autoComplete={i === 0 ? 'one-time-code' : 'off'}
          maxLength={length}
          disabled={disabled}
          autoFocus={autoFocus && i === 0}
          aria-label={getLabel(i)}
          aria-invalid={invalid ? true : undefined}
          onChange={(e) => handleChange(i, e.target.value)}
          onKeyDown={(e) => handleKeyDown(i, e)}
          onPaste={handlePaste}
          onFocus={(e) => e.target.select()}
          className={cn(
            'size-12 rounded-md border border-input bg-white/60 text-center text-xl font-bold text-foreground outline-none transition-colors focus-visible:border-ring focus-visible:ring-2 focus-visible:ring-ring disabled:opacity-60 sm:h-14 sm:w-12 dark:bg-white/5',
            d && 'border-primary/60 bg-primary/10',
            invalid && 'border-destructive'
          )}
        />
      ))}
    </div>
  )
}
