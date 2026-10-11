'use client'

import { AppShell } from '@/components/shell/app-shell'

export default function RectorLayout({ children }: { children: React.ReactNode }) {
  return <AppShell shell="rector">{children}</AppShell>
}
