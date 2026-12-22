'use client'
/**
 * Dashboard del superadmin: instituciones, solicitudes de acceso, usuarios por
 * rol, últimas instituciones y actividad reciente (registro de envíos).
 * Mismos endpoints de antes; la actividad reciente sigue siendo opcional.
 */
import Link from 'next/link'
import { useLocale, useTranslations } from 'next-intl'
import { Activity, Building2, CheckCircle2, Clock, Users } from 'lucide-react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { requestsService } from '@/lib/api/requests.service'
import { useAsync } from '@/lib/hooks/use-async'
import { asList, dayPart, firstName, percent, timeAgo } from '@/lib/dashboard/helpers'
import {
  PageContainer,
  EmptyState,
  ErrorState,
  InfoRow,
  ListSkeleton,
  PageHeader,
  Panel,
  PanelLink,
  StatCard,
  StatGrid,
  StatusDot,
} from '@/components/dashboard/primitives'
import { cn } from '@/lib/utils'

interface Inst {
  id: string
  name: string
  nit: string
  status: 'ACTIVE' | 'SUSPENDED'
  created_at: string
}
interface UserRow {
  role: string
  is_active: boolean
}
interface Notif {
  id: string
  type: string
  sent_at: string
  success: boolean
}

const KNOWN_NOTICES = ['USER_CREATED', 'CREDENTIALS_SENT', 'GRADE_PUBLISHED']

async function loadAdmin() {
  const [insts, users, pending, approved, rejected] = await Promise.all([
    apiClient.get('/institutions/'),
    apiClient.get('/auth/users/'),
    requestsService.getAll('PENDING'),
    requestsService.getAll('APPROVED'),
    requestsService.getAll('REJECTED'),
  ])
  let notifs: Notif[] = []
  try {
    notifs = asList<Notif>((await apiClient.get('/notifications/?limit=5')).data).slice(0, 5)
  } catch {
    /* opcional: sin el endpoint, la sección queda vacía */
  }
  return {
    insts: asList<Inst>(insts.data),
    users: asList<UserRow>(users.data),
    pending: (pending as unknown[]).length,
    approved: (approved as unknown[]).length,
    rejected: (rejected as unknown[]).length,
    notifs,
  }
}

function Bar({ label, value, total, tone }: { label: string; value: number; total: number; tone: string }) {
  return (
    <div>
      <div className="mb-1 flex items-center justify-between text-sm">
        <span className="font-semibold text-foreground">{label}</span>
        <span className="font-extrabold text-foreground">{value}</span>
      </div>
      <div
        role="progressbar"
        aria-label={label}
        aria-valuemin={0}
        aria-valuemax={100}
        aria-valuenow={percent(value, total)}
        className="h-2 overflow-hidden rounded-full bg-foreground/10"
      >
        <div className={cn('h-full rounded-full', tone)} style={{ width: `${percent(value, total)}%` }} />
      </div>
    </div>
  )
}

