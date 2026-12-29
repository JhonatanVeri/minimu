'use client'

/**
 * Archivo:      components/providers.tsx
 * Descripción:  Proveedores globales de cliente: tema (next-themes, clase
 *               `.dark`), sincronización de preferencias de usuario, toasts
 *               y el selector flotante de idioma/tema.
 */
import { ThemeProvider as NextThemesProvider } from 'next-themes'
import { Toaster } from '@/components/ui/sonner'
import { TooltipProvider } from '@/components/ui/tooltip'
import { PreferencesMenu } from '@/components/layout/preferences-menu'
import { PreferencesSync } from '@/components/layout/preferences-sync'
import { LoadErrorToast } from '@/components/layout/load-error-toast'

export function Providers({ children }: { children: React.ReactNode }) {
  return (
    <NextThemesProvider attribute="class" defaultTheme="system" enableSystem disableTransitionOnChange>
      <PreferencesSync />
      <TooltipProvider>{children}</TooltipProvider>
      <Toaster />
      <LoadErrorToast />
      <PreferencesMenu />
    </NextThemesProvider>
  )
}
