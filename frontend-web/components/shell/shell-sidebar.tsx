'use client'

import Link from 'next/link'
import { useTranslations } from 'next-intl'
import { ChevronsLeft } from 'lucide-react'
import { Tooltip, TooltipContent, TooltipTrigger } from '@/components/ui/tooltip'
import { cn } from '@/lib/utils'
import { isActivePath, type NavItem } from './nav-config'

export interface SidebarBrand {
  name: string
  logoUrl?: string | null
  color?: string
  roleLabel: string
}

function BrandBlock({ brand, collapsed }: { brand: SidebarBrand; collapsed: boolean }) {
  const initial = brand.name[0]?.toUpperCase() ?? 'M'
  return (
    <div className="flex items-center gap-3 px-0.5">
      <span
        aria-hidden
        className="flex size-11 shrink-0 items-center justify-center overflow-hidden rounded-md text-lg font-extrabold text-white shadow-sm"
        style={{ background: brand.color || 'var(--color-primary)' }}
      >
        {brand.logoUrl ? (
          // eslint-disable-next-line @next/next/no-img-element
          <img src={brand.logoUrl} alt="" className="size-full bg-white object-contain" />
        ) : (
          initial
        )}
      </span>
      <span className="menu-texto flex min-w-0 flex-col" aria-hidden={collapsed}>
        <span className="truncate text-sm leading-tight font-extrabold text-foreground">{brand.name}</span>
        <span className="mt-0.5 w-fit rounded-full bg-accent/20 px-2 py-0.5 text-[11px] leading-tight font-bold text-foreground">
          {brand.roleLabel}
        </span>
      </span>
    </div>
  )
}

function NavLink({
  item,
  active,
  collapsed,
  label,
  onNavigate,
}: {
  item: NavItem
  active: boolean
  collapsed: boolean
  label: string
  onNavigate?: () => void
}) {
  const link = (
    <Link
      href={item.href}
      onClick={onNavigate}
      aria-current={active ? 'page' : undefined}
      aria-label={collapsed ? label : undefined}
      className={cn(
        'menu-item group relative flex min-h-11 items-center gap-3 rounded-md px-[15px] text-sm font-semibold outline-none transition-colors focus-visible:ring-2 focus-visible:ring-ring',
        active
          ? 'bg-[var(--color-sidebar-active)] text-foreground'
          : 'text-muted-foreground hover:bg-foreground/5 hover:text-foreground'
      )}
    >
      {active && (
        <span aria-hidden className="absolute top-2 bottom-2 left-0 w-1 rounded-full bg-accent" />
      )}
      <item.icon
        aria-hidden
        className={cn('menu-icono size-[18px] shrink-0', active && 'text-ring')}
      />
      <span className="menu-texto">{label}</span>
    </Link>
  )

  if (!collapsed) return link
  return (
    <Tooltip>
      <TooltipTrigger render={link} />
      <TooltipContent side="right">{label}</TooltipContent>
    </Tooltip>
  )
}

/** Contenido de navegación; se reutiliza en la barra lateral y en el cajón móvil. */
export function SidebarContent({
  brand,
  items,
  pathname,
  collapsed,
  extra,
  onNavigate,
  onToggle,
}: {
  brand: SidebarBrand
  items: NavItem[]
  pathname: string
  collapsed: boolean
  extra?: React.ReactNode
  onNavigate?: () => void
  /** Si se pasa, se muestra el botón de contraer/expandir. */
  onToggle?: () => void
}) {
  const tn = useTranslations('nav')
  const ts = useTranslations('shell')

  return (
    <div className="menu-lateral flex h-full flex-col gap-4 overflow-hidden">
      <BrandBlock brand={brand} collapsed={collapsed} />

      {extra && <div className="menu-extra" inert={collapsed}>{extra}</div>}

      <nav aria-label={ts('menuLabel')} className="flex-1 overflow-x-hidden overflow-y-auto">
        <ul className="flex flex-col gap-1">
          {items.map((item) => (
            <li key={item.href}>
              <NavLink
                item={item}
                active={isActivePath(pathname, item.href)}
                collapsed={collapsed}
                label={tn(item.label)}
                onNavigate={onNavigate}
              />
            </li>
          ))}
        </ul>
      </nav>

      {onToggle && (
        <button
          type="button"
          onClick={onToggle}
          aria-label={collapsed ? ts('expand') : ts('collapse')}
          aria-expanded={!collapsed}
          className={cn(
            'menu-item flex min-h-11 items-center gap-3 rounded-md px-[15px] text-sm font-semibold text-muted-foreground outline-none transition-colors hover:bg-foreground/5 hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring'
          )}
        >
          <ChevronsLeft className="menu-icono menu-giro size-[18px] shrink-0" aria-hidden />
          <span className="menu-texto">{ts('collapse')}</span>
        </button>
      )}
    </div>
  )
}
