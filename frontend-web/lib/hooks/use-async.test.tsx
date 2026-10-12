// @vitest-environment jsdom
import { describe, expect, it, vi } from 'vitest'
import { act, renderHook, waitFor } from '@testing-library/react'
import { useAsync } from './use-async'

describe('useAsync', () => {
  it('empieza cargando y entrega los datos', async () => {
    const fn = vi.fn().mockResolvedValue(42)
    const { result } = renderHook(() => useAsync(fn, []))
    expect(result.current.loading).toBe(true)
    await waitFor(() => expect(result.current.loading).toBe(false))
    expect(result.current.data).toBe(42)
    expect(result.current.error).toBeUndefined()
  })

  it('expone el error y permite reintentar', async () => {
    const fn = vi.fn().mockRejectedValueOnce(new Error('x')).mockResolvedValueOnce('ok')
    const { result } = renderHook(() => useAsync(fn, []))
    await waitFor(() => expect(result.current.error).toBeTruthy())
    expect(result.current.loading).toBe(false)
    act(() => result.current.reload())
    expect(result.current.loading).toBe(true)
    await waitFor(() => expect(result.current.data).toBe('ok'))
    expect(result.current.error).toBeUndefined()
    expect(fn).toHaveBeenCalledTimes(2)
  })

  it('enabled=false no llama a la función ni muestra "cargando"', () => {
    const fn = vi.fn().mockResolvedValue(1)
    const { result } = renderHook(() => useAsync(fn, [], false))
    expect(fn).not.toHaveBeenCalled()
    expect(result.current.loading).toBe(false)
  })

  it('al habilitarse después, carga (sin parpadear en "vacío")', async () => {
    const fn = vi.fn().mockResolvedValue('dato')
    const { result, rerender } = renderHook(({ on }) => useAsync(fn, [], on), { initialProps: { on: false } })
    expect(result.current.loading).toBe(false)
    rerender({ on: true })
    expect(result.current.loading).toBe(true)
    await waitFor(() => expect(result.current.data).toBe('dato'))
  })

  it('vuelve a cargar cuando cambian las dependencias', async () => {
    const fn = vi.fn().mockImplementation(async () => 'r')
    const { rerender } = renderHook(({ id }) => useAsync(fn, [id]), { initialProps: { id: 1 } })
    await waitFor(() => expect(fn).toHaveBeenCalledTimes(1))
    rerender({ id: 2 })
    await waitFor(() => expect(fn).toHaveBeenCalledTimes(2))
  })

  it('ignora la respuesta de una carga obsoleta', async () => {
    let resolveFirst: (v: string) => void = () => {}
    const fn = vi
      .fn()
      .mockImplementationOnce(() => new Promise<string>((r) => (resolveFirst = r)))
      .mockResolvedValueOnce('nueva')
    const { result, rerender } = renderHook(({ id }) => useAsync(fn, [id]), { initialProps: { id: 1 } })
    rerender({ id: 2 })
    await waitFor(() => expect(result.current.data).toBe('nueva'))
    await act(async () => resolveFirst('vieja'))
    expect(result.current.data).toBe('nueva')
  })
})
