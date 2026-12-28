// @vitest-environment jsdom
/** Las analíticas salen de los promedios y del estado por curso que calcula la API. */
import { cleanup, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

const get = vi.fn()
vi.mock('@/lib/api/client', () => ({ apiClient: { get: (u: string) => get(u) } }))

import Analytics from '@/app/(rector)/r-analytics/page'
import { useAuthStore } from '@/stores/auth.store'

afterEach(cleanup)

const routes: Record<string, unknown> = {
  '/academic/periods/': [{ id: 'p1', name: '2026-1', is_active: true }],
  '/students/': [{ user: 's1', name: 'Camila' }],
  '/lms/course-status/': [{ id: 'r1', student_name: 'Pedro', course_name: 'Historia', missing_count: 3, status: 'AT_RISK' }],
  '/analytics/student-avg/': [{ student_id: 's1', average: 4.6, total_courses: 2, passed_courses: 2 }],
}

describe('analíticas del rector', () => {
  it('muestra promedios con nombre y estudiantes en riesgo por entregas', async () => {
    useAuthStore.setState({ institution: { id: 'i1', grading_min: 0, grading_max: 5 } as never })
    get.mockImplementation(async (url: string) => ({ data: routes[url.split('?')[0]] ?? [] }))
    render(<Analytics />)
    expect(await screen.findByText('Pedro')).toBeTruthy()
    expect(screen.getAllByText('Camila').length).toBeGreaterThan(0)
  })

  it('si la API falla no asegura que no hay riesgo', async () => {
    useAuthStore.setState({ institution: { id: 'i1' } as never })
    get.mockRejectedValue(new Error('500'))
    render(<Analytics />)
    expect((await screen.findByRole('alert')).textContent).toContain('No se pudieron cargar')
    expect(screen.queryByText('Sin estudiantes en riesgo')).toBeNull()
  })
})
