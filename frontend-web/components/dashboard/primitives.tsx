'use client'

import Link from 'next/link'
import { useTranslations } from 'next-intl'
import { AlertTriangle, ChevronRight, type LucideIcon } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Skeleton } from '@/components/ui/skeleton'
import { cn } from '@/lib/utils'

export type Tone = 'gold' | 'green' | 'blue' | 'rose' | 'violet'

const TONES: Record<Tone, string> = {
  gold: 'bg-accent/20 text-ring',
  green: 'bg-success/15 text-success',
  blue: 'bg-info/15 text-info',
  rose: 'bg-destructive/10 text-destructive',
  violet: 'bg-primary/15 text-primary',
}

/** Contenedor de una página ya migrada: aplica el reset local (.tw-scope) al contenido. */
export function PageContainer({ children }: { children: React.ReactNode }) {
  return <div className="tw-scope">{children}</div>
}

/** Cabecera de página: título (h1), subtítulo y acciones a la derecha. */
export function PageHeader({
  title,
  subtitle,
  accent,
  actions,
}: {
  title: string
  /** Fragmento del título que se resalta (p. ej. el nombre). */
  accent?: string
  subtitle?: string
  actions?: React.ReactNode
}) {
  return (
    <header className="mb-6 flex flex-wrap items-end justify-between gap-3">
      <div className="min-w-0">
        <h1 className="text-2xl font-extrabold tracking-tight text-foreground sm:text-3xl">
          {title}
          {accent && <span className="text-ring"> {accent}</span>}
        </h1>
        {subtitle && <p className="mt-1 text-sm text-muted-foreground">{subtitle}</p>}
      </div>
      {actions}
    </header>
  )
}

/** Tarjeta de métrica; enlaza a la sección si se pasa `href`. */
export function StatCard({
  label,
  value,
  hint,
  icon: Icon,
  tone = 'gold',
  href,
  loading,
}: {
  label: string
  value: React.ReactNode
  hint?: string
  icon: LucideIcon
  tone?: Tone
  href?: string
  loading?: boolean
}) {
  const body = (
    <>
      <div className="flex items-center justify-between">
        <span className={cn('flex size-11 items-center justify-center rounded-md', TONES[tone])}>
          <Icon className="size-5" aria-hidden />
        </span>
        {href && <ChevronRight className="size-4 text-muted-foreground transition-transform group-hover:translate-x-0.5" aria-hidden />}
      </div>
      <div className="mt-4 min-h-9 text-3xl font-extrabold tracking-tight text-foreground">
        {loading ? <Skeleton className="h-8 w-16" /> : value}
      </div>
      <div className="mt-1 text-sm font-semibold text-foreground">{label}</div>
      {hint && <div className="text-xs text-muted-foreground">{hint}</div>}
    </>
  )
  const cls = 'glass group block rounded-lg p-4 sm:p-5'
  return href ? (
    <Link
      href={href}
      className={cn(cls, 'glass-interactive outline-none focus-visible:ring-2 focus-visible:ring-ring')}
      aria-label={loading ? label : `${label}: ${typeof value === 'object' ? '' : value}`}
    >
      {body}
    </Link>
  ) : (
    <div className={cls}>{body}</div>
  )
}

/** Grid responsivo de métricas. */
export function StatGrid({ children }: { children: React.ReactNode }) {
  return <div className="mb-6 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">{children}</div>
}

/** Panel glass con título (h2) y acción opcional. */
export function Panel({
  title,
  action,
  children,
  className,
}: {
  title: string
  action?: React.ReactNode
  children: React.ReactNode
  className?: string
}) {
  return (
    <section className={cn('glass rounded-lg p-4 sm:p-5', className)}>
      <div className="mb-3 flex items-center justify-between gap-2">
        <h2 className="text-base font-bold text-foreground">{title}</h2>
        {action}
      </div>
      {children}
    </section>
  )
}

export function PanelLink({ href, children }: { href: string; children: React.ReactNode }) {
  return (
    <Link
      href={href}
      className="inline-flex min-h-9 items-center gap-1 rounded-sm px-2 text-sm font-semibold text-primary underline-offset-4 hover:underline focus-visible:ring-2 focus-visible:ring-ring"
    >
      {children}
      <ChevronRight className="size-4" aria-hidden />
    </Link>
  )
}

/** Fila etiqueta/valor (resúmenes). */
export function InfoRow({ label, value, loading }: { label: string; value: React.ReactNode; loading?: boolean }) {
  return (
    <div className="flex items-center justify-between gap-3 border-b border-foreground/10 py-2.5 text-sm last:border-b-0">
      <dt className="text-muted-foreground">{label}</dt>
      <dd className="font-bold text-foreground">{loading ? <Skeleton className="h-4 w-12" /> : value}</dd>
    </div>
  )
}

/** Lista de enlaces de acción rápida. */
export function QuickActions({ items }: { items: { label: string; href: string }[] }) {
  return (
    <ul className="grid gap-2 sm:grid-cols-2">
      {items.map((q) => (
        <li key={q.href + q.label}>
          <Link
            href={q.href}
            className="glass-flat flex min-h-11 items-center justify-between gap-2 rounded-md px-4 text-sm font-semibold text-foreground outline-none transition-colors hover:bg-foreground/5 focus-visible:ring-2 focus-visible:ring-ring"
          >
            {q.label}
            <ChevronRight className="size-4 text-muted-foreground" aria-hidden />
          </Link>
        </li>
      ))}
    </ul>
  )
}

export function EmptyState({
  icon: Icon,
  title,
  description,
  action,
}: {
  icon: LucideIcon
  title: string
  description?: string
  action?: React.ReactNode
}) {
  return (
    <div className="flex flex-col items-center gap-2 px-4 py-8 text-center">
      <span className="flex size-14 items-center justify-center rounded-lg bg-foreground/5 text-muted-foreground">
        <Icon className="size-7" aria-hidden />
      </span>
      <p className="text-sm font-bold text-foreground">{title}</p>
      {description && <p className="max-w-xs text-sm text-muted-foreground">{description}</p>}
      {action}
    </div>
  )
}

/** Error de carga con botón de reintento. */
export function ErrorState({ message, onRetry }: { message?: string; onRetry: () => void }) {
  const t = useTranslations('dashboard')
  const tc = useTranslations('common')
  return (
    <div role="alert" className="glass flex flex-col items-center gap-3 rounded-lg px-6 py-10 text-center">
      <span className="flex size-14 items-center justify-center rounded-lg bg-destructive/10 text-destructive">
        <AlertTriangle className="size-7" aria-hidden />
      </span>
      <p className="text-sm font-bold text-foreground">{message ?? t('loadError')}</p>
      <Button variant="outline" onClick={onRetry}>
        {tc('retry')}
      </Button>
    </div>
  )
}

/** Filas de esqueleto para listas. */
export function ListSkeleton({ rows = 3, className }: { rows?: number; className?: string }) {
  return (
    <div className={cn('flex flex-col gap-2', className)} aria-busy="true">
      {Array.from({ length: rows }, (_, i) => (
        <Skeleton key={i} className="h-14 w-full" />
      ))}
    </div>
  )
}

/** Punto de estado + texto (p. ej. éxito de un envío). */
export function StatusDot({ tone, children }: { tone: 'success' | 'warning' | 'danger'; children: React.ReactNode }) {
  const c = { success: 'bg-success', warning: 'bg-warning', danger: 'bg-destructive' }[tone]
  return (
    <span className="inline-flex items-center gap-1.5 text-xs font-bold text-foreground">
      <span aria-hidden className={cn('size-2 rounded-full', c)} />
      {children}
    </span>
  )
}
