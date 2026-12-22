'use client'
/**
 * Dashboard del docente: cursos asignados (activos / total), grupos a cargo y
 * acciones rápidas. Mismo endpoint de siempre (/academic/courses/).
 */
import Link from 'next/link'
import { useLocale, useTranslations } from 'next-intl'
import { BookOpen, GraduationCap, Users } from 'lucide-react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { useAsync } from '@/lib/hooks/use-async'
import { asList, dayPart, firstName } from '@/lib/dashboard/helpers'
import {
  PageContainer,
  EmptyState,
  ErrorState,
  InfoRow,
  ListSkeleton,
  PageHeader,
  Panel,
  PanelLink,
  QuickActions,
  StatCard,
  StatGrid,
} from '@/components/dashboard/primitives'

interface Course {
  id: string
  subject?: { id: string; name: string }
  group?: { id: string; name: string }
  academic_period?: { id: string; name: string; is_active: boolean }
}

export default function DocenteDashboard() {
  const t = useTranslations('dashboard')
  const td = useTranslations('dashboard.teacher')
  const locale = useLocale()
  const user = useAuthStore((s) => s.user)
  const { data, loading, error, reload } = useAsync(
    async () => asList<Course>((await apiClient.get('/academic/courses/')).data),
    []
  )

  const now = new Date()
  const today = new Intl.DateTimeFormat(locale, { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' }).format(now)
  const greeting = t(dayPart(now) === 'morning' ? 'goodMorning' : dayPart(now) === 'afternoon' ? 'goodAfternoon' : 'goodEvening')

  const courses = data ?? []
  const active = courses.filter((c) => c.academic_period?.is_active)
  const groups = new Set(courses.map((c) => c.group?.id).filter(Boolean)).size

  const header = <PageHeader title={greeting} accent={firstName(user?.name)} subtitle={`${today} · ${td('subtitle')}`} />

  if (error) {
    return (
      <PageContainer>
        {header}
        <ErrorState onRetry={reload} />
      </PageContainer>
    )
  }

  return (
    <PageContainer>
      {header}

      <StatGrid>
        <StatCard label={td('activeCourses')} hint={td('thisPeriod')} value={active.length} loading={loading} icon={BookOpen} tone="blue" href="/d-cursos" />
        <StatCard label={td('totalCourses')} hint={td('assigned')} value={courses.length} loading={loading} icon={GraduationCap} tone="violet" href="/d-cursos" />
        <StatCard label={td('groups')} hint={td('groupsHint')} value={groups} loading={loading} icon={Users} tone="green" href="/d-cursos" />
      </StatGrid>

      <div className="grid gap-4 xl:grid-cols-3">
        <Panel
          title={td('myActive')}
          className="xl:col-span-2"
          action={<span className="text-xs font-semibold text-muted-foreground">{td('count', { count: active.length })}</span>}
        >
          {loading ? (
            <ListSkeleton rows={3} />
          ) : active.length === 0 ? (
            <EmptyState icon={BookOpen} title={td('noActive')} />
          ) : (
            <ul className="flex flex-col gap-2">
              {active.map((c) => (
                <li key={c.id}>
                  <Link
                    href="/d-cursos"
                    className="glass-flat flex min-h-14 items-center justify-between gap-3 rounded-md px-4 py-2.5 outline-none transition-colors hover:bg-foreground/5 focus-visible:ring-2 focus-visible:ring-ring"
                  >
                    <span className="min-w-0">
                      <span className="block truncate text-sm font-bold text-foreground">{c.subject?.name}</span>
                      <span className="block text-xs text-muted-foreground">{td('group', { name: c.group?.name ?? '—' })}</span>
                    </span>
                    <span className="shrink-0 rounded-full bg-primary/10 px-2.5 py-1 text-xs font-bold text-foreground">
                      {c.academic_period?.name}
                    </span>
                  </Link>
                </li>
              ))}
            </ul>
          )}
          {!loading && active.length > 0 && (
            <div className="mt-3 flex justify-end">
              <PanelLink href="/d-cursos">{t('viewAll')}</PanelLink>
            </div>
          )}
        </Panel>

        <div className="flex flex-col gap-4">
          <Panel title={t('quickActions')}>
            <QuickActions
              items={[
                { label: td('qaCourses'), href: '/d-cursos' },
                { label: td('qaActivity'), href: '/d-actividades' },
                { label: td('qaGrade'), href: '/d-calificaciones' },
              ]}
            />
          </Panel>
          <Panel title={td('summary')}>
            <dl>
              <InfoRow label={td('activeCourses')} value={active.length} loading={loading} />
              <InfoRow label={td('totalCourses')} value={courses.length} loading={loading} />
              <InfoRow label={td('groups')} value={groups} loading={loading} />
            </dl>
          </Panel>
        </div>
      </div>
    </PageContainer>
  )
}
