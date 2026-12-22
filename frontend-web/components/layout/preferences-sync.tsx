'use client'

/**
 * Archivo:      components/layout/preferences-sync.tsx
 * Descripción:  Al iniciar sesión aplica el idioma y el tema guardados en la
 *               cuenta del usuario (cookie + next-themes). No hace nada si el
 *               usuario no tiene preferencias o ya coinciden.
 */
import { useEffect, useRef } from 'react'
import { useLocale } from 'next-intl'
import { useRouter } from 'next/navigation'
import { useTheme } from 'next-themes'
import { useAuthStore } from '@/stores/auth.store'
import { LOCALE_COOKIE, isLocale } from '@/i18n/config'

export function setLocaleCookie(locale: string) {
  document.cookie = `${LOCALE_COOKIE}=${locale}; path=/; max-age=31536000; samesite=lax`
}

export function PreferencesSync() {
  const user = useAuthStore((s) => s.user)
  const locale = useLocale()
  const router = useRouter()
  const { setTheme } = useTheme()
  const appliedFor = useRef<string | null>(null)

  useEffect(() => {
    if (!user || appliedFor.current === user.id) return
    appliedFor.current = user.id
    if (user.theme) setTheme(user.theme)
    if (isLocale(user.language) && user.language !== locale) {
      setLocaleCookie(user.language)
      router.refresh()
    }
  }, [user, locale, router, setTheme])

  return null
}