export default function SuperAdminDashboard() {
  const t = useTranslations('dashboard')
  const ta = useTranslations('dashboard.admin')
  const tr = useTranslations('roles')
  const ts = useTranslations('shell')
  const locale = useLocale()
  const user = useAuthStore((s) => s.user)
  const { data, loading, error, reload } = useAsync(loadAdmin, [])

  const now = new Date()
  const today = new Intl.DateTimeFormat(locale, { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' }).format(now)
  const greeting = t(dayPart(now) === 'morning' ? 'goodMorning' : dayPart(now) === 'afternoon' ? 'goodAfternoon' : 'goodEvening')
  const header = <PageHeader title={greeting} accent={firstName(user?.name)} subtitle={`${today} · ${ta('subtitle')}`} />

  if (error) {
    return (
      <PageContainer>
        {header}
        <ErrorState onRetry={reload} />
      </PageContainer>
    )
  }

  const insts = data?.insts ?? []
  const users = data?.users ?? []
  const active = insts.filter((i) => i.status === 'ACTIVE').length
  const suspended = insts.filter((i) => i.status === 'SUSPENDED').length
  const reqTotal = (data?.pending ?? 0) + (data?.approved ?? 0) + (data?.rejected ?? 0)
  const byRole = (r: string) => users.filter((u) => u.role === r).length
  const known = ['RECTOR', 'TEACHER', 'STUDENT']
  const others = users.filter((u) => !known.includes(u.role)).length
  const recent = [...insts].sort((a, b) => +new Date(b.created_at) - +new Date(a.created_at)).slice(0, 5)

  return (
    <PageContainer>
      {header}

      <StatGrid>
        <StatCard label={ta('institutions')} hint={ta('institutionsHint', { count: insts.length, suspended })} value={active} loading={loading} icon={Building2} tone="green" href="/sa-instituciones" />
        <StatCard label={ta('pending')} hint={ta('pendingHint')} value={data?.pending} loading={loading} icon={Clock} tone="gold" href="/sa-solicitudes" />
        <StatCard label={ta('approved')} hint={ta('approvedHint', { count: data?.rejected ?? 0 })} value={data?.approved} loading={loading} icon={CheckCircle2} tone="blue" href="/sa-solicitudes" />
        <StatCard label={ta('users')} hint={ta('usersHint', { count: users.filter((u) => u.is_active).length })} value={users.length} loading={loading} icon={Users} tone="violet" href="/sa-usuarios" />
      </StatGrid>

      <div className="grid gap-4 lg:grid-cols-2">
        <Panel title={ta('requestsPanel')} action={<PanelLink href="/sa-solicitudes">{t('viewAll')}</PanelLink>}>
          {loading ? (
            <ListSkeleton rows={3} />
          ) : (
            <div className="flex flex-col gap-4">
              <Bar label={ta('approved')} value={data?.approved ?? 0} total={reqTotal} tone="bg-success" />
              <Bar label={ta('pending')} value={data?.pending ?? 0} total={reqTotal} tone="bg-accent" />
              <Bar label={ta('rejected')} value={data?.rejected ?? 0} total={reqTotal} tone="bg-destructive" />
            </div>
          )}
        </Panel>

        <Panel title={ta('usersByRole')} action={<PanelLink href="/sa-usuarios">{t('viewAll')}</PanelLink>}>
          <dl>
            <InfoRow label={tr('RECTOR')} value={byRole('RECTOR')} loading={loading} />
            <InfoRow label={tr('TEACHER')} value={byRole('TEACHER')} loading={loading} />
            <InfoRow label={tr('STUDENT')} value={byRole('STUDENT')} loading={loading} />
            <InfoRow label={ta('others')} value={others} loading={loading} />
          </dl>
        </Panel>

        <Panel title={ta('recentInstitutions')} action={<PanelLink href="/sa-instituciones">{t('viewAll')}</PanelLink>}>
          {loading ? (
            <ListSkeleton rows={3} />
          ) : recent.length === 0 ? (
            <EmptyState icon={Building2} title={ta('noInstitutions')} />
          ) : (
            <ul className="flex flex-col gap-2">
              {recent.map((i) => (
                <li key={i.id}>
                  <Link
                    href="/sa-instituciones"
                    className="glass-flat flex min-h-14 items-center justify-between gap-3 rounded-md px-4 py-2.5 outline-none transition-colors hover:bg-foreground/5 focus-visible:ring-2 focus-visible:ring-ring"
                  >
                    <span className="min-w-0">
                      <span className="block truncate text-sm font-bold text-foreground">{i.name}</span>
                      <span className="block text-xs text-muted-foreground">NIT {i.nit}</span>
                    </span>
                    <StatusDot tone={i.status === 'ACTIVE' ? 'success' : 'warning'}>
                      {ta(i.status === 'ACTIVE' ? 'statusActive' : 'statusSuspended')}
                    </StatusDot>
                  </Link>
                </li>
              ))}
            </ul>
          )}
        </Panel>

        <Panel title={ta('recentActivity')}>
          {loading ? (
            <ListSkeleton rows={3} />
          ) : (data?.notifs.length ?? 0) === 0 ? (
            <EmptyState icon={Activity} title={ta('noActivity')} />
          ) : (
            <ul className="flex flex-col gap-1">
              {data?.notifs.map((n) => (
                <li key={n.id} className="glass-flat flex items-center justify-between gap-3 rounded-md px-3 py-2.5">
                  <span className="min-w-0">
                    <span className="block truncate text-sm font-semibold text-foreground">
                      {ts(KNOWN_NOTICES.includes(n.type) ? `notification${n.type}` : 'notificationOther')}
                    </span>
                    <span className="block text-xs text-muted-foreground">{timeAgo(n.sent_at, locale)}</span>
                  </span>
                  <StatusDot tone={n.success ? 'success' : 'danger'}>{ta(n.success ? 'delivered' : 'failed')}</StatusDot>
                </li>
              ))}
            </ul>
          )}
        </Panel>
      </div>
    </PageContainer>
  )
}
