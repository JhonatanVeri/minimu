'use client'
/**
 * Resumen académico de un estudiante (promedio, notas, grado y grupo, últimas
 * calificaciones y datos personales). Lo usan el dashboard del estudiante y el
 * de padres (con el hijo activo), que antes duplicaban esta lógica.
 */
import Link from 'next/link'
import { useLocale, useTranslations } from 'next-intl'
import { BookOpen, Calendar, ClipboardList, GraduationCap, TrendingUp } from 'lucide-react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { useAsync } from '@/lib/hooks/use-async'
import { asList, average, scoreTone } from '@/lib/dashboard/helpers'
import {
  EmptyState,
  ErrorState,
  InfoRow,
  ListSkeleton,
  Panel,
  PanelLink,
  StatCard,
  StatGrid,
} from './primitives'
import { cn } from '@/lib/utils'

interface StudentInfo {
  grade_name?: string
  group_name?: string
  document_number?: string
  enrolled_at?: string
}
interface GradeRecord {
  id: string
  course?: { subject?: { name?: string } }
  academic_period?: { name?: string }
  score: number
}

const TONE_CLASS = {
  success: 'bg-success/15 text-success',
  info: 'bg-info/15 text-info',
  warning: 'bg-warning/15 text-warning',
  danger: 'bg-destructive/10 text-destructive',
} as const

export function StudentOverview({
  studentId,
  gradesHref,
  calendarHref,
}: {
  studentId: string
  gradesHref: string
  calendarHref: string
}) {
  const t = useTranslations('dashboard')
  const ts = useTranslations('dashboard.student')
  const locale = useLocale()
  const institution = useAuthStore((s) => s.institution)
  const instId = institution?.id
  const max = Number((institution as { grading_max?: number } | null)?.grading_max ?? 5) || 5

  const { data, loading, error, reload } = useAsync(
    async () => {
      const [info, grades] = await Promise.allSettled([
        apiClient.get(`/students/${studentId}/`),
        apiClient.get(`/grades/?student_id=${studentId}&institution_id=${instId}`),
      ])
      if (info.status === 'rejected' && grades.status === 'rejected') throw new Error('student-overview')
      return {
        info: info.status === 'fulfilled' ? (info.value.data as StudentInfo | null) : null,
        grades: grades.status === 'fulfilled' ? asList<GradeRecord>(grades.value.data) : [],
      }
    },
    [studentId, instId],
    !!instId
  )

  if (error) return <ErrorState onRetry={reload} />

  const info = data?.info
  const grades = data?.grades ?? []
  const avg = average(grades.map((g) => g.score))
  const dash = '—'

  return (
    <>
      <StatGrid>
        <StatCard label={ts('average')} value={avg === null ? dash : avg.toFixed(1)} loading={loading} icon={TrendingUp} tone="gold" />
        <StatCard label={ts('recorded')} value={grades.length} loading={loading} icon={GraduationCap} tone="blue" href={gradesHref} />
        <StatCard label={ts('grade')} value={info?.grade_name ?? dash} loading={loading} icon={BookOpen} tone="green" />
        <StatCard label={ts('group')} value={info?.group_name ?? dash} loading={loading} icon={ClipboardList} tone="rose" />
      </StatGrid>

      <div className="grid gap-4 lg:grid-cols-2">
        <Panel title={ts('latest')} action={<PanelLink href={gradesHref}>{t('viewAll')}</PanelLink>}>
          {loading ? (
            <ListSkeleton rows={3} />
          ) : grades.length === 0 ? (
            <EmptyState icon={GraduationCap} title={ts('noGrades')} />
          ) : (
            <ul className="flex flex-col gap-2">
              {grades.slice(0, 5).map((g) => (
                <li key={g.id} className="glass-flat flex min-h-14 items-center justify-between gap-3 rounded-md px-4 py-2.5">
                  <span className="min-w-0">
                    <span className="block truncate text-sm font-bold text-foreground">
                      {g.course?.subject?.name ?? ts('subjectFallback')}
                    </span>
                    <span className="block text-xs text-muted-foreground">{g.academic_period?.name ?? dash}</span>
                  </span>
                  <span className={cn('rounded-full px-3 py-1 text-sm font-extrabold', TONE_CLASS[scoreTone(g.score, max)])}>
                    {g.score.toFixed(1)}
                  </span>
                </li>
              ))}
            </ul>
          )}
        </Panel>

        <Panel title={ts('info')}>
          <dl>
            <InfoRow label={ts('document')} value={info?.document_number ?? dash} loading={loading} />
            <InfoRow label={ts('grade')} value={info?.grade_name ?? dash} loading={loading} />
            <InfoRow label={ts('group')} value={info?.group_name ?? dash} loading={loading} />
            <InfoRow
              label={ts('enrolled')}
              value={info?.enrolled_at ? new Intl.DateTimeFormat(locale, { dateStyle: 'medium', timeZone: 'UTC' }).format(new Date(info.enrolled_at)) : dash}
              loading={loading}
            />
            <InfoRow label={ts('institution')} value={institution?.name ?? dash} loading={loading} />
          </dl>
          <Link
            href={calendarHref}
            className="glass-flat mt-4 flex min-h-14 items-center gap-3 rounded-md px-4 py-2.5 outline-none transition-colors hover:bg-foreground/5 focus-visible:ring-2 focus-visible:ring-ring"
          >
            <span className="flex size-10 items-center justify-center rounded-md bg-primary/10 text-primary">
              <Calendar className="size-5" aria-hidden />
            </span>
            <span className="min-w-0 flex-1">
              <span className="block text-sm font-bold text-foreground">{ts('calendar')}</span>
              <span className="block text-xs text-muted-foreground">{ts('calendarHint')}</span>
            </span>
            <span className="text-sm font-bold text-primary">{t('view')}</span>
          </Link>
        </Panel>
      </div>
    </>
  )
}
