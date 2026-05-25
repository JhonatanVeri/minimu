'use client'

import { useEffect } from 'react'
import { useAuthStore } from '@/stores/auth.store'

export function ThemeProvider({ children }: { children: React.ReactNode }) {
  const institution = useAuthStore((state) => state.institution)

  useEffect(() => {
    if (institution?.primary_color) {
      document.documentElement.style.setProperty(
        '--color-primary', institution.primary_color
      )
      // Generar versión más clara y oscura del primario
      document.documentElement.style.setProperty(
        '--color-sidebar', institution.primary_color
      )
    }
    if (institution?.secondary_color) {
      document.documentElement.style.setProperty(
        '--color-accent', institution.secondary_color
      )
    }
  }, [institution])

  return <>{children}</>
}