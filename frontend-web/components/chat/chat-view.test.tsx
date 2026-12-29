// @vitest-environment jsdom
/** El chat usa los campos de la API y muestra sus errores. */
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { NextIntlClientProvider } from 'next-intl'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

const get = vi.fn()
const post = vi.fn()
vi.mock('@/lib/api/client', () => ({
  apiClient: { get: (u: string) => get(u), post: (u: string, body: unknown) => post(u, body) },
}))

import { ChatView } from '@/components/chat/chat-view'
import es from '@/messages/es.json'
import { useAuthStore } from '@/stores/auth.store'

const routes: Record<string, unknown> = {
  '/chat/conversations/': [{ id: 'v1', user_a: 'u1', user_a_name: 'Yo', user_b: 'u2', user_b_name: 'Luz', last_message_body: 'Hola' }],
  '/chat/channels/': [],
  '/chat/conversations/v1/messages/': [{ id: 'm1', sender: 'u2', sender_name: 'Luz', body: 'Hola profe', sent_at: '2026-03-01T10:00:00Z' }],
}

beforeEach(() => {
  get.mockReset()
  post.mockReset()
  get.mockImplementation(async (url: string) => ({ data: routes[url] ?? [] }))
  useAuthStore.setState({ user: { id: 'u1', name: 'Yo', email: 'y@x.co', role: 'TEACHER' }, institution: null })
})
afterEach(cleanup)

const show = () => render(<NextIntlClientProvider locale="es" messages={es}><ChatView /></NextIntlClientProvider>)

describe('chat', () => {
  it('lista conversaciones y envía el mensaje como body', async () => {
    post.mockResolvedValue({ data: {} })
    show()
    fireEvent.click(await screen.findByText('Luz'))
    expect(await screen.findByText('Hola profe')).toBeTruthy()
    fireEvent.change(screen.getByPlaceholderText(es.chat.placeholder), { target: { value: 'Buenas' } })
    fireEvent.click(screen.getByRole('button', { name: es.chat.send }))
    await waitFor(() => expect(post).toHaveBeenCalledWith('/chat/conversations/v1/messages/', { body: 'Buenas' }))
  })

  it('muestra el error de la API', async () => {
    post.mockRejectedValue({ response: { data: { error: 'No puedes iniciar una conversación con esa persona.' } } })
    routes['/chat/contacts/'] = [{ id: 'u3', name: 'Ana', role: 'STUDENT', institution: 'i1' }]
    show()
    fireEvent.click(await screen.findByRole('button', { name: new RegExp(es.chat.newMessage) }))
    fireEvent.click(await screen.findByText('Ana'))
    expect((await screen.findByRole('alert')).textContent).toContain('No puedes iniciar')
  })
})
