/**
 * Archivo:      i18n/request.ts
 * Descripción:  Resuelve el idioma de cada petición (next-intl, sin rutas por
 *               idioma): cookie NEXT_LOCALE → Accept-Language → español.
 */
import { cookies, headers } from 'next/headers'
import { getRequestConfig } from 'next-intl/server'
import { LOCALE_COOKIE, isLocale, pickLocale } from './config'

export default getRequestConfig(async () => {
  const stored = (await cookies()).get(LOCALE_COOKIE)?.value
  const locale = isLocale(stored) ? stored : pickLocale((await headers()).get('accept-language'))
  return {
    locale,
    messages: (await import(`../messages/${locale}.json`)).default,
  }
})
