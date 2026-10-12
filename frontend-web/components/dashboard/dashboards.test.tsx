// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { cleanup, render, screen, waitFor, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { NextIntlClientProvider } from 'next-intl'
import es from '../../messages/es.json'
import en from '../../messages/en.json'

vi.mock('next/navigation', () => ({ usePathname: () => '/', useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }) }))
vi.mock('next/link', () => ({
  default: ({ href, children, ...rest }: { href: string; children: React.ReactNode }) => (
    <a href={href} {...rest}>
      {children}
    </a>
  ),
}))

type Route = unknown | Error | (() => unknown)
let routes: Record<string, Route> = {}
const calls: string[] = []
const apiGet = vi.fn(async (url: string) => {
  calls.push(url)
  const key = Object.keys(routes)
    .sort((a, b) => b.length - a.length)
    .find((k) => url.startsWith(k))
  if (!key) throw new Error(`sin ruta simulada: ${url}`)
  const r = routes[key]
  const v = typeof r === 'function' ? (r as () => unknown)() : r
  if (v instanceof Error) throw v
  return { data: v }
})
vi.mock('@/lib/api/client', () => ({ apiClient: { get: (u: string) => apiGet(u), patch: vi.fn() } }))

let padre: { activeChild: { id: string; name: string } | null; loading: boolean } = { activeChild: null, loading: false }
vi.mock('@/app/(padre)/padre-context', () => ({ usePadre: () => padre }))

import RectorDashboard from '@/app/(rector)/r-dashboard/page'
import DocenteDashboard from '@/app/(docente)/d-dashboard/page'
import EstudianteDashboard from '@/app/(estudiante)/e-dashboard/page'
import PadreDashboard from '@/app/(padre)/p-dashboard/page'
import SuperAdminDashboard from '@/app/(superadmin)/sa-dashboard/page'
import { useAuthStore } from '@/stores/auth.store'

function view(ui: React.ReactElement, messages = es, locale = 'es') {
  return render(
    <NextIntlClientProvider locale={locale} messages={messages}>
      {ui}
    </NextIntlClientProvider>
  )
}
const signIn = (role: string, name = 'Rosa Rectora', inst: object | null = { id: 'i1', name: 'Colegio San José', grading_max: 5 }) =>
  useAuthStore.setState({
    isAuthenticated: true,
    user: { id: 'u1', name, email: 'x@y.co', role },
    institution: inst as never,
  })

beforeEach(() => {
  routes = {}
  calls.length = 0
  apiGet.mockClear()
  padre = { activeChild: null, loading: false }
  useAuthStore.setState({ isAuthenticated: false, user: null, institution: null })
})
afterEach(cleanup)

