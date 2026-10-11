// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { cleanup, render, screen, waitFor } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { NextIntlClientProvider } from 'next-intl'
import es from '../../messages/es.json'
import en from '../../messages/en.json'

const push = vi.fn()
const refresh = vi.fn()
let pathname = '/r-dashboard'
vi.mock('next/navigation', () => ({
  usePathname: () => pathname,
  useRouter: () => ({ push, refresh, replace: vi.fn() }),
}))
vi.mock('next/link', () => ({
  default: ({ href, children, ...rest }: { href: string; children: React.ReactNode }) => (
    <a href={href} {...rest}>
      {children}
    </a>
  ),
}))
const apiGet = vi.fn()
vi.mock('@/lib/api/client', () => ({ apiClient: { get: (...a: unknown[]) => apiGet(...a), patch: vi.fn() } }))
vi.mock('sonner', () => ({ toast: { error: vi.fn(), success: vi.fn() } }))

import { AppShell } from './app-shell'
import { useAuthStore } from '@/stores/auth.store'

function renderShell(shell: Parameters<typeof AppShell>[0]['shell'], messages = es, locale = 'es') {
  return render(
    <NextIntlClientProvider locale={locale} messages={messages}>
      <AppShell shell={shell}>
        <p>contenido de la página</p>
      </AppShell>
    </NextIntlClientProvider>
  )
}

const rector = { id: '1', name: 'Rosa Rectora', email: 'rosa@colegio.edu.co', role: 'RECTOR' }
const institution = { id: 'i1', name: 'Colegio San José', logo_url: null, primary_color: '#2E5E1E' }

function signIn(user = rector) {
  useAuthStore.setState({
    isAuthenticated: true,
    user,
    institution: institution as never,
    accessToken: 't',
    refreshToken: 'r',
  })
}

beforeEach(() => {
  pathname = '/r-dashboard'
  push.mockClear()
  apiGet.mockReset()
  apiGet.mockResolvedValue({ data: [] })
  window.localStorage.clear()
  useAuthStore.setState({ isAuthenticated: false, user: null, institution: null, accessToken: null, refreshToken: null })
})
afterEach(cleanup)

describe('AppShell — acceso', () => {
  it('sin sesión no pinta nada y envía a /login', async () => {
    renderShell('rector')
    expect(screen.queryByText('contenido de la página')).toBeNull()
    await waitFor(() => expect(push).toHaveBeenCalledWith('/login'))
  })

  it('con otro rol redirige según el shell', async () => {
    signIn({ ...rector, role: 'TEACHER' })
    renderShell('rector')
    await waitFor(() => expect(push).toHaveBeenCalledWith('/login'))
    expect(screen.queryByText('contenido de la página')).toBeNull()
  })

  it('un no-superadmin en el shell superadmin vuelve a /dashboard', async () => {
    signIn()
    renderShell('superadmin')
    await waitFor(() => expect(push).toHaveBeenCalledWith('/dashboard'))
  })

  it('con el rol correcto muestra el contenido y no redirige', async () => {
    signIn()
    renderShell('rector')
    expect(await screen.findByText('contenido de la página')).toBeTruthy()
    expect(push).not.toHaveBeenCalled()
  })
})

describe('AppShell — navegación', () => {
  it('lista las secciones del rol con sus enlaces', async () => {
    signIn()
    renderShell('rector')
    const nav = (await screen.findAllByRole('navigation', { name: 'Menú principal' }))[0]
    const links = Array.from(nav.querySelectorAll('a')).map((a) => [a.textContent, a.getAttribute('href')])
    expect(links).toContainEqual(['Estudiantes', '/r-estudiantes'])
    expect(links).toContainEqual(['Analítica', '/r-analytics'])
    expect(links).toHaveLength(9)
  })

  it('marca la sección actual con aria-current y la muestra en las migas', async () => {
    pathname = '/r-estudiantes/42'
    signIn()
    renderShell('rector')
    const nav = (await screen.findAllByRole('navigation', { name: 'Menú principal' }))[0]
    const current = nav.querySelector('[aria-current="page"]')
    expect(current?.getAttribute('href')).toBe('/r-estudiantes')
    const crumbs = screen.getByRole('navigation', { name: 'Ruta de navegación' })
    expect(crumbs.textContent).toContain('Colegio San José')
    expect(crumbs.querySelector('[aria-current="page"]')?.textContent).toBe('Estudiantes')
    // la raíz enlaza al inicio del rol
    expect(crumbs.querySelector('a')?.getAttribute('href')).toBe('/r-dashboard')
  })

  it('los textos del shell siguen el idioma', async () => {
    signIn()
    renderShell('rector', en as never, 'en')
    expect(await screen.findByText('Students')).toBeTruthy()
    expect(screen.getAllByText('Principal').length).toBeGreaterThan(0) // rol RECTOR en inglés
    expect(screen.getByRole('link', { name: 'Skip to content' })).toBeTruthy()
  })

  it('incluye un enlace para saltar al contenido', async () => {
    signIn()
    renderShell('rector')
    const skip = await screen.findByRole('link', { name: 'Saltar al contenido' })
    expect(skip.getAttribute('href')).toBe('#main')
    expect(document.getElementById('main')).toBeTruthy()
  })
})

