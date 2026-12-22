'use client'

import { AppShell } from '@/components/shell/app-shell'

export default function DocenteLayout({ children }: { children: React.ReactNode }) {
  return <AppShell shell="docente">{children}</AppShell>
}
