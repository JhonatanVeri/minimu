// @vitest-environment jsdom
/** Pantallas de notas, cursos, actividades y entregas con las respuestas tal como las envía la API. */
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { NextIntlClientProvider } from 'next-intl'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

const get = vi.fn()
const post = vi.fn()
let routes: Record<string, unknown> = {}
vi.mock('@/lib/api/client', () => ({
  apiClient: { get: (u: string) => get(u), post: (u: string, body: unknown) => post(u, body) },
}))
vi.mock('next/navigation', () => ({ useRouter: () => ({ push: vi.fn() }) }))
vi.mock('@/app/(padre)/padre-context', () => ({
  usePadre: () => ({ activeChild: { id: 's1', name: 'Camila' }, loading: false }),
}))

import RectorNotas from '@/app/(rector)/r-notas/page'
import DocenteNotas from '@/app/(docente)/d-calificaciones/page'
import Actividades from '@/app/(docente)/d-actividades/page'
import Cursos from '@/app/(docente)/d-cursos/page'
import MisNotas from '@/app/(estudiante)/e-notas/page'
import MisActividades from '@/app/(estudiante)/e-actividades/page'
import NotasHijo from '@/app/(padre)/p-notas/page'
import es from '@/messages/es.json'
import { useAuthStore } from '@/stores/auth.store'

const course = {
  id: 'c1', subject: 'sub1', subject_name: 'Historia', group: 'g1', group_name: 'A',
  institution: 'i1', academic_period: 'p1', period_name: '2026-1', period_is_active: true,
}
const record = {
  id: 'n1', student: 's1', student_name: 'Camila', course: 'c1', course_name: 'Historia',
  academic_period: 'p1', period_name: '2026-1', score: '4.50', notes: '', created_at: '2026-03-01T10:00:00Z',
}

beforeEach(() => {
  routes = {
    '/grades/': [record],
    '/students/': [{ user: 's1', name: 'Camila', group: 'g1' }],
    '/academic/courses/': [course, { ...course, id: 'c2', subject_name: 'Arte', group: 'otro' }],
    '/academic/periods/': [{ id: 'p1', name: '2026-1', is_active: true }],
    '/lms/activities/': [{ id: 'a1', title: 'Taller', type: 'PDF', course: 'c1', week_number: 3, is_graded: true,
      opens_at: '2026-03-01T10:00:00Z', closes_at: '2026-03-08T10:00:00Z' }],
    '/lms/weeks/': [],
    '/lms/submissions/': [{ id: 'e1', activity_title: 'Ensayo', course_name: 'Historia', status: 'GRADED',
      score: '3.80', activity_closes_at: '2026-03-08T10:00:00Z' }],
  }
  get.mockImplementation(async (url: string) => ({ data: routes[url.split('?')[0]] ?? [] }))
  post.mockReset()
  post.mockResolvedValue({ data: { id: 'w1' } })
  useAuthStore.setState({
    isAuthenticated: true,
    user: { id: 's1', name: 'Camila', email: 'c@x.co', role: 'STUDENT' },
    institution: { id: 'i1', name: 'Colegio', grading_min: '0.00', grading_max: '5.00' } as never,
  })
})
afterEach(cleanup)

const select = (element: Element, value: string) => fireEvent.change(element, { target: { value } })

describe.each([['rector', RectorNotas], ['docente', DocenteNotas]])('notas del %s', (_, Page) => {
  it('muestra una nota existente y registra otra con los campos de la API', async () => {
    render(<Page />)
    expect(await screen.findByText('Camila', { selector: 'span' })).toBeTruthy()
    fireEvent.click(screen.getByRole('button', { name: /Registrar nota/ }))
    const student = screen.getByRole('option', { name: 'Camila' }).closest('select')!
    select(student, 's1')
    expect(screen.queryByRole('option', { name: /Arte —/ })).toBeNull() // es de otro grupo
    select(screen.getByRole('option', { name: 'Historia — 2026-1' }).closest('select')!, 'c1')
    select(screen.getByPlaceholderText('Ej: 4.5'), '4')
    fireEvent.click(screen.getAllByRole('button', { name: /Registrar nota/ }).at(-1)!)
    await waitFor(() => expect(post).toHaveBeenCalledWith('/grades/', {
      student: 's1', course: 'c1', academic_period: 'p1', institution: 'i1', score: 4, notes: '',
    }))
  })
})

describe('pantallas de lectura', () => {
  it.each([['estudiante', MisNotas], ['padre', NotasHijo]])('notas del %s', async (_, Page) => {
    render(<Page />)
    expect(await screen.findByRole('cell', { name: 'Historia' })).toBeTruthy()
    expect(screen.getByRole('cell', { name: '4.5' })).toBeTruthy()
  })

  it('entregas del estudiante', async () => {
    render(<NextIntlClientProvider locale="es" messages={es}><MisActividades /></NextIntlClientProvider>)
    expect(await screen.findByText('Ensayo')).toBeTruthy()
    expect(screen.getByText('3.8')).toBeTruthy()
  })

  it('cursos del docente, también en «Todos»', async () => {
    render(<Cursos />)
    expect((await screen.findAllByText('Historia')).length).toBe(1)
    fireEvent.click(screen.getByRole('button', { name: 'Todos' }))
    expect(screen.getByText('Arte')).toBeTruthy()
  })
})

describe('actividades del docente', () => {
  it('crea la semana y la actividad con curso e institución', async () => {
    const { container } = render(<Actividades />)
    expect(await screen.findByText('Semana 3')).toBeTruthy()
    fireEvent.click(screen.getByRole('button', { name: /Nueva actividad/ }))
    select(screen.getByPlaceholderText('Ej: Taller de Álgebra'), 'Mapa')
    select(screen.getByRole('option', { name: 'Historia — Grupo A' }).closest('select')!, 'c1')
    const [opens, closes] = container.querySelectorAll('input[type="datetime-local"]')
    select(opens, '2026-03-01T08:00')
    select(closes, '2026-03-02T08:00')
    fireEvent.click(screen.getByRole('button', { name: /Crear actividad/ }))
    await waitFor(() => expect(post).toHaveBeenCalledTimes(2))
    const ids = { course: 'c1', institution: 'i1' }
    expect(post.mock.calls[0]).toEqual(['/lms/weeks/', expect.objectContaining({ ...ids, week_number: 1 })])
    expect(post.mock.calls[1]).toEqual(['/lms/activities/', expect.objectContaining({ ...ids, course_week: 'w1' })])
  })
})
