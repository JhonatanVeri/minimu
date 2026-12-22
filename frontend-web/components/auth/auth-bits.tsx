'use client'

import Image from 'next/image'
import { Check, Loader2, ShieldAlert, X } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { cn } from '@/lib/utils'

export function AuthLogo({ alt, tagline }: { alt: string; tagline?: string }) {
  return (
    <div className="mb-6 flex flex-col items-center gap-2 text-center">
      <Image src="/logo.png" alt={alt} width={180} height={134} priority className="h-auto w-36 sm:w-40" />
      {tagline && (
        <p className="text-[11px] font-bold tracking-[0.16em] text-muted-foreground uppercase">{tagline}</p>
      )}
    </div>
  )
}

/** Botón de envío de formularios con estado de carga. */
export function SubmitButton({
  loading,
  loadingLabel,
  children,
  disabled,
  ...props
}: React.ComponentProps<typeof Button> & { loading?: boolean; loadingLabel?: string }) {
  return (
    <Button
      type="submit"
      size="lg"
      className="w-full"
      disabled={disabled || loading}
      aria-busy={loading || undefined}
      {...props}
    >
      {loading && <Loader2 className="size-4 animate-spin" aria-hidden />}
      {loading ? loadingLabel ?? children : children}
    </Button>
  )
}

/** Mensaje de error de formulario (anunciado a lectores de pantalla). */
export function FormError({ children }: { children?: React.ReactNode }) {
  if (!children) return null
  return (
    <div
      role="alert"
      className="flex items-start gap-2 rounded-md border border-destructive/30 bg-destructive/10 px-3.5 py-3 text-sm font-medium text-destructive"
    >
      <X className="mt-0.5 size-4 shrink-0" aria-hidden />
      <span>{children}</span>
    </div>
  )
}

/** Aviso destacado del bloqueo temporal de la cuenta (5 intentos → 15 min). */
export function LockoutNotice({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <div
      role="alert"
      className="flex items-start gap-3 rounded-md border border-warning/40 bg-warning/10 px-4 py-3.5 text-warning"
    >
      <ShieldAlert className="mt-0.5 size-5 shrink-0" aria-hidden />
      <div className="flex flex-col gap-0.5 text-sm">
        <strong className="font-bold">{title}</strong>
        <span className="font-medium">{children}</span>
      </div>
    </div>
  )
}

/** Lista de reglas con check (contraseña nueva). */
export function RuleList({ rules }: { rules: { ok: boolean; label: string }[] }) {
  return (
    <ul className="flex flex-col gap-1.5" aria-live="polite">
      {rules.map((r) => (
        <li
          key={r.label}
          className={cn(
            'flex items-center gap-2 text-sm',
            r.ok ? 'font-medium text-success' : 'text-muted-foreground'
          )}
        >
          <span
            aria-hidden
            className={cn(
              'flex size-4 items-center justify-center rounded-full border',
              r.ok ? 'border-success bg-success text-white dark:text-black' : 'border-input'
            )}
          >
            {r.ok && <Check className="size-3" strokeWidth={3} />}
          </span>
          <span>{r.label}</span>
        </li>
      ))}
    </ul>
  )
}

/** Barra de seguridad de contraseña (0–4). */
export function StrengthMeter({ score, label, text }: { score: number; label: string; text: string }) {
  const colors = ['bg-destructive', 'bg-destructive', 'bg-warning', 'bg-primary', 'bg-success']
  return (
    <div className="flex flex-col gap-1.5">
      <div className="flex items-center justify-between text-xs font-semibold text-muted-foreground">
        <span>{label}</span>
        <span>{text}</span>
      </div>
      <div
        role="progressbar"
        aria-valuemin={0}
        aria-valuemax={4}
        aria-valuenow={score}
        aria-label={label}
        className="flex h-1.5 gap-1"
      >
        {[0, 1, 2, 3].map((i) => (
          <div
            key={i}
            className={cn('flex-1 rounded-full bg-foreground/10', i < score && colors[score])}
          />
        ))}
      </div>
    </div>
  )
}

/** Barra de progreso numerada de los pasos del registro. */
export function Stepper({
  steps,
  current,
  counter,
}: {
  steps: string[]
  current: number
  counter: string
}) {
  return (
    <nav aria-label={counter} className="mb-6">
      <ol className="flex items-center">
        {steps.map((label, i) => {
          const n = i + 1
          const state = n < current ? 'done' : n === current ? 'active' : 'pending'
          return (
            <li key={label} className="flex flex-1 items-center last:flex-none" aria-current={state === 'active' ? 'step' : undefined}>
              <div className="flex flex-col items-center gap-1">
                <span
                  className={cn(
                    'flex size-8 items-center justify-center rounded-full text-xs font-bold transition-colors',
                    state === 'done' && 'bg-primary text-primary-foreground',
                    state === 'active' && 'bg-primary text-primary-foreground ring-4 ring-accent/40',
                    state === 'pending' && 'bg-foreground/10 text-muted-foreground'
                  )}
                >
                  {state === 'done' ? <Check className="size-4" aria-hidden /> : n}
                </span>
                <span
                  className={cn(
                    'hidden text-[11px] font-semibold sm:block',
                    state === 'active' ? 'text-foreground' : 'text-muted-foreground'
                  )}
                >
                  {label}
                </span>
              </div>
              {i < steps.length - 1 && (
                <div
                  aria-hidden
                  className={cn('mx-2 mb-0 h-0.5 flex-1 rounded-full sm:mb-5', n < current ? 'bg-primary' : 'bg-foreground/10')}
                />
              )}
            </li>
          )
        })}
      </ol>
      <p className="mt-2 text-center text-xs font-semibold text-muted-foreground sm:hidden">{counter}</p>
    </nav>
  )
}
