'use client'
/** Dashboard de padres: el resumen académico del hijo activo. */
import { useLocale, useTranslations } from 'next-intl'
import { AlertCircle } from 'lucide-react'
import { dayPart } from '@/lib/dashboard/helpers'
import { EmptyState, ListSkeleton, PageContainer, PageHeader } from '@/components/dashboard/primitives'
import { StudentOverview } from '@/components/dashboard/student-overview'
import { usePadre } from '../padre-context'

export default function PadreDashboard() {
  const t = useTranslations('dashboard')
  const ts = useTranslations('shell')
  const locale = useLocale()
  const { activeChild, loading } = usePadre()

  const now = new Date()
  const today = new Intl.DateTimeFormat(locale, { weekday: 'long', day: 'numeric', month: 'long' }).format(now)
  const greeting = t(dayPart(now) === 'morning' ? 'goodMorning' : dayPart(now) === 'afternoon' ? 'goodAfternoon' : 'goodEvening')

  if (loading) {
    return (
      <PageContainer>
        <PageHeader title={greeting} subtitle={today} />
        <ListSkeleton rows={2} />
      </PageContainer>
    )
  }

  if (!activeChild) {
    return (
      <div className="glass mx-auto mt-10 max-w-md rounded-lg">
        <EmptyState icon={AlertCircle} title={ts('parentNoChildren')} description={ts('parentContact')} />
      </div>
    )
  }

  return (
    <PageContainer>
      <PageHeader title={greeting} accent={activeChild.name.split(' ')[0]} subtitle={`${today} · ${t('parent.viewing', { name: activeChild.name })}`} />
      <StudentOverview key={activeChild.id} studentId={activeChild.id} gradesHref="/p-notas" calendarHref="/p-calendario" />
    </PageContainer>
  )
}