describe('AppShell — barra lateral', () => {
  it('se contrae y recuerda la preferencia', async () => {
    const user = userEvent.setup()
    signIn()
    renderShell('rector')
    const toggle = await screen.findByRole('button', { name: 'Contraer menú lateral' })
    expect(toggle.getAttribute('aria-expanded')).toBe('true')
    await user.click(toggle)
    expect(window.localStorage.getItem('minimu-sidebar')).toBe('collapsed')
    const expand = await screen.findByRole('button', { name: 'Expandir menú lateral' })
    expect(expand.getAttribute('aria-expanded')).toBe('false')
    await user.click(expand)
    expect(window.localStorage.getItem('minimu-sidebar')).toBe('open')
  })

  it('contraída, los enlaces conservan su nombre accesible', async () => {
    window.localStorage.setItem('minimu-sidebar', 'collapsed')
    signIn()
    renderShell('rector')
    expect(await screen.findByRole('link', { name: 'Estudiantes' })).toBeTruthy()
  })
})

describe('AppShell — cabecera', () => {
  it('muestra nombre y rol del usuario', async () => {
    signIn()
    renderShell('rector')
    const btn = await screen.findByRole('button', { name: 'Menú de usuario' })
    expect(btn.textContent).toContain('Rosa Rectora')
    expect(btn.textContent).toContain('Rector')
  })

  it('cerrar sesión limpia el store', async () => {
    const user = userEvent.setup()
    // jsdom no implementa la navegación; se evita el error de "not implemented".
    Object.defineProperty(window, 'location', { value: { href: '/' }, writable: true })
    signIn()
    renderShell('rector')
    await user.click(await screen.findByRole('button', { name: 'Menú de usuario' }))
    await user.click(await screen.findByRole('menuitem', { name: /Cerrar sesión/ }))
    expect(useAuthStore.getState().isAuthenticated).toBe(false)
    expect(window.location.href).toBe('/login')
  })

  it('pide notificaciones salvo a padres', async () => {
    signIn()
    renderShell('rector')
    await screen.findByText('contenido de la página')
    await waitFor(() => expect(apiGet).toHaveBeenCalledWith('/notifications/'))
    cleanup()
    apiGet.mockClear()
    pathname = '/p-dashboard'
    signIn({ ...rector, role: 'PARENT' })
    renderShell('padre')
    await screen.findByText('contenido de la página')
    expect(apiGet).not.toHaveBeenCalledWith('/notifications/')
  })

  it('cuenta las notificaciones nuevas y las marca como vistas al abrir', async () => {
    const user = userEvent.setup()
    apiGet.mockResolvedValue({
      data: [
        { id: 'a', type: 'GRADE_PUBLISHED', sent_at: '2026-10-11T10:00:00Z' },
        { id: 'b', type: 'USER_CREATED', sent_at: '2026-10-10T10:00:00Z' },
      ],
    })
    signIn()
    renderShell('rector')
    const bell = await screen.findByRole('button', { name: /Notificaciones \(2 nuevas\)/ })
    await user.click(bell)
    expect(await screen.findByText('Se publicó una nota')).toBeTruthy()
    expect(window.localStorage.getItem('minimu-notif-seen')).toBe('2026-10-11T10:00:00Z')
  })

  it('si falla la carga muestra un aviso en lugar de romper', async () => {
    const user = userEvent.setup()
    apiGet.mockRejectedValue(new Error('x'))
    signIn()
    renderShell('rector')
    await user.click(await screen.findByRole('button', { name: 'Notificaciones' }))
    expect(await screen.findByText('No se pudieron cargar las notificaciones.')).toBeTruthy()
  })
})