describe('Dashboard del rector', () => {
  const ok = () => {
    routes = {
      '/students/?': [1, 2, 3],
      '/institutions/staff/': [1, 2],
      '/academic/subjects/': [1],
      '/academic/groups/': [1, 2, 3, 4],
      '/academic/periods/': [{ name: '2026-1', is_active: false }, { name: '2026-2', is_active: true }],
      '/notifications/': [{ id: 'n1', type: 'GRADE_PUBLISHED', sent_at: new Date().toISOString() }],
    }
  }

  it('muestra métricas, período activo y avisos reales', async () => {
    ok()
    signIn('RECTOR')
    view(<RectorDashboard />)
    expect((await screen.findAllByText('2026-2')).length).toBeGreaterThan(0)
    const students = screen.getByRole('link', { name: 'Estudiantes: 3' })
    expect(students.getAttribute('href')).toBe('/r-estudiantes')
    expect(screen.getByRole('link', { name: 'Grupos: 4' })).toBeTruthy()
    expect(screen.getByText('● En curso')).toBeTruthy()
    expect(screen.getByText('Se publicó una nota')).toBeTruthy()
    expect(screen.getByRole('heading', { level: 1 }).textContent).toMatch(/Rosa/)
  })

  it('consulta cada endpoint con la institución', async () => {
    ok()
    signIn('RECTOR')
    view(<RectorDashboard />)
    await screen.findAllByText('2026-2')
    expect(calls).toContain('/students/?institution_id=i1')
    expect(calls).toContain('/academic/periods/?institution_id=i1')
  })

  it('sin período activo usa el primero; sin períodos, avisa', async () => {
    ok()
    routes['/academic/periods/'] = [{ name: 'Único' }]
    signIn('RECTOR')
    view(<RectorDashboard />)
    expect(await screen.findAllByText('Único')).toBeTruthy()
    cleanup()
    routes['/academic/periods/'] = []
    view(<RectorDashboard />)
    expect(await screen.findByText('Sin período definido')).toBeTruthy()
  })

  it('un fallo parcial no tumba el dashboard', async () => {
    ok()
    routes['/students/?'] = new Error('500')
    signIn('RECTOR')
    view(<RectorDashboard />)
    expect(await screen.findByRole('link', { name: 'Estudiantes: 0' })).toBeTruthy()
    expect(screen.queryByRole('alert')).toBeNull()
  })

  it('si falla todo lo esencial muestra el error y se puede reintentar', async () => {
    const user = userEvent.setup()
    const boom = new Error('red')
    routes = {
      '/students/?': boom,
      '/institutions/staff/': boom,
      '/academic/subjects/': boom,
      '/academic/groups/': boom,
      '/academic/periods/': boom,
      '/notifications/': boom,
    }
    signIn('RECTOR')
    view(<RectorDashboard />)
    const alert = await screen.findByRole('alert')
    expect(alert.textContent).toContain('No pudimos cargar los datos.')
    ok()
    await user.click(within(alert).getByRole('button', { name: 'Reintentar' }))
    expect((await screen.findAllByText('2026-2')).length).toBeGreaterThan(0)
    expect(screen.queryByRole('alert')).toBeNull()
  })

  it('sin avisos muestra el estado vacío', async () => {
    ok()
    routes['/notifications/'] = []
    signIn('RECTOR')
    view(<RectorDashboard />)
    expect(await screen.findByText('Sin avisos pendientes')).toBeTruthy()
  })

  it('sin institución no consulta nada', () => {
    signIn('RECTOR', 'Rosa', null)
    view(<RectorDashboard />)
    expect(apiGet).not.toHaveBeenCalled()
  })

  it('los textos siguen el idioma', async () => {
    ok()
    signIn('RECTOR')
    view(<RectorDashboard />, en as never, 'en')
    expect(await screen.findByRole('link', { name: 'Students: 3' })).toBeTruthy()
    expect(screen.getByText('Quick actions')).toBeTruthy()
  })
})

describe('Dashboard del docente', () => {
  const course = (id: string, active: boolean, group = 'A') => ({
    id,
    subject: { id: 's' + id, name: 'Matemáticas ' + id },
    group: { id: 'g' + group, name: group },
    academic_period: { id: 'p', name: '2026-2', is_active: active },
  })

  it('separa cursos activos, total y grupos únicos', async () => {
    routes = { '/academic/courses/': [course('1', true, 'A'), course('2', true, 'A'), course('3', false, 'B')] }
    signIn('TEACHER', 'Daniel Docente')
    view(<DocenteDashboard />)
    expect(await screen.findByRole('link', { name: 'Cursos activos: 2' })).toBeTruthy()
    expect(screen.getByRole('link', { name: 'Total de cursos: 3' })).toBeTruthy()
    expect(screen.getByRole('link', { name: 'Grupos: 2' })).toBeTruthy()
    expect(screen.getByText('Matemáticas 1')).toBeTruthy()
    expect(screen.queryByText('Matemáticas 3')).toBeNull() // inactivo
    expect(screen.getByText('2 cursos')).toBeTruthy()
  })

  it('un solo curso usa el singular', async () => {
    routes = { '/academic/courses/': [course('1', true)] }
    signIn('TEACHER')
    view(<DocenteDashboard />)
    expect(await screen.findByText('1 curso')).toBeTruthy()
  })

  it('sin cursos activos muestra el estado vacío', async () => {
    routes = { '/academic/courses/': [course('1', false)] }
    signIn('TEACHER')
    view(<DocenteDashboard />)
    expect(await screen.findByText('No tienes cursos activos este período')).toBeTruthy()
  })

  it('error con reintento', async () => {
    const user = userEvent.setup()
    routes = { '/academic/courses/': new Error('x') }
    signIn('TEACHER')
    view(<DocenteDashboard />)
    await user.click(await screen.findByRole('button', { name: 'Reintentar' }))
    routes = { '/academic/courses/': [course('1', true)] }
    await user.click(await screen.findByRole('button', { name: 'Reintentar' }))
    expect(await screen.findByText('Matemáticas 1')).toBeTruthy()
  })
})

