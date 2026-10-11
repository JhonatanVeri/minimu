import { describe, expect, it } from 'vitest'
import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { join } from 'node:path'
import {
  SHELLS,
  buildBreadcrumbs,
  canAccess,
  findActiveItem,
  initials,
  isActivePath,
} from './nav-config'

const root = join(__dirname, '..', '..')
const appDir = join(root, 'app')
const es = JSON.parse(readFileSync(join(root, 'messages', 'es.json'), 'utf8'))

/** ¿Existe app/<grupo>/<segmento>/page.tsx para la ruta `href`? */
function pageExists(href: string): boolean {
  const seg = href.replace(/^\//, '')
  return readdirSync(appDir, { withFileTypes: true })
    .filter((d) => d.isDirectory())
    .some((d) => existsSync(join(appDir, d.name, seg, 'page.tsx')))
}

describe('configuración de navegación', () => {
  const all = Object.values(SHELLS).flatMap((s) => s.items.map((i) => ({ shell: s.key, ...i })))

  it.each(all.map((i) => [i.shell, i.href] as const))('%s → %s existe como página', (_s, href) => {
    expect(pageExists(href)).toBe(true)
  })

  it('cada etiqueta de navegación tiene traducción', () => {
    for (const { label } of all) expect(es.nav[label], label).toBeTruthy()
  })

  it('cada rol tiene su etiqueta', () => {
    for (const role of ['SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER', 'STUDENT', 'PARENT']) {
      expect(es.roles[role], role).toBeTruthy()
    }
  })

  it('el home de cada shell es su primer elemento', () => {
    for (const s of Object.values(SHELLS)) expect(s.items[0].href).toBe(s.home)
  })

  it('los href no se repiten dentro de un shell', () => {
    for (const s of Object.values(SHELLS)) {
      const hrefs = s.items.map((i) => i.href)
      expect(new Set(hrefs).size).toBe(hrefs.length)
    }
  })

  it('no hay dos shells que compartan una ruta de rol', () => {
    const seen = new Map<string, string>()
    for (const s of Object.values(SHELLS)) {
      if (s.key === 'dashboard') continue
      for (const i of s.items) {
        expect(seen.has(i.href), `${i.href} repetida`).toBe(false)
        seen.set(i.href, s.key)
      }
    }
  })
})

describe('permisos', () => {
  it('rector/admin entran al shell rector; docente no', () => {
    expect(canAccess(SHELLS.rector, 'RECTOR')).toBe(true)
    expect(canAccess(SHELLS.rector, 'ADMIN')).toBe(true)
    expect(canAccess(SHELLS.rector, 'TEACHER')).toBe(false)
  })
  it('cada shell de rol solo admite su rol', () => {
    expect(canAccess(SHELLS.docente, 'TEACHER')).toBe(true)
    expect(canAccess(SHELLS.estudiante, 'STUDENT')).toBe(true)
    expect(canAccess(SHELLS.padre, 'PARENT')).toBe(true)
    expect(canAccess(SHELLS.superadmin, 'SUPERADMIN')).toBe(true)
    expect(canAccess(SHELLS.superadmin, 'RECTOR')).toBe(false)
  })
  it('el shell genérico admite cualquier rol autenticado, pero no sin rol', () => {
    expect(canAccess(SHELLS.dashboard, 'STUDENT')).toBe(true)
    expect(canAccess(SHELLS.dashboard, undefined)).toBe(false)
  })
  it('el superadmin sin acceso vuelve a /dashboard; el resto a /login', () => {
    expect(SHELLS.superadmin.deniedRedirect).toBe('/dashboard')
    expect(SHELLS.rector.deniedRedirect).toBe('/login')
  })
})

describe('rutas activas', () => {
  it('coincide con la ruta exacta y con subrutas, no con prefijos parciales', () => {
    expect(isActivePath('/r-notas', '/r-notas')).toBe(true)
    expect(isActivePath('/r-notas/123', '/r-notas')).toBe(true)
    expect(isActivePath('/r-notas-extra', '/r-notas')).toBe(false)
  })
  it('findActiveItem devuelve la sección actual', () => {
    expect(findActiveItem(SHELLS.rector.items, '/r-estudiantes/7')?.label).toBe('students')
    expect(findActiveItem(SHELLS.rector.items, '/otra')).toBeUndefined()
  })
  it('gana la ruta más específica', () => {
    const items = [
      { label: 'dashboard', href: '/a', icon: SHELLS.rector.items[0].icon },
      { label: 'staff', href: '/a/b', icon: SHELLS.rector.items[0].icon },
    ] as const
    expect(findActiveItem([...items], '/a/b/c')?.label).toBe('staff')
  })
})

describe('migas de pan', () => {
  it('en el inicio: institución → sección, sin enlaces', () => {
    expect(buildBreadcrumbs({ rootLabel: 'Colegio', home: '/h', sectionLabel: 'Panel', isHome: true })).toEqual([
      { label: 'Colegio' },
      { label: 'Panel' },
    ])
  })
  it('en otra sección: la raíz enlaza al inicio', () => {
    expect(buildBreadcrumbs({ rootLabel: 'Colegio', home: '/h', sectionLabel: 'Notas', isHome: false })).toEqual([
      { label: 'Colegio', href: '/h' },
      { label: 'Notas' },
    ])
  })
  it('sin sección conocida, solo la raíz', () => {
    expect(buildBreadcrumbs({ rootLabel: 'Colegio', home: '/h', isHome: false })).toEqual([{ label: 'Colegio' }])
  })
})

describe('initials', () => {
  it('toma primera y última palabra', () => {
    expect(initials('Rosa Rectora')).toBe('RR')
    expect(initials('Ana María de la Cruz')).toBe('AC')
    expect(initials('  luis  ')).toBe('L')
  })
  it('valores vacíos', () => {
    expect(initials('')).toBe('?')
    expect(initials(undefined)).toBe('?')
    expect(initials(null)).toBe('?')
  })
})
