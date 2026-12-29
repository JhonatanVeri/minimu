// @vitest-environment jsdom
/** El estudiante entrega tareas, responde cuestionarios y publica en foros. */
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { NextIntlClientProvider } from 'next-intl'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

const get = vi.fn()
const post = vi.fn()
vi.mock('@/lib/api/client', () => ({
  apiClient: { get: (u: string) => get(u), post: (u: string, body: unknown) => post(u, body) },
}))

import { ActivityPanel, type Activity } from '@/components/student/activity-panel'
import es from '@/messages/es.json'

const t = es.studentActivities
const base: Activity = {
  id: 'a1', title: 'Taller', instructions: 'Lee', type: 'TASK', course_name: 'Historia',
  opens_at: '2026-01-01T00:00:00Z', closes_at: '2099-01-01T00:00:00Z',
  resources: [{ id: 'r1', label: 'Malo', url: 'javascript:alert(1)' }],
}
const onChange = vi.fn()

beforeEach(() => {
  get.mockReset()
  post.mockReset()
  post.mockResolvedValue({ data: {} })
})
afterEach(cleanup)

const show = (activity: Activity) => render(
  <NextIntlClientProvider locale="es" messages={es}>
    <ActivityPanel activity={activity} onClose={vi.fn()} onChange={onChange} />
  </NextIntlClientProvider>,
)

describe('actividad del estudiante', () => {
  it('entrega una tarea y no enlaza direcciones peligrosas', async () => {
    show(base)
    expect(screen.queryByText('Malo')).toBeNull()
    fireEvent.change(screen.getByRole('textbox', { name: t.answer }), { target: { value: 'Listo' } })
    fireEvent.click(screen.getByRole('button', { name: t.submit }))
    await waitFor(() => expect(post).toHaveBeenCalledWith('/lms/submissions/', { activity: 'a1', body_text: 'Listo', file_url: null }))
    expect(onChange).toHaveBeenCalled()
  })

  it('envía el cuestionario completo', async () => {
    get.mockResolvedValue({ data: { time_limit_min: null, questions: [
      { id: 'q1', question: '¿2+2?', type: 'MULTIPLE', options: [{ id: 'o1', text: '4' }] },
      { id: 'q2', question: 'Explica', type: 'OPEN', options: [] },
    ] } })
    show({ ...base, type: 'FORM' })
    const send = await screen.findByRole('button', { name: t.sendAnswers })
    expect((send as HTMLButtonElement).disabled).toBe(true)
    fireEvent.click(screen.getByRole('radio'))
    fireEvent.change(screen.getByRole('textbox', { name: 'Explica' }), { target: { value: 'porque sí' } })
    fireEvent.click(send)
    await waitFor(() => expect(post).toHaveBeenCalledWith('/lms/activities/a1/form/submit/', {
      answers: [{ question: 'q1', selected_option: 'o1' }, { question: 'q2', text_answer: 'porque sí' }],
    }))
  })

  it('publica en el foro y muestra los errores', async () => {
    get.mockResolvedValue({ data: { posts: [{ id: 'p1', author_name: 'Luz', parent: null, body: 'Hola', created_at: '2026-01-02T00:00:00Z' }] } })
    post.mockRejectedValue({ response: { data: { error: 'Foro cerrado' } } })
    show({ ...base, type: 'FORUM' })
    expect(await screen.findByText('Hola')).toBeTruthy()
    fireEvent.change(screen.getByRole('textbox', { name: t.yourPost }), { target: { value: 'Yo opino' } })
    fireEvent.click(screen.getByRole('button', { name: t.post }))
    expect((await screen.findByRole('alert')).textContent).toBe('Foro cerrado')
  })
})
