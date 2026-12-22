// @vitest-environment jsdom
import { afterEach, describe, expect, it, vi } from 'vitest'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { useState } from 'react'
import { OtpInput } from './otp-input'
import { AuthField } from './auth-field'
import { RuleList, Stepper, StrengthMeter } from './auth-bits'

afterEach(cleanup)

function Otp({ onComplete }: { onComplete?: (v: string) => void }) {
  const [v, setV] = useState('')
  return <OtpInput value={v} onChange={setV} onComplete={onComplete} getLabel={(i) => `Dígito ${i + 1}`} />
}
const boxes = () => screen.getAllByRole('textbox') as HTMLInputElement[]
const joined = () => boxes().map((b) => b.value).join('')

describe('OtpInput', () => {
  it('muestra 6 casillas accesibles', () => {
    render(<Otp />)
    expect(boxes()).toHaveLength(6)
    expect(screen.getByLabelText('Dígito 1')).toBeTruthy()
    expect(screen.getByLabelText('Dígito 6')).toBeTruthy()
  })

  it('avanza solo al escribir y completa en orden', async () => {
    const user = userEvent.setup()
    const done = vi.fn()
    render(<Otp onComplete={done} />)
    boxes()[0].focus()
    await user.keyboard('123456')
    expect(joined()).toBe('123456')
    expect(done).toHaveBeenCalledTimes(1)
    expect(done).toHaveBeenCalledWith('123456')
  })

  it('ignora letras y símbolos', async () => {
    const user = userEvent.setup()
    render(<Otp />)
    boxes()[0].focus()
    await user.keyboard('a1-b2 3')
    expect(joined()).toBe('123')
  })

  it('pegar el código completo rellena todas las casillas', () => {
    const done = vi.fn()
    render(<Otp onComplete={done} />)
    fireEvent.paste(boxes()[0], { clipboardData: { getData: () => ' 654 321 ' } })
    expect(joined()).toBe('654321')
    expect(done).toHaveBeenCalledWith('654321')
  })

  it('pegar un código parcial no dispara onComplete', () => {
    const done = vi.fn()
    render(<Otp onComplete={done} />)
    fireEvent.paste(boxes()[0], { clipboardData: { getData: () => '12' } })
    expect(joined()).toBe('12')
    expect(done).not.toHaveBeenCalled()
  })

  it('Backspace en una casilla vacía vuelve a la anterior y la borra', async () => {
    const user = userEvent.setup()
    render(<Otp />)
    boxes()[0].focus()
    await user.keyboard('12')
    expect(joined()).toBe('12')
    await user.keyboard('{Backspace}') // casilla 3 vacía → borra el "2"
    expect(joined()).toBe('1')
    expect(document.activeElement).toBe(boxes()[1])
  })

  it('las flechas mueven el foco', async () => {
    const user = userEvent.setup()
    render(<Otp />)
    boxes()[2].focus()
    await user.keyboard('{ArrowLeft}')
    expect(document.activeElement).toBe(boxes()[1])
    await user.keyboard('{ArrowRight}{ArrowRight}')
    expect(document.activeElement).toBe(boxes()[3])
  })

  it('marca aria-invalid cuando hay error y bloquea al estar deshabilitado', () => {
    const { rerender } = render(
      <OtpInput value="" onChange={() => {}} invalid disabled getLabel={(i) => `d${i}`} />
    )
    expect(boxes().every((b) => b.getAttribute('aria-invalid') === 'true')).toBe(true)
    expect(boxes().every((b) => b.disabled)).toBe(true)
    rerender(<OtpInput value="" onChange={() => {}} getLabel={(i) => `d${i}`} />)
    expect(boxes()[0].getAttribute('aria-invalid')).toBeNull()
  })
})

describe('AuthField', () => {
  it('asocia la etiqueta con el input', () => {
    render(<AuthField label="Correo" />)
    expect(screen.getByLabelText('Correo')).toBeTruthy()
  })

  it('error: aria-invalid, aria-describedby y role=alert', () => {
    render(<AuthField label="Correo" error="Inválido" />)
    const input = screen.getByLabelText('Correo')
    expect(input.getAttribute('aria-invalid')).toBe('true')
    const alert = screen.getByRole('alert')
    expect(alert.textContent).toBe('Inválido')
    expect(input.getAttribute('aria-describedby')).toBe(alert.id)
  })

  it('contraseña: mostrar/ocultar con aria-pressed', async () => {
    const user = userEvent.setup()
    render(<AuthField label="Clave" type="password" showLabel="Mostrar" hideLabel="Ocultar" />)
    const input = screen.getByLabelText('Clave') as HTMLInputElement
    expect(input.type).toBe('password')
    const btn = screen.getByRole('button', { name: 'Mostrar' })
    expect(btn.getAttribute('aria-pressed')).toBe('false')
    await user.click(btn)
    expect(input.type).toBe('text')
    expect(screen.getByRole('button', { name: 'Ocultar' }).getAttribute('aria-pressed')).toBe('true')
  })

  it('un campo normal no tiene botón de visibilidad', () => {
    render(<AuthField label="Nombre" />)
    expect(screen.queryByRole('button')).toBeNull()
  })
})

describe('Stepper / RuleList / StrengthMeter', () => {
  it('Stepper marca el paso actual con aria-current', () => {
    render(<Stepper steps={['A', 'B', 'C']} current={2} counter="Paso 2 de 3" />)
    const items = screen.getAllByRole('listitem')
    expect(items[1].getAttribute('aria-current')).toBe('step')
    expect(items[0].getAttribute('aria-current')).toBeNull()
  })

  it('RuleList refleja el estado de cada regla', () => {
    render(<RuleList rules={[{ ok: true, label: 'Larga' }, { ok: false, label: 'Mixta' }]} />)
    expect(screen.getByText('Larga').parentElement?.className).toContain('text-success')
    expect(screen.getByText('Mixta').parentElement?.className).toContain('text-muted-foreground')
  })

  it('StrengthMeter expone el valor como progressbar', () => {
    render(<StrengthMeter score={3} label="Seguridad" text="Buena" />)
    const bar = screen.getByRole('progressbar')
    expect(bar.getAttribute('aria-valuenow')).toBe('3')
    expect(screen.getByText('Buena')).toBeTruthy()
  })
})
