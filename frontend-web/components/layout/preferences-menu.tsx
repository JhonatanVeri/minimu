'use client'

/**
 * Archivo:      components/layout/preferences-menu.tsx
 * Descripción:  Selector de idioma (es/en/fr/pt) y tema (claro/oscuro/sistema).
 *               Guarda en cookie/localStorage y, si hay sesión, en la cuenta.
 */
import { useState } from 'react'
import { useLocale, useTranslations } from 'next-intl'
import { useRouter } from 'next/navigation'
import { useTheme } from 'next-themes'
import { Languages, Monitor, Moon, Sun } from 'lucide-react'
import { toast } from 'sonner'
import { useAuthStore } from '@/stores/auth.store'
import { LOCALES, LOCALE_NAMES, type Locale } from '@/i18n/config'
import { preferencesService, type ThemePreference } from '@/lib/api/preferences.service'
import { setLocaleCookie } from './preferences-sync'

const THEMES: { value: ThemePreference; icon: typeof Sun }[] = [
  { value: 'light', icon: Sun },
  { value: 'dark', icon: Moon },
  { value: 'system', icon: Monitor },
]

export function PreferencesMenu() {
  const t = useTranslations('preferences')
  const locale = useLocale() as Locale
  const router = useRouter()
  const { theme, setTheme } = useTheme()
  const user = useAuthStore((s) => s.user)
  const [open, setOpen] = useState(false)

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

  return (
    <div className="fixed bottom-4 right-4 z-[60] flex flex-col items-end gap-2">
      {open && (
        <div
          role="dialog"
          aria-label={t('open')}
          className="glass-strong w-60 rounded-xl p-4 text-popover-foreground"
        >
          <p className="mb-1.5 text-xs font-semibold uppercase tracking-wide text-muted-foreground">
            {t('language')}
          </p>
          <div className="mb-3 grid grid-cols-2 gap-1.5">
            {LOCALES.map((l) => (
              <button
                key={l}
                type="button"
                onClick={() => changeLocale(l)}
                aria-pressed={l === locale}
                className={`min-h-10 rounded-sm px-2 text-sm font-medium outline-none focus-visible:ring-2 focus-visible:ring-ring ${
                  l === locale
                    ? 'bg-primary text-primary-foreground'
                    : 'bg-foreground/5 text-foreground hover:bg-foreground/10'
                }`}
              >
                {LOCALE_NAMES[l]}
              </button>
            ))}
          </div>
          <p className="mb-1.5 text-xs font-semibold uppercase tracking-wide text-muted-foreground">
            {t('theme')}
          </p>
          <div className="grid grid-cols-3 gap-1.5">
            {THEMES.map(({ value, icon: Icon }) => (
              <button
                key={value}
                type="button"
                onClick={() => changeTheme(value)}
                aria-pressed={theme === value}
                aria-label={t(value)}
                title={t(value)}
                className={`flex min-h-10 items-center justify-center rounded-sm outline-none focus-visible:ring-2 focus-visible:ring-ring ${
                  theme === value
                    ? 'bg-primary text-primary-foreground'
                    : 'bg-foreground/5 text-foreground hover:bg-foreground/10'
                }`}
              >
                <Icon className="size-4" />
              </button>
            ))}
          </div>
        </div>
      )}
      <button
        type="button"
        onClick={() => setOpen((v) => !v)}
        aria-expanded={open}
        aria-label={t('open')}
        title={t('open')}
        className="glass glass-interactive flex size-11 items-center justify-center rounded-full text-foreground outline-none focus-visible:ring-2 focus-visible:ring-ring"
      >
        <Languages className="size-5" />
      </button>
    </div>
  )
}
