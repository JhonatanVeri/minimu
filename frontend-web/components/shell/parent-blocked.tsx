'use client'

import { useTranslations } from 'next-intl'
import { Lock } from 'lucide-react'
import { useAuthStore } from '@/stores/auth.store'
import { Button } from '@/components/ui/button'

/** Pantalla cuando la institución no habilitó el módulo de padres. */
export function ParentBlocked() {
  const t = useTranslations('shell')
  return (
    <main className="tw-scope flex min-h-dvh items-center justify-center p-6">
      <div className="glass-strong flex w-full max-w-md flex-col items-center gap-4 rounded-xl p-8 text-center" role="alert">
        <span className="flex size-16 items-center justify-center rounded-lg bg-destructive/10 text-destructive">
          <Lock className="size-8" aria-hidden />
        </span>
        <h1 className="text-xl font-extrabold">{t('parentBlockedTitle')}</h1>
        <p className="text-sm text-muted-foreground">{t('parentBlockedBody')}</p>
        <Button
          size="lg"
          onClick={() => {
            useAuthStore.getState().logout()
            window.location.href = '/login'
          }}
        >
          {t('logout')}
        </Button>
      </div>
    </main>
  )
}