describe('Dashboard del estudiante', () => {
  const grade = (id: string, score: number, subject: string) => ({
    id,
    score,
    course: { subject: { name: subject } },
    academic_period: { name: '2026-2' },
  })
  const student = { grade_name: 'Décimo', group_name: '10-A', document_number: '123456', enrolled_at: '2025-02-10T00:00:00Z' }

  it('calcula el promedio y muestra grado, grupo y datos personales', async () => {
    routes = { '/students/u1/': student, '/grades/': [grade('1', 4.5, 'Física'), grade('2', 3.5, 'Química')] }
    signIn('STUDENT', 'Elena Estudiante')
    view(<EstudianteDashboard />)
    expect(await screen.findByText('4.0')).toBeTruthy() // (4.5 + 3.5) / 2
    expect(screen.getByRole('link', { name: 'Notas registradas: 2' }).getAttribute('href')).toBe('/e-notas')
    expect(screen.getAllByText('Décimo').length).toBeGreaterThan(0)
    expect(screen.getAllByText('10-A').length).toBeGreaterThan(0)
    expect(screen.getByText('123456')).toBeTruthy()
    expect(screen.getByText('Física')).toBeTruthy()
  })

  it('consulta con el id del estudiante y la institución', async () => {
    routes = { '/students/u1/': student, '/grades/': [] }
    signIn('STUDENT')
    view(<EstudianteDashboard />)
    await screen.findByText('Sin calificaciones aún')
    expect(calls).toContain('/students/u1/')
    expect(calls).toContain('/grades/?student_id=u1&institution_id=i1')
  })

  it('sin notas: promedio con guion y estado vacío', async () => {
    routes = { '/students/u1/': student, '/grades/': [] }
    signIn('STUDENT')
    view(<EstudianteDashboard />)
    expect(await screen.findByText('Sin calificaciones aún')).toBeTruthy()
    expect(screen.getByText('Promedio general').parentElement?.textContent).toContain('—')
  })

  it('las notas bajas se marcan como peligro y las altas como éxito', async () => {
    routes = { '/students/u1/': student, '/grades/': [grade('1', 2.0, 'Mate'), grade('2', 4.8, 'Arte')] }
    signIn('STUDENT')
    view(<EstudianteDashboard />)
    const low = await screen.findByText('2.0')
    const high = screen.getByText('4.8')
    expect(low.className).toContain('text-destructive')
    expect(high.className).toContain('text-success')
  })

  it('si solo falla una de las dos consultas igual muestra lo que llegó', async () => {
    routes = { '/students/u1/': new Error('404'), '/grades/': [grade('1', 4, 'Mate')] }
    signIn('STUDENT')
    view(<EstudianteDashboard />)
    expect(await screen.findByText('Mate')).toBeTruthy()
    expect(screen.queryByRole('alert')).toBeNull()
  })

  it('si fallan ambas muestra error', async () => {
    routes = { '/students/u1/': new Error('x'), '/grades/': new Error('y') }
    signIn('STUDENT')
    view(<EstudianteDashboard />)
    expect(await screen.findByRole('alert')).toBeTruthy()
  })
})

describe('Dashboard de padres', () => {
  it('mientras carga a los hijos muestra esqueletos', () => {
    padre = { activeChild: null, loading: true }
    signIn('PARENT', 'Pablo Padre')
    view(<PadreDashboard />)
    expect(document.querySelector('[aria-busy="true"]')).toBeTruthy()
  })

  it('sin hijos vinculados lo explica', () => {
    padre = { activeChild: null, loading: false }
    signIn('PARENT')
    view(<PadreDashboard />)
    expect(screen.getByText('Sin hijos vinculados')).toBeTruthy()
    expect(screen.getByText('Contacta al rector')).toBeTruthy()
    expect(apiGet).not.toHaveBeenCalled()
  })

  it('con hijo activo muestra su resumen y enlaces de padres', async () => {
    padre = { activeChild: { id: 'c1', name: 'Camila Pérez' }, loading: false }
    routes = { '/students/c1/': { grade_name: 'Sexto', group_name: '6-B' }, '/grades/': [{ id: 'g', score: 4, course: { subject: { name: 'Inglés' } } }] }
    signIn('PARENT')
    view(<PadreDashboard />)
    expect(await screen.findByText('Inglés')).toBeTruthy()
    expect(screen.getByText(/Viendo a Camila Pérez/)).toBeTruthy()
    expect(screen.getByRole('link', { name: 'Notas registradas: 1' }).getAttribute('href')).toBe('/p-notas')
    expect(calls).toContain('/students/c1/')
  })
})

