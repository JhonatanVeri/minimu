import { describe, expect, it } from 'vitest'
import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { DEFAULT_LOCALE, LOCALES, isLocale, pickLocale } from './config'

describe('pickLocale', () => {
  it('usa español cuando no hay cabecera', () => {
    expect(pickLocale(null)).toBe(DEFAULT_LOCALE)
    expect(pickLocale('')).toBe(DEFAULT_LOCALE)
  })
  it('detecta cada idioma soportado, con región', () => {
    expect(pickLocale('en-US,en;q=0.9')).toBe('en')
    expect(pickLocale('fr-CA')).toBe('fr')
    expect(pickLocale('pt-BR,pt;q=0.9')).toBe('pt')
    expect(pickLocale('es-CO')).toBe('es')
  })
  it('respeta la prioridad q', () => {
    expect(pickLocale('de;q=0.9,fr;q=0.8,en;q=0.7')).toBe('fr')
    expect(pickLocale('en;q=0.5,pt;q=0.9')).toBe('pt')
  })
  it('cae en español si ningún idioma es soportado', () => {
    expect(pickLocale('de-DE,ja;q=0.8')).toBe('es')
  })
  it('ignora entradas malformadas', () => {
    expect(pickLocale(';;;,,q=x')).toBe('es')
  })
})

describe('isLocale', () => {
  it('acepta solo los 4 idiomas', () => {
    expect(LOCALES.every(isLocale)).toBe(true)
    expect(isLocale('de')).toBe(false)
    expect(isLocale(undefined)).toBe(false)
  })
})

describe('mensajes', () => {
  const flat = (o: Record<string, unknown>, p = ''): string[] =>
    Object.entries(o).flatMap(([k, v]) =>
      v && typeof v === 'object' ? flat(v as Record<string, unknown>, `${p}${k}.`) : [`${p}${k}`])
  const load = (l: string) =>
    JSON.parse(readFileSync(join(__dirname, '..', 'messages', `${l}.json`), 'utf8'))

  it.each(LOCALES)('%s tiene las mismas claves que es', (l) => {
    expect(flat(load(l)).sort()).toEqual(flat(load('es')).sort())
  })
  it.each(LOCALES)('%s no tiene textos vacíos', (l) => {
    expect(flat(load(l)).every((k) => k.split('.').reduce((o, p) => o[p], load(l)) !== '')).toBe(true)
  })
})
