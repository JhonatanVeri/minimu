/** Utilidades puras de los dashboards. */

export type DayPart = 'morning' | 'afternoon' | 'evening'

export function dayPart(date: Date): DayPart {
  const h = date.getHours()
  if (h < 12) return 'morning'
  if (h < 19) return 'afternoon'
  return 'evening'
}

/** Quita el primer apellido: "Rosa María Rectora" → "Rosa". */
export function firstName(full?: string | null): string {
  return (full ?? '').trim().split(/\s+/)[0] ?? ''
}

/** Acepta una lista simple o la forma { value: [...] } que usan algunos endpoints. */
export function asList<T>(data: unknown): T[] {
  if (Array.isArray(data)) return data as T[]
  const v = (data as { value?: unknown; results?: unknown } | null)?.value ?? (data as { results?: unknown } | null)?.results
  return Array.isArray(v) ? (v as T[]) : []
}

export function average(scores: number[]): number | null {
  const valid = scores.filter((s) => Number.isFinite(s))
  if (valid.length === 0) return null
  return valid.reduce((a, b) => a + b, 0) / valid.length
}

export type ScoreTone = 'success' | 'info' | 'warning' | 'danger'

/** Color semántico de una nota (escala colombiana 0–5 por defecto). */
export function scoreTone(score: number, max = 5): ScoreTone {
  const ratio = score / max
  if (ratio >= 0.9) return 'success'
  if (ratio >= 0.7) return 'info'
  if (ratio >= 0.6) return 'warning'
  return 'danger'
}

/** "hace 5 min" en el idioma indicado. */
export function timeAgo(iso: string, locale: string, now = Date.now()): string {
  const rtf = new Intl.RelativeTimeFormat(locale, { numeric: 'auto' })
  const s = Math.round((new Date(iso).getTime() - now) / 1000)
  const abs = Math.abs(s)
  if (abs < 60) return rtf.format(0, 'second') // "ahora" / "now"
  if (abs < 3600) return rtf.format(Math.round(s / 60), 'minute')
  if (abs < 86400) return rtf.format(Math.round(s / 3600), 'hour')
  return rtf.format(Math.round(s / 86400), 'day')
}

export function percent(part: number, total: number): number {
  return total > 0 ? Math.round((part / total) * 100) : 0
}
