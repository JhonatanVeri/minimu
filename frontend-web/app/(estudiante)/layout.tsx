'use client'

import { AppShell } from '@/components/shell/app-shell'

export default function EstudianteLayout({ children }: { children: React.ReactNode }) {
  return <AppShell shell="estudiante">{children}</AppShell>
}
