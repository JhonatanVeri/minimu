/**
 * Archivo:      app/layout.tsx
 * Descripción:  Layout raíz de Next.js (App Router). Define los metadatos
 *               globales de la aplicación (título, descripción) y establece
 *               el árbol <html> base con el atributo de idioma español.
 *               Todas las rutas de la app heredan este layout.
 * Autor:        Jhonatan Felipe Vera Rico
 * Creado:       2026-05-25
 * Modificado:   2026-05-25
 * Dependencias: next (Metadata)
 */
import type { Metadata } from 'next'

export const metadata: Metadata = {
  title: 'MINIMU',
  description: 'Sistema de Gestión Académica Multi-Tenant',
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="es" suppressHydrationWarning>
      <body suppressHydrationWarning>{children}</body>
    </html>
  )
}