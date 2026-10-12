import { beforeEach, describe, expect, it, vi } from 'vitest'

const get = vi.fn()
const post = vi.fn()
const patch = vi.fn()
vi.mock('./client', () => ({ apiClient: { get: (...a: unknown[]) => get(...a), post: (...a: unknown[]) => post(...a), patch: (...a: unknown[]) => patch(...a) } }))

import { requestsService } from './requests.service'

beforeEach(() => {
  get.mockReset().mockResolvedValue({ data: [] })
  post.mockReset().mockResolvedValue({ data: {} })
  patch.mockReset().mockResolvedValue({ data: {} })
})

// Las rutas deben coincidir con backend/requests_app/urls.py.
describe('requestsService (rutas del backend)', () => {
  it('lista en /solicitudes/ con filtro opcional', async () => {
    await requestsService.getAll()
    expect(get).toHaveBeenLastCalledWith('/solicitudes/')
    await requestsService.getAll('PENDING')
    expect(get).toHaveBeenLastCalledWith('/solicitudes/?status=PENDING')
  })
  it('crea con POST /solicitudes/', async () => {
    await requestsService.create({ institution_name: 'X' })
    expect(post).toHaveBeenCalledWith('/solicitudes/', { institution_name: 'X' })
  })
  it('aprueba con PATCH /solicitudes/<id>/review/', async () => {
    await requestsService.approve('abc')
    expect(patch).toHaveBeenCalledWith('/solicitudes/abc/review/', { action: 'approve' })
  })
  it('rechaza con motivo en la misma ruta', async () => {
    await requestsService.reject('abc', 'datos incompletos')
    expect(patch).toHaveBeenCalledWith('/solicitudes/abc/review/', { action: 'reject', rejection_reason: 'datos incompletos' })
  })
})
