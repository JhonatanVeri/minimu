import { describe, expect, it } from 'vitest'
import { readFileSync } from 'node:fs'
import { join } from 'node:path'

/**
 * Contraste WCAG AA (4.5:1) de los tokens reales de app/globals.css sobre las
 * superficies glass, compuestas sobre los peores fondos del mesh.
 */
type RGBA = [number, number, number, number]

const css = readFileSync(join(__dirname, '..', '..', 'app', 'globals.css'), 'utf8')

function block(selector: RegExp): string {
  const m = selector.exec(css)
  if (!m) throw new Error(`bloque no encontrado: ${selector}`)
  let depth = 0
  for (let i = m.index + m[0].length - 1; i < css.length; i++) {
    if (css[i] === '{') depth++
    if (css[i] === '}' && --depth === 0) return css.slice(m.index, i)
  }
  throw new Error('bloque sin cerrar')
}

function parseColor(v: string): RGBA {
  v = v.trim()
  const hex = /^#([0-9a-f]{6})$/i.exec(v)
  if (hex) {
    const n = parseInt(hex[1], 16)
    return [(n >> 16) & 255, (n >> 8) & 255, n & 255, 1]
  }
  const rgba = /^rgba?\(([^)]+)\)$/.exec(v)
  if (rgba) {
    const p = rgba[1].split(',').map((x) => parseFloat(x))
    return [p[0], p[1], p[2], p[3] ?? 1]
  }
  throw new Error(`color no soportado: ${v}`)
}

function tokens(...blocks: string[]): Record<string, RGBA> {
  const out: Record<string, RGBA> = {}
  for (const b of blocks) {
    for (const m of b.matchAll(/--([\w-]+):\s*(#[0-9a-fA-F]{6}|rgba?\([^)]+\))\s*;/g)) {
      out[m[1]] = parseColor(m[2])
    }
  }
  return out
}

const over = (top: RGBA, bottom: RGBA): RGBA => {
  const a = top[3]
  return [
    top[0] * a + bottom[0] * (1 - a),
    top[1] * a + bottom[1] * (1 - a),
    top[2] * a + bottom[2] * (1 - a),
    1,
  ]
}

const lum = ([r, g, b]: RGBA) => {
  const f = (c: number) => {
    c /= 255
    return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4
  }
  return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)
}
const ratio = (a: RGBA, b: RGBA) => {
  const [hi, lo] = [lum(a), lum(b)].sort((x, y) => y - x)
  return (hi + 0.05) / (lo + 0.05)
}

const light = tokens(block(/@theme\s*\{/), block(/:root\s*\{/))
const dark = tokens(block(/@theme\s*\{/), block(/:root\s*\{/), block(/\.dark\s*\{/))

// Peores fondos del mesh (capas más fuertes sobre la base)
const backdrops = (t: Record<string, RGBA>, layers: RGBA[]) => {
  const base = t['app-bg-base']
  const all = [base, ...layers.map((l) => over(l, base))]
  all.push(layers.reduce((acc, l) => over(l, acc), base))
  return all
}
const lightBackdrops = backdrops(light, [
  [46, 94, 30, 0.24],
  [29, 53, 40, 0.16],
  [201, 168, 76, 0.16],
  [79, 154, 53, 0.2],
])
const darkBackdrops = backdrops(dark, [
  [46, 94, 30, 0.38],
  [79, 154, 53, 0.22],
  [201, 168, 76, 0.1],
])

const SURFACES = ['glass-bg-subtle', 'glass-bg', 'glass-bg-strong'] as const

function worst(t: Record<string, RGBA>, fg: string, backs: RGBA[]) {
  let min = Infinity
  for (const s of SURFACES) {
    for (const b of backs) {
      min = Math.min(min, ratio(t[fg], over(t[s], b)))
    }
  }
  return min
}

describe.each([
  ['claro', light, lightBackdrops],
  ['oscuro', dark, darkBackdrops],
] as const)('contraste AA — modo %s', (_name, t, backs) => {
  it('texto principal sobre glass ≥ 4.5', () => {
    expect(worst(t, 'color-foreground', backs)).toBeGreaterThanOrEqual(4.5)
  })
  it('texto atenuado sobre glass ≥ 4.5', () => {
    expect(worst(t, 'color-muted-foreground', backs)).toBeGreaterThanOrEqual(4.5)
  })
  it('texto sobre el botón primario ≥ 4.5', () => {
    expect(ratio(t['color-primary-foreground'], t['color-primary'])).toBeGreaterThanOrEqual(4.5)
  })
  it('texto sobre el botón de acento ≥ 4.5', () => {
    expect(ratio(t['color-accent-foreground'], t['color-accent'])).toBeGreaterThanOrEqual(4.5)
  })
  it('estados (éxito, aviso, info, error) legibles sobre glass ≥ 4.5', () => {
    for (const k of ['color-success', 'color-warning', 'color-info', 'color-destructive']) {
      expect(worst(t, k, backs), k).toBeGreaterThanOrEqual(4.5)
    }
  })
  it('el anillo de foco contrasta ≥ 3:1 con el fondo', () => {
    for (const b of backs) {
      expect(ratio(t['color-ring'], b)).toBeGreaterThanOrEqual(3)
    }
  })
})

describe('tokens de diseño', () => {
  it('define la escala de radios 12/16/24/28', () => {
    expect(css).toMatch(/--radius-sm:\s*0\.75rem/)
    expect(css).toMatch(/--radius-md:\s*1rem/)
    expect(css).toMatch(/--radius-lg:\s*1\.5rem/)
    expect(css).toMatch(/--radius-xl:\s*1\.75rem/)
  })
  it('define los blur 8/16/24', () => {
    expect(css).toMatch(/--glass-blur-sm:\s*8px/)
    expect(css).toMatch(/--glass-blur-md:\s*16px/)
    expect(css).toMatch(/--glass-blur-lg:\s*24px/)
  })
  it('opacidades de superficie dentro de lo especificado', () => {
    expect(light['glass-bg'][3]).toBeGreaterThanOrEqual(0.55)
    expect(light['glass-bg-strong'][3]).toBeLessThanOrEqual(0.78)
    expect(dark['glass-bg-subtle'][3]).toBeGreaterThanOrEqual(0.35)
    expect(dark['glass-bg-strong'][3]).toBeLessThanOrEqual(0.55)
  })
  it('respeta prefers-reduced-motion y ofrece fallback sin backdrop-filter', () => {
    expect(css).toContain('prefers-reduced-motion: reduce')
    expect(css).toContain('@supports not ((backdrop-filter')
  })
})
