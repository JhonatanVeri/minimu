/**
 * Archivo:      app/layout.tsx
 * Descripción:  Layout raíz de Next.js (App Router). Define metadatos, el idioma
 *               activo (<html lang>, resuelto por next-intl desde cookie o
 *               Accept-Language) y los proveedores globales (tema, i18n, toasts).
 * Autor:        Jhonatan Felipe Vera Rico
 * Creado:       2026-05-25
 * Modificado:   2026-10-09
 * Dependencias: next, next-intl, next-themes
 */
import type { Metadata } from 'next'
import { Plus_Jakarta_Sans } from 'next/font/google'
import { NextIntlClientProvider } from 'next-intl'
import { getLocale, getMessages } from 'next-intl/server'
import { Providers } from '@/components/providers'
import './globals.css'

const jakarta = Plus_Jakarta_Sans({
  subsets: ['latin'],
  variable: '--font-jakarta',
  display: 'swap',
})

export const metadata: Metadata = {
  title: 'MINIMU',
  description: 'Sistema de Gestión Académica Multi-Tenant',
}

export default async function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  const locale = await getLocale()
  const messages = await getMessages()

  return (
    <html lang={locale} className={jakarta.variable} suppressHydrationWarning>
      <body suppressHydrationWarning>
        <NextIntlClientProvider locale={locale} messages={messages}>
          <Providers>{children}</Providers>
        </NextIntlClientProvider>
      </body>
    </html>
  )
}
