'use client'

import { useTranslations } from 'next-intl'
import { Button } from '@/components/ui/button'

export default function ErrorPage({ reset }: { error: Error; reset: () => void }) {
  const t = useTranslations('loadErrors')
  return (
    <main className="tw-scope flex min-h-dvh flex-col items-center justify-center gap-4 p-6 text-center" role="alert">
      <h1 className="text-xl font-extrabold">{t('title')}</h1>
      <Button size="lg" onClick={reset}>{t('retry')}</Button>
    </main>
  )
}
