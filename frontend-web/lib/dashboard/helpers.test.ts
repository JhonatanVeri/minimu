import { describe, expect, it } from 'vitest'
import { asList, average, dayPart, firstName, percent, scoreTone, timeAgo } from './helpers'

describe('dayPart', () => {
  it.each([
    [0, 'morning'],
    [11, 'morning'],
    [12, 'afternoon'],
    [18, 'afternoon'],
    [19, 'evening'],
    [23, 'evening'],
  ] as const)('a las %i h es %s', (h, expected) => {
    expect(dayPart(new Date(2026, 9, 12, h))).toBe(expected)
  })
})

describe('firstName', () => {
  it('toma la primera palabra', () => {
    expect(firstName('Rosa María Rectora')).toBe('Rosa')
    expect(firstName('  luis  ')).toBe('luis')
  })
  it('vacío o nulo', () => {
    expect(firstName('')).toBe('')
    expect(firstName(undefined)).toBe('')
    expect(firstName(null)).toBe('')
  })
})

describe('asList', () => {
  it('acepta arrays, {value} y {results}', () => {
    expect(asList([1, 2])).toEqual([1, 2])
    expect(asList({ value: [3] })).toEqual([3])
    expect(asList({ results: [4] })).toEqual([4])
  })
  it('cualquier otra cosa → lista vacía', () => {
    expect(asList(null)).toEqual([])
    expect(asList(undefined)).toEqual([])
    expect(asList({ value: 'x' })).toEqual([])
    expect(asList('texto')).toEqual([])
  })
})

describe('average', () => {
  it('promedia y descarta valores no numéricos', () => {
    expect(average([4, 5])).toBe(4.5)
    expect(average([3, NaN, 5])).toBe(4)
  })
  it('sin datos → null', () => {
    expect(average([])).toBeNull()
    expect(average([NaN])).toBeNull()
  })
})

describe('scoreTone', () => {
  it.each([
    [5, 'success'],
    [4.5, 'success'],
    [3.5, 'info'],
    [3.0, 'warning'],
    [2.9, 'danger'],
    [0, 'danger'],
  ] as const)('%d sobre 5 → %s', (score, tone) => {
    expect(scoreTone(score)).toBe(tone)
  })
  it('respeta una escala distinta', () => {
    expect(scoreTone(9, 10)).toBe('success')
    expect(scoreTone(5, 10)).toBe('danger')
  })
})

describe('percent', () => {
  it('redondea y evita dividir por cero', () => {
    expect(percent(1, 3)).toBe(33)
    expect(percent(2, 3)).toBe(67)
    expect(percent(5, 0)).toBe(0)
  })
})

describe('timeAgo', () => {
  const now = Date.parse('2026-10-12T12:00:00Z')
  const ago = (s: number) => new Date(now - s * 1000).toISOString()
  it('segundos → ahora', () => {
    expect(timeAgo(ago(20), 'es', now)).toBe('ahora')
    expect(timeAgo(ago(20), 'en', now)).toBe('now')
  })
  it('minutos, horas y días', () => {
    expect(timeAgo(ago(5 * 60), 'es', now)).toBe('hace 5 minutos')
    expect(timeAgo(ago(3 * 3600), 'en', now)).toBe('3 hours ago')
    expect(timeAgo(ago(3 * 86400), 'fr', now)).toBe('il y a 3 jours')
  })
  it('los 4 idiomas producen texto', () => {
    for (const l of ['es', 'en', 'fr', 'pt']) expect(timeAgo(ago(7200), l, now).length).toBeGreaterThan(3)
  })
})
