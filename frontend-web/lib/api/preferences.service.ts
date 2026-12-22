/**
 * Archivo:      lib/api/preferences.service.ts
 * Descripción:  Guarda el idioma y el tema del usuario en su cuenta
 *               (PATCH /auth/me/) para que lo siga entre dispositivos.
 */
import { apiClient } from './client'
import type { Locale } from '@/i18n/config'

export type ThemePreference = 'light' | 'dark' | 'system'

export const preferencesService = {
  save: async (prefs: { language?: Locale; theme?: ThemePreference }) => {
    const { data } = await apiClient.patch('/auth/me/', prefs)
    return data
  },
}
