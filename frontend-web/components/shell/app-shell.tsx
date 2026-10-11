'use client'
/**
 * Shell de navegación único para todos los roles: sidebar glass colapsable
 * (cajón en móvil), cabecera con migas de pan, idioma, tema, notificaciones y
 * menú de usuario. Cada layout de rol solo pasa su configuración (nav-config).
 *
 * El contenido de las páginas NO recibe el reset .tw-scope: las páginas aún
 * sin migrar traen su propio CSS y se rediseñan en la Fase 4.
 */
import { useEffect, useState } from 'react'
import { usePathname, useRouter } from 'next/navigation'
import { useTranslations } from 'next-intl'
import { useAuthStore } from '@/stores/auth.store'
import { useHydrated } from '@/lib/hooks/use-hydrated'
import { useLocalStorageState } from '@/lib/hooks/use-local-storage-state'
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from '@/components/ui/sheet'
import { TooltipProvider } from '@/components/ui/tooltip'
import { cn } from '@/lib/utils'
import { SidebarContent, type SidebarBrand } from './shell-sidebar'
import {
  Breadcrumbs,
  LanguageMenu,
  MenuButton,
  NotificationsBell,
  ThemeMenu,
  UserMenu,
} from './shell-header'
import { buildBreadcrumbs, canAccess, findActiveItem, SHELLS, type ShellKey } from './nav-config'

interface AppShellProps {
  shell: ShellKey
  children: React.ReactNode
  /** Bloque extra bajo la marca (p. ej. selector de hijo en padres). */
  sidebarExtra?: React.ReactNode
}

export function AppShell({ shell, children, sidebarExtra }: AppShellProps) {
  const config = SHELLS[shell]
  const t = useTranslations('shell')
  const tn = useTranslations('nav')
  const tr = useTranslations('roles')
  const router = useRouter()
  const pathname = usePathname()
  const hydrated = useHydrated()
  const { isAuthenticated, user, institution, logout } = useAuthStore()
  const [drawer, setDrawer] = useState(false)
  const [sidebarPref, setSidebarPref] = useLocalStorageState<'open' | 'collapsed'>('minimu-sidebar', 'open')
  const collapsed = sidebarPref === 'collapsed'

  const allowed = isAuthenticated && canAccess(config, user?.role)

  useEffect(() => {
    if (!hydrated) return
    if (!isAuthenticated) {
      router.push('/login')
      return
    }
    if (!canAccess(config, user?.role)) router.push(config.deniedRedirect)
  }, [hydrated, isAuthenticated, user?.role, config, router])

  if (!hydrated || !allowed) return null

  const roleLabel = user?.role ? tr(user.role as 'RECTOR') : ''
  const instName = institution?.name || user?.name || t('defaultInstitution')
  const brand: SidebarBrand = {
    name: instName,
    logoUrl: institution?.logo_url,
    color: institution?.primary_color,
    roleLabel,
  }

  const active = findActiveItem(config.items, pathname)
  const crumbs = buildBreadcrumbs({
    rootLabel: instName,
    home: config.home,
    sectionLabel: active ? tn(active.label) : undefined,
    isHome: active?.href === config.home,
  })

  const handleLogout = () => {
    logout()
    window.location.href = '/login'
  }

  const sbw = collapsed ? '5.5rem' : '17.5rem'

  return (
    <TooltipProvider>
      <div className="min-h-dvh" style={{ ['--sbw' as string]: sbw }}>
        <a
          href="#main"
          className="tw-scope sr-only focus:not-sr-only focus:fixed focus:top-3 focus:left-3 focus:z-[80] focus:rounded-md focus:bg-card focus:px-4 focus:py-2 focus:text-sm focus:font-bold focus:shadow-lg"
        >
          {t('skipToContent')}
        </a>

        {/* Barra lateral (escritorio) */}
        <aside
          className={cn(
            'tw-scope glass-strong fixed top-3 bottom-3 left-3 z-40 hidden rounded-xl p-3 transition-[width] duration-200 lg:block',
            collapsed ? 'w-[4.5rem]' : 'w-64'
          )}
        >
          <SidebarContent
            brand={brand}
            items={config.items}
            pathname={pathname}
            collapsed={collapsed}
            extra={sidebarExtra}
            onToggle={() => setSidebarPref(collapsed ? 'open' : 'collapsed')}
          />
        </aside>

        {/* Cajón (móvil) */}
        <Sheet open={drawer} onOpenChange={setDrawer}>
          <SheetContent side="left" closeLabel={t('closeMenu')} className="w-72 max-w-[85vw] p-4">
            <SheetHeader className="sr-only">
              <SheetTitle>{t('menuLabel')}</SheetTitle>
              <SheetDescription>{instName}</SheetDescription>
            </SheetHeader>
            <SidebarContent
              brand={brand}
              items={config.items}
              pathname={pathname}
              collapsed={false}
              extra={sidebarExtra}
              onNavigate={() => setDrawer(false)}
            />
          </SheetContent>
        </Sheet>

        <div className="flex min-h-dvh flex-col transition-[padding] duration-200 lg:pl-[calc(var(--sbw)+0.75rem)]">
          <header className="tw-scope glass sticky top-3 z-30 mx-3 mt-3 flex h-14 items-center gap-1 rounded-xl px-2 sm:px-3 lg:mr-3 lg:ml-3">
            <MenuButton onClick={() => setDrawer(true)} label={t('openMenu')} />
            <Breadcrumbs items={crumbs} />
            <div className="flex items-center gap-0.5">
              <LanguageMenu />
              <ThemeMenu />
              <NotificationsBell enabled={user?.role !== 'PARENT'} />
              <UserMenu
                name={user?.name}
                email={user?.email}
                roleLabel={roleLabel}
                onLogout={handleLogout}
              />
            </div>
          </header>

          <main id="main" tabIndex={-1} className="flex-1 p-3 pt-4 outline-none sm:p-6 sm:pt-6 lg:px-6">
            {children}
          </main>
        </div>
      </div>
    </TooltipProvider>
  )
}
