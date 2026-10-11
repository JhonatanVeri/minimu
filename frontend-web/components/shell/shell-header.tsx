'use client'

import { useEffect, useState } from 'react'
import { useLocale, useTranslations } from 'next-intl'
import Link from 'next/link'
import { Bell, Check, ChevronRight, Languages, LogOut, Menu, Monitor, Moon, Sun } from 'lucide-react'
import { apiClient } from '@/lib/api/client'
import { LOCALES, LOCALE_NAMES, type Locale } from '@/i18n/config'
import { usePreferences } from '@/lib/hooks/use-preferences'
import { useLocalStorageState } from '@/lib/hooks/use-local-storage-state'
import type { ThemePreference } from '@/lib/api/preferences.service'
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuGroup,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuRadioGroup,
  DropdownMenuRadioItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu'
import { cn } from '@/lib/utils'
import { initials, type Crumb } from './nav-config'

const ICON_BTN =
  'flex size-11 items-center justify-center rounded-md text-foreground outline-none transition-colors hover:bg-foreground/10 focus-visible:ring-2 focus-visible:ring-ring data-popup-open:bg-foreground/10'

export function Breadcrumbs({ items }: { items: Crumb[] }) {
  const t = useTranslations('shell')
  return (
    <nav aria-label={t('breadcrumbs')} className="min-w-0 flex-1">
      <ol className="flex items-center gap-1.5 text-sm">
        {items.map((c, i) => {
          const last = i === items.length - 1
          return (
            <li key={`${c.label}-${i}`} className={cn('flex min-w-0 items-center gap-1.5', !last && 'hidden sm:flex')}>
              {c.href && !last ? (
                <Link
                  href={c.href}
                  className="truncate rounded-sm font-medium text-muted-foreground hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring"
                >
                  {c.label}
                </Link>
              ) : (
                <span
                  aria-current={last ? 'page' : undefined}
                  className={cn('truncate', last ? 'font-bold text-foreground' : 'font-medium text-muted-foreground')}
                >
                  {c.label}
                </span>
              )}
              {!last && <ChevronRight aria-hidden className="size-4 shrink-0 text-muted-foreground" />}
            </li>
          )
        })}
      </ol>
    </nav>
  )
}

export function LanguageMenu() {
  const t = useTranslations('preferences')
  const { locale, changeLocale } = usePreferences()
  return (
    <DropdownMenu>
      <DropdownMenuTrigger className={ICON_BTN} aria-label={`${t('language')}: ${LOCALE_NAMES[locale]}`}>
        <Languages className="size-[18px]" aria-hidden />
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" className="w-44">
        <DropdownMenuGroup>
          <DropdownMenuLabel>{t('language')}</DropdownMenuLabel>
          <DropdownMenuRadioGroup value={locale} onValueChange={(v) => changeLocale(v as Locale)}>
            {LOCALES.map((l) => (
              <DropdownMenuRadioItem key={l} value={l} className="min-h-10">
                {LOCALE_NAMES[l]}
              </DropdownMenuRadioItem>
            ))}
          </DropdownMenuRadioGroup>
        </DropdownMenuGroup>
      </DropdownMenuContent>
    </DropdownMenu>
  )
}

const THEME_ICONS = { light: Sun, dark: Moon, system: Monitor } as const

export function ThemeMenu() {
  const t = useTranslations('preferences')
  const { theme, changeTheme } = usePreferences()
  const Icon = THEME_ICONS[theme] ?? Monitor
  return (
    <DropdownMenu>
      <DropdownMenuTrigger className={ICON_BTN} aria-label={`${t('theme')}: ${t(theme)}`}>
        <Icon className="size-[18px]" aria-hidden />
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" className="w-44">
        <DropdownMenuGroup>
          <DropdownMenuLabel>{t('theme')}</DropdownMenuLabel>
          <DropdownMenuRadioGroup value={theme} onValueChange={(v) => changeTheme(v as ThemePreference)}>
            {(['light', 'dark', 'system'] as const).map((v) => {
              const I = THEME_ICONS[v]
              return (
                <DropdownMenuRadioItem key={v} value={v} className="min-h-10">
                  <I aria-hidden /> {t(v)}
                </DropdownMenuRadioItem>
              )
            })}
          </DropdownMenuRadioGroup>
        </DropdownMenuGroup>
      </DropdownMenuContent>
    </DropdownMenu>
  )
}

interface NotificationItem {
  id: string
  type: string
  sent_at: string
}

const KNOWN_TYPES = ['USER_CREATED', 'CREDENTIALS_SENT', 'GRADE_PUBLISHED']

/** Campana: los últimos avisos del usuario; "nuevas" = posteriores a la última vez que la abrió. */
export function NotificationsBell({ enabled }: { enabled: boolean }) {
  const t = useTranslations('shell')
  const locale = useLocale()
  const [items, setItems] = useState<NotificationItem[] | null>(null)
  const [failed, setFailed] = useState(false)
  const [seen, setSeen] = useLocalStorageState<string>('minimu-notif-seen', '')

  useEffect(() => {
    if (!enabled) return
    let cancelled = false
    apiClient
      .get('/notifications/')
      .then(({ data }) => {
        const list = (Array.isArray(data) ? data : (data as { value?: unknown[] }).value ?? []) as NotificationItem[]
        if (!cancelled) setItems(list.slice(0, 8))
      })
      .catch(() => {
        if (!cancelled) setFailed(true)
      })
    return () => {
      cancelled = true
    }
  }, [enabled])

  const unread = (items ?? []).filter((n) => !seen || n.sent_at > seen).length
  const fmt = new Intl.DateTimeFormat(locale, { dateStyle: 'medium', timeStyle: 'short' })

  return (
    <DropdownMenu
      onOpenChange={(open) => {
        if (open && items?.length) setSeen(items[0].sent_at)
      }}
    >
      <DropdownMenuTrigger
        className={cn(ICON_BTN, 'relative')}
        aria-label={unread > 0 ? `${t('notifications')} (${t('notificationsNew', { count: unread })})` : t('notifications')}
      >
        <Bell className="size-[18px]" aria-hidden />
        {unread > 0 && (
          <span
            aria-hidden
            className="absolute top-2 right-2 flex min-w-4 items-center justify-center rounded-full bg-destructive px-1 text-[10px] leading-4 font-bold text-white dark:text-black"
          >
            {unread > 9 ? '9+' : unread}
          </span>
        )}
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" className="w-80 max-w-[calc(100vw-2rem)]">
        <DropdownMenuGroup>
          <DropdownMenuLabel className="text-sm font-bold text-foreground">{t('notifications')}</DropdownMenuLabel>
        </DropdownMenuGroup>
        <DropdownMenuSeparator />
        {failed ? (
          <p className="px-3 py-4 text-sm text-muted-foreground">{t('notificationsError')}</p>
        ) : !items || items.length === 0 ? (
          <p className="px-3 py-6 text-center text-sm text-muted-foreground">{t('notificationsEmpty')}</p>
        ) : (
          items.map((n) => (
            <div key={n.id} className="flex flex-col gap-0.5 rounded-md px-3 py-2.5">
              <span className="text-sm font-semibold text-foreground">
                {t(KNOWN_TYPES.includes(n.type) ? `notification${n.type}` : 'notificationOther')}
              </span>
              <time dateTime={n.sent_at} className="text-xs text-muted-foreground">
                {fmt.format(new Date(n.sent_at))}
              </time>
            </div>
          ))
        )}
      </DropdownMenuContent>
    </DropdownMenu>
  )
}

export function UserMenu({
  name,
  email,
  roleLabel,
  onLogout,
}: {
  name?: string
  email?: string
  roleLabel: string
  onLogout: () => void
}) {
  const t = useTranslations('shell')
  return (
    <DropdownMenu>
      <DropdownMenuTrigger
        aria-label={t('userMenu')}
        className="flex min-h-11 items-center gap-2 rounded-md px-1.5 text-left outline-none transition-colors hover:bg-foreground/10 focus-visible:ring-2 focus-visible:ring-ring data-popup-open:bg-foreground/10"
      >
        <span
          aria-hidden
          className="flex size-9 items-center justify-center rounded-full bg-primary text-sm font-bold text-primary-foreground"
        >
          {initials(name)}
        </span>
        <span className="hidden min-w-0 flex-col md:flex">
          <span className="max-w-36 truncate text-sm leading-tight font-bold text-foreground">{name}</span>
          <span className="max-w-36 truncate text-xs leading-tight text-muted-foreground">{roleLabel}</span>
        </span>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" className="w-64 max-w-[calc(100vw-2rem)]">
        <DropdownMenuGroup>
          <DropdownMenuLabel className="flex flex-col gap-0.5 py-2">
            <span className="truncate text-sm font-bold text-foreground">{name}</span>
            <span className="truncate text-xs">{email}</span>
            <span className="mt-1 inline-flex w-fit items-center gap-1 rounded-full bg-accent/20 px-2 py-0.5 text-[11px] font-bold text-foreground">
              <Check className="size-3" aria-hidden />
              {roleLabel}
            </span>
          </DropdownMenuLabel>
        </DropdownMenuGroup>
        <DropdownMenuSeparator />
        <DropdownMenuItem variant="destructive" className="min-h-10" onClick={onLogout}>
          <LogOut aria-hidden /> {t('logout')}
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  )
}

export function MenuButton({ onClick, label }: { onClick: () => void; label: string }) {
  return (
    <button type="button" onClick={onClick} aria-label={label} className={cn(ICON_BTN, 'lg:hidden')}>
      <Menu className="size-5" aria-hidden />
    </button>
  )
}
