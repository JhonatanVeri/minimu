'use client'

import { useId, useState } from 'react'
import { ChevronDown, Eye, EyeOff, type LucideIcon } from 'lucide-react'
import { cn } from '@/lib/utils'

interface AuthFieldProps extends Omit<React.ComponentProps<'input'>, 'size'> {
  label: string
  icon?: LucideIcon
  /** Mensaje de error en línea (también marca aria-invalid). */
  error?: string
  hint?: string
  /** Solo para type="password": textos accesibles del botón mostrar/ocultar. */
  showLabel?: string
  hideLabel?: string
}

/** Campo con etiqueta, ícono, error en línea y (para contraseñas) ver/ocultar. */
export function AuthField({
  label,
  icon: Icon,
  error,
  hint,
  showLabel,
  hideLabel,
  type = 'text',
  className,
  id,
  ...props
}: AuthFieldProps) {
  const autoId = useId()
  const inputId = id ?? autoId
  const describedBy = error ? `${inputId}-error` : hint ? `${inputId}-hint` : undefined
  const isPassword = type === 'password'
  const [visible, setVisible] = useState(false)

  return (
    <div className="flex flex-col gap-1.5">
      <label htmlFor={inputId} className="text-sm font-semibold text-foreground">
        {label}
      </label>
      <div className="relative">
        {Icon && (
          <Icon
            aria-hidden
            className="pointer-events-none absolute top-1/2 left-3.5 size-[18px] -translate-y-1/2 text-muted-foreground"
          />
        )}
        <input
          id={inputId}
          type={isPassword && visible ? 'text' : type}
          aria-invalid={error ? true : undefined}
          aria-describedby={describedBy}
          className={cn(
            'h-12 w-full rounded-md border border-input bg-white/60 px-4 text-base text-foreground outline-none transition-colors placeholder:text-muted-foreground/80 focus-visible:border-ring focus-visible:ring-2 focus-visible:ring-ring disabled:opacity-60 aria-[invalid=true]:border-destructive aria-[invalid=true]:focus-visible:ring-destructive dark:bg-white/5',
            Icon && 'pl-11',
            isPassword && 'pr-12',
            className
          )}
          {...props}
        />
        {isPassword && (
          <button
            type="button"
            onClick={() => setVisible((v) => !v)}
            aria-label={visible ? hideLabel : showLabel}
            aria-pressed={visible}
            className="absolute top-1/2 right-1.5 flex size-10 -translate-y-1/2 items-center justify-center rounded-sm text-muted-foreground transition-colors hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
          >
            {visible ? <EyeOff className="size-[18px]" /> : <Eye className="size-[18px]" />}
          </button>
        )}
      </div>
      {error ? (
        <p id={`${inputId}-error`} role="alert" className="text-sm font-medium text-destructive">
          {error}
        </p>
      ) : hint ? (
        <p id={`${inputId}-hint`} className="text-sm text-muted-foreground">
          {hint}
        </p>
      ) : null}
    </div>
  )
}

interface AuthSelectProps extends Omit<React.ComponentProps<'select'>, 'size'> {
  label: string
  icon?: LucideIcon
  error?: string
}

/** Select nativo con estilo glass (accesible por defecto en móvil y teclado). */
export function AuthSelect({ label, icon: Icon, error, className, id, children, ...props }: AuthSelectProps) {
  const autoId = useId()
  const selectId = id ?? autoId
  return (
    <div className="flex flex-col gap-1.5">
      <label htmlFor={selectId} className="text-sm font-semibold text-foreground">
        {label}
      </label>
      <div className="relative">
        {Icon && (
          <Icon
            aria-hidden
            className="pointer-events-none absolute top-1/2 left-3.5 size-[18px] -translate-y-1/2 text-muted-foreground"
          />
        )}
        <select
          id={selectId}
          aria-invalid={error ? true : undefined}
          aria-describedby={error ? `${selectId}-error` : undefined}
          className={cn(
            'h-12 w-full appearance-none rounded-md border border-input bg-white/60 px-4 pr-10 text-base text-foreground outline-none transition-colors focus-visible:border-ring focus-visible:ring-2 focus-visible:ring-ring disabled:opacity-60 aria-[invalid=true]:border-destructive dark:bg-white/5',
            Icon && 'pl-11',
            className
          )}
          {...props}
        >
          {children}
        </select>
        <ChevronDown
          aria-hidden
          className="pointer-events-none absolute top-1/2 right-3.5 size-4 -translate-y-1/2 text-muted-foreground"
        />
      </div>
      {error && (
        <p id={`${selectId}-error`} role="alert" className="text-sm font-medium text-destructive">
          {error}
        </p>
      )}
    </div>
  )
}
