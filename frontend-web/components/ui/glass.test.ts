import { describe, expect, it } from 'vitest'
import { glassVariants } from './glass'
import { buttonVariants } from './button'
import { badgeVariants } from './badge'

describe('glassVariants', () => {
  it('por defecto usa .glass, radio lg y padding md', () => {
    const c = glassVariants()
    expect(c).toContain('glass')
    expect(c).toContain('rounded-lg')
    expect(c).toContain('p-4')
  })
  it('flat no usa blur (.glass-flat)', () => {
    expect(glassVariants({ variant: 'flat' })).toContain('glass-flat')
  })
  it('strong y subtle mapean a su clase', () => {
    expect(glassVariants({ variant: 'strong' })).toContain('glass-strong')
    expect(glassVariants({ variant: 'subtle' })).toContain('glass-subtle')
  })
  it('interactive añade hover y cursor', () => {
    const c = glassVariants({ interactive: true })
    expect(c).toContain('glass-interactive')
    expect(c).toContain('cursor-pointer')
  })
})

describe('button / badge', () => {
  it('el botón por defecto mide al menos 40px y la variante lg 44px', () => {
    expect(buttonVariants()).toContain('h-10')
    expect(buttonVariants({ size: 'lg' })).toContain('h-11')
  })
  it('variantes glass y accent existen', () => {
    expect(buttonVariants({ variant: 'glass' })).toContain('glass-subtle')
    expect(buttonVariants({ variant: 'accent' })).toContain('bg-accent')
  })
  it('el badge tiene variantes de estado', () => {
    for (const v of ['success', 'warning', 'info', 'accent', 'glass'] as const) {
      expect(badgeVariants({ variant: v })).toBeTruthy()
    }
  })
})
