'use client'

import { AppShell } from '@/components/shell/app-shell'
import { ParentBlocked } from '@/components/shell/parent-blocked'
import { ParentChildPicker } from '@/components/shell/parent-child-picker'
import { useAuthStore } from '@/stores/auth.store'
import { PadreProvider } from './padre-context'

export default function PadreLayout({ children }: { children: React.ReactNode }) {
  const { isAuthenticated, user, institution } = useAuthStore()

  // El módulo de padres puede estar deshabilitado por la institución.
  const enableParents = (institution as unknown as { enable_parents?: boolean })?.enable_parents
  if (isAuthenticated && user?.role === 'PARENT' && enableParents === false) return <ParentBlocked />

  return (
    <PadreProvider>
      <AppShell shell="padre" sidebarExtra={<ParentChildPicker />}>
        {children}
      </AppShell>
    </PadreProvider>
  )
}
