'use client'

import { useLocale, useTranslations } from 'next-intl'
import { useRouter } from 'next/navigation'
import { useTheme } from 'next-themes'
import { toast } from 'sonner'
import { useAuthStore } from '@/stores/auth.store'
import { setLocaleCookie } from '@/components/layout/preferences-sync'
import type { Locale } from '@/i18n/config'
import { preferencesService, type ThemePreference } from '@/lib/api/preferences.service'

/**
 * Idioma y tema actuales + sus setters. Aplica el cambio al instante (cookie /
 * next-themes) y, si hay sesión, lo guarda en la cuenta del usuario.
 */
export function usePreferences() {
  const t = useTranslations('preferences')
  const locale = useLocale() as Locale
  const router = useRouter()
  const { theme, setTheme } = useTheme()
  const user = useAuthStore((s) => s.user)

  const persist = async (prefs: Parameters<typeof preferencesService.save>[0]) => {
    if (!user) return
    useAuthStore.setState({ user: { ...user, ...prefs } })
    try {
      await preferencesService.save(prefs)
    } catch {
      toast.error(t('saveError'))
    }
  }

  const changeLocale = (next: Locale) => {
    if (next === locale) return
    setLocaleCookie(next)
    router.refresh()
    void persist({ language: next })
  }

  const changeTheme = (next: ThemePreference) => {
    setTheme(next)
    void persist({ theme: next })
  }

  return {
    locale,
    theme: (theme ?? 'system') as ThemePreference,
    changeLocale,
    changeTheme,
  }
}
