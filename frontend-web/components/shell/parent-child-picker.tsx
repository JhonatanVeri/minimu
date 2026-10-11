'use client'

import { useTranslations } from 'next-intl'
import { ChevronDown } from 'lucide-react'
import { usePadre } from '@/app/(padre)/padre-context'
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuRadioGroup,
  DropdownMenuRadioItem,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu'
import { initials } from './nav-config'

/** Selector del hijo activo (rol padre); vive en la barra lateral. */
export function ParentChildPicker() {
  const t = useTranslations('shell')
  const tc = useTranslations('common')
  const { children, activeChild, setActive, loading } = usePadre()

  const sub = (c: { grade?: string; group?: string }) =>
    `${c.grade ?? t('parentNoGrade')}${c.group ? ` · ${c.group}` : ''}`

  const trigger = (
    <>
      <span
        aria-hidden
        className="flex size-9 shrink-0 items-center justify-center rounded-full bg-accent/25 text-sm font-bold text-foreground"
      >
        {activeChild ? initials(activeChild.name) : '?'}
      </span>
      <span className="flex min-w-0 flex-1 flex-col text-left">
        <span className="truncate text-sm leading-tight font-bold text-foreground">
          {loading ? tc('loading') : (activeChild?.name ?? t('parentNoChildren'))}
        </span>
        <span className="truncate text-xs leading-tight text-muted-foreground">
          {activeChild ? sub(activeChild) : t('parentContact')}
        </span>
      </span>
      {children.length > 1 && <ChevronDown aria-hidden className="size-4 shrink-0 text-muted-foreground" />}
    </>
  )

  const base =
    'glass-flat flex min-h-14 w-full items-center gap-2.5 rounded-md px-2.5 outline-none focus-visible:ring-2 focus-visible:ring-ring'

  if (children.length <= 1) return <div className={base}>{trigger}</div>

  return (
    <DropdownMenu>
      <DropdownMenuTrigger aria-label={t('parentPick')} className={`${base} hover:bg-foreground/5`}>
        {trigger}
      </DropdownMenuTrigger>
      <DropdownMenuContent align="start" className="w-64">
        <DropdownMenuRadioGroup
          value={activeChild?.id ?? ''}
          onValueChange={(id) => {
            const c = children.find((x) => x.id === id)
            if (c) setActive(c)
          }}
        >
          {children.map((c) => (
            <DropdownMenuRadioItem key={c.id} value={c.id} className="min-h-12 flex-col items-start gap-0">
              <span className="text-sm font-bold">{c.name}</span>
              <span className="text-xs text-muted-foreground">{sub(c)}</span>
            </DropdownMenuRadioItem>
          ))}
        </DropdownMenuRadioGroup>
      </DropdownMenuContent>
    </DropdownMenu>
  )
}