describe('Dashboard del superadmin', () => {
  const inst = (id: string, name: string, status: string, created: string) => ({ id, name, nit: id + '0', status, created_at: created })
  const ok = () => {
    routes = {
      '/institutions/': [
        inst('1', 'Colegio Viejo', 'ACTIVE', '2025-01-01'),
        inst('2', 'Colegio Nuevo', 'ACTIVE', '2026-09-01'),
        inst('3', 'Colegio Parado', 'SUSPENDED', '2026-01-01'),
      ],
      '/auth/users/': [
        { role: 'RECTOR', is_active: true },
        { role: 'TEACHER', is_active: true },
        { role: 'TEACHER', is_active: false },
        { role: 'STUDENT', is_active: true },
        { role: 'PARENT', is_active: true },
      ],
      '/notifications/': [{ id: 'n', type: 'CREDENTIALS_SENT', sent_at: new Date().toISOString(), success: false }],
    }
  }
  const reqRoutes = () => {
    routes['/solicitudes/list/?status=PENDING'] = [1, 2]
    routes['/solicitudes/list/?status=APPROVED'] = [1, 2, 3, 4, 5, 6]
    routes['/solicitudes/list/?status=REJECTED'] = [1]
  }

  it('muestra instituciones, usuarios por rol y solicitudes', async () => {
    ok()
    reqRoutes()
    signIn('SUPERADMIN', 'Sofía Superadmin')
    view(<SuperAdminDashboard />)
    expect(await screen.findByRole('link', { name: 'Instituciones activas: 2' })).toBeTruthy()
    expect(screen.getByRole('link', { name: 'Solicitudes pendientes: 2' })).toBeTruthy()
    expect(screen.getByRole('link', { name: 'Usuarios totales: 5' })).toBeTruthy()
    const dts = screen.getAllByRole('term').map((e) => [e.textContent, e.nextElementSibling?.textContent])
    expect(dts).toContainEqual(['Docente', '2'])
    expect(dts).toContainEqual(['Otros', '1']) // PARENT
  })

  it('las barras de solicitudes reflejan el porcentaje', async () => {
    ok()
    reqRoutes()
    signIn('SUPERADMIN')
    view(<SuperAdminDashboard />)
    await screen.findByRole('link', { name: 'Instituciones activas: 2' })
    const approved = screen.getByRole('progressbar', { name: 'Solicitudes aprobadas' })
    expect(approved.getAttribute('aria-valuenow')).toBe('67') // 6 de 9
    expect(screen.getByRole('progressbar', { name: 'Rechazadas' }).getAttribute('aria-valuenow')).toBe('11')
  })

  it('ordena las últimas instituciones por fecha, la más reciente primero', async () => {
    ok()
    reqRoutes()
    signIn('SUPERADMIN')
    view(<SuperAdminDashboard />)
    await screen.findByRole('link', { name: 'Instituciones activas: 2' })
    const names = screen.getAllByText(/^Colegio /).map((e) => e.textContent)
    expect(names.indexOf('Colegio Nuevo')).toBeLessThan(names.indexOf('Colegio Parado'))
    expect(names.indexOf('Colegio Parado')).toBeLessThan(names.indexOf('Colegio Viejo'))
    expect(screen.getByText('Suspendida')).toBeTruthy()
  })

  it('la actividad reciente es opcional: si falla, estado vacío', async () => {
    ok()
    reqRoutes()
    routes['/notifications/'] = new Error('404')
    signIn('SUPERADMIN')
    view(<SuperAdminDashboard />)
    expect(await screen.findByText('Sin actividad reciente')).toBeTruthy()
    expect(screen.queryByRole('alert')).toBeNull()
  })

  it('un envío fallido se marca como tal', async () => {
    ok()
    reqRoutes()
    signIn('SUPERADMIN')
    view(<SuperAdminDashboard />)
    expect(await screen.findByText('Falló el envío')).toBeTruthy()
    expect(screen.getByText('Te enviamos tus credenciales')).toBeTruthy()
  })

  it('si falla una consulta esencial muestra error con reintento', async () => {
    const user = userEvent.setup()
    ok()
    reqRoutes()
    routes['/institutions/'] = new Error('500')
    signIn('SUPERADMIN')
    view(<SuperAdminDashboard />)
    const retry = await screen.findByRole('button', { name: 'Reintentar' })
    routes['/institutions/'] = [inst('9', 'Colegio Único', 'ACTIVE', '2026-01-01')]
    await user.click(retry)
    await waitFor(() => expect(screen.getAllByText('Colegio Único').length).toBeGreaterThan(0))
  })
})
