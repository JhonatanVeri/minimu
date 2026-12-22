'use client'
/** Dashboard del estudiante: su resumen académico (ver StudentOverview). */
import { useLocale, useTranslations } from 'next-intl'
import { useAuthStore } from '@/stores/auth.store'
import { dayPart, firstName } from '@/lib/dashboard/helpers'
import { PageContainer, PageHeader } from '@/components/dashboard/primitives'
import { StudentOverview } from '@/components/dashboard/student-overview'

export default function EstudianteDashboard() {
  const t = useTranslations('dashboard')
  const locale = useLocale()
  const user = useAuthStore((s) => s.user)

  const now = new Date()
  const today = new Intl.DateTimeFormat(locale, { weekday: 'long', day: 'numeric', month: 'long' }).format(now)
  const greeting = t(dayPart(now) === 'morning' ? 'goodMorning' : dayPart(now) === 'afternoon' ? 'goodAfternoon' : 'goodEvening')

  return (
    <PageContainer>
      <PageHeader title={greeting} accent={firstName(user?.name)} subtitle={`${today} · ${t('student.subtitle')}`} />
      {user?.id && <StudentOverview studentId={user.id} gradesHref="/e-notas" calendarHref="/e-calendario" />}
    </PageContainer>
  )
}
