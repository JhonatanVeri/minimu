'use client'
/**
 * Dashboard del rector: métricas de la institución, período activo, acciones
 * rápidas y avisos reales (registro de notificaciones). Los datos y endpoints
 * son los mismos de antes; cambia la presentación y se agregan estados de
 * carga, error con reintento y vacío.
 */
import { useLocale, useTranslations } from 'next-intl'
import { BookOpen, Bell, Calendar, ClipboardList, GraduationCap, Users } from 'lucide-react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { useAsync } from '@/lib/hooks/use-async'
import { asList, dayPart, firstName, timeAgo } from '@/lib/dashboard/helpers'
import {
  PageContainer,
  EmptyState,
  ErrorState,
  InfoRow,
  ListSkeleton,
  PageHeader,
  Panel,
  QuickActions,
  StatCard,
  StatGrid,
} from '@/components/dashboard/primitives'
import { Skeleton } from '@/components/ui/skeleton'

interface Period {
  name: string
  is_active?: boolean
}
interface Notice {
  id: string
  type: string
  sent_at: string
}
interface RectorData {
  students: number
  teachers: number
  subjects: number
  groups: number
  periods: Period[]
  notices: Notice[]
}

const KNOWN_NOTICES = ['USER_CREATED', 'CREDENTIALS_SENT', 'GRADE_PUBLISHED']

async function loadRector(instId: string): Promise<RectorData> {
  const q = `institution_id=${instId}`
  const results = await Promise.allSettled([
    apiClient.get(`/students/?${q}`),
    apiClient.get(`/institutions/staff/?${q}`),
    apiClient.get(`/academic/subjects/?${q}`),
    apiClient.get(`/academic/groups/?${q}`),
    apiClient.get(`/academic/periods/?${q}`),
    apiClient.get('/notifications/'),
  ])
  // Si ni siquiera responde lo esencial, es un error de carga (no un "0").
  if (results.slice(0, 5).every((r) => r.status === 'rejected')) throw new Error('rector-dashboard')
  const list = <T,>(i: number): T[] => (results[i].status === 'fulfilled' ? asList<T>(results[i].value.data) : [])
  return {
    students: list(0).length,
    teachers: list(1).length,
    subjects: list(2).length,
    groups: list(3).length,
    periods: list<Period>(4),
    notices: list<Notice>(5).slice(0, 4),
  }
}

export default function RectorDashboard() {
  const t = useTranslations('dashboard')
  const tr = useTranslations('dashboard.rector')
  const ts = useTranslations('shell')
  const locale = useLocale()
  const { user, institution } = useAuthStore()
  const instId = institution?.id
  const { data, loading, error, reload } = useAsync(() => loadRector(instId as string), [instId], !!instId)

  const now = new Date()
  const today = new Intl.DateTimeFormat(locale, { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' }).format(now)
  const greeting = t(dayPart(now) === 'morning' ? 'goodMorning' : dayPart(now) === 'afternoon' ? 'goodAfternoon' : 'goodEvening')

  const periods = data?.periods ?? []
  const activePeriod = periods.find((p) => p.is_active)?.name ?? periods[0]?.name

  if (error) {
    return (
      <PageContainer>
        <PageHeader title={greeting} accent={firstName(user?.name)} subtitle={today} />
        <ErrorState onRetry={reload} />
      </PageContainer>
    )
  }

  return (
    <PageContainer>
      <PageHeader title={greeting} accent={firstName(user?.name)} subtitle={`${today} · ${tr('subtitle')}`} />

      <section aria-labelledby="period" className="glass-strong mb-6 flex flex-wrap items-center justify-between gap-3 rounded-lg p-4 sm:p-5">
        <div className="flex items-center gap-3">
          <span className="flex size-11 items-center justify-center rounded-md bg-accent/20 text-ring">
            <Calendar className="size-5" aria-hidden />
          </span>
          <div>
            <h2 id="period" className="text-xs font-bold tracking-wide text-muted-foreground uppercase">
              {tr('activePeriod')}
            </h2>
            <div className="text-lg font-extrabold text-foreground">
              {loading ? <Skeleton className="mt-1 h-6 w-32" /> : (activePeriod ?? tr('noPeriod'))}
            </div>
          </div>
        </div>
        {!loading && activePeriod && (
          <span className="rounded-full bg-success/15 px-3 py-1 text-xs font-bold text-success">● {tr('inProgress')}</span>
        )}
      </section>

      <StatGrid>
        <StatCard label={tr('students')} hint={tr('studentsHint')} value={data?.students} loading={loading} icon={GraduationCap} tone="gold" href="/r-estudiantes" />
        <StatCard label={tr('teachers')} hint={tr('teachersHint')} value={data?.teachers} loading={loading} icon={Users} tone="green" href="/r-docentes" />
        <StatCard label={tr('subjects')} hint={tr('subjectsHint')} value={data?.subjects} loading={loading} icon={BookOpen} tone="blue" href="/r-academico" />
        <StatCard label={tr('groups')} hint={tr('groupsHint')} value={data?.groups} loading={loading} icon={ClipboardList} tone="rose" href="/r-academico" />
      </StatGrid>

      <div className="grid gap-4 xl:grid-cols-3">
        <Panel title={t('quickActions')} className="xl:col-span-2">
          <QuickActions
            items={[
              { label: tr('qaEnroll'), href: '/r-estudiantes' },
              { label: tr('qaTeacher'), href: '/r-docentes' },
              { label: tr('qaSubjects'), href: '/r-academico' },
              { label: tr('qaGrades'), href: '/r-notas' },
            ]}
          />
          <h3 className="mt-6 mb-1 text-sm font-bold text-foreground">{tr('summary')}</h3>
          <dl>
            <InfoRow label={tr('activePeriod')} value={activePeriod ?? '—'} loading={loading} />
            <InfoRow label={tr('totalPeriods')} value={periods.length} loading={loading} />
            <InfoRow label={tr('groups')} value={data?.groups} loading={loading} />
            <InfoRow label={tr('subjects')} value={data?.subjects} loading={loading} />
          </dl>
        </Panel>

        <Panel title={t('notices')}>
          {loading ? (
            <ListSkeleton rows={3} />
          ) : data && data.notices.length > 0 ? (
            <ul className="flex flex-col gap-1">
              {data.notices.map((n) => (
                <li key={n.id} className="glass-flat flex items-start gap-3 rounded-md px-3 py-2.5">
                  <Bell className="mt-0.5 size-4 shrink-0 text-ring" aria-hidden />
                  <div className="min-w-0">
                    <p className="text-sm font-semibold text-foreground">
                      {ts(KNOWN_NOTICES.includes(n.type) ? `notification${n.type}` : 'notificationOther')}
                    </p>
                    <p className="text-xs text-muted-foreground">{timeAgo(n.sent_at, locale)}</p>
                  </div>
                </li>
              ))}
            </ul>
          ) : (
            <EmptyState icon={Bell} title={t('noticesEmpty')} />
          )}
        </Panel>
      </div>
    </PageContainer>
  )
}
