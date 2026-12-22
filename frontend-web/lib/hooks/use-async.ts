'use client'

import { useCallback, useEffect, useRef, useState } from 'react'

export interface AsyncState<T> {
  data: T | undefined
  loading: boolean
  error: unknown
  /** Vuelve a ejecutar la carga (botón "Reintentar"). */
  reload: () => void
}

/**
 * Carga asíncrona con estados loading/error y reintento. Ignora respuestas de
 * ejecuciones obsoletas (cambio de dependencias o desmontaje). `enabled=false`
 * deja el estado en "sin datos y sin cargar" (p. ej. aún no hay institución).
 */
export function useAsync<T>(fn: () => Promise<T>, deps: unknown[], enabled = true): AsyncState<T> {
  const [state, setState] = useState<{ data?: T; error?: unknown; loading: boolean }>({ loading: enabled })
  const [tick, setTick] = useState(0)
  const fnRef = useRef(fn)
  fnRef.current = fn

  useEffect(() => {
    if (!enabled) return
    let cancelled = false
    fnRef
      .current()
      .then((data) => !cancelled && setState({ data, loading: false }))
      .catch((error) => !cancelled && setState({ error, loading: false }))
    return () => {
      cancelled = true
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [...deps, enabled, tick])

  const reload = useCallback(() => {
    setState((s) => ({ ...s, loading: true, error: undefined }))
    setTick((t) => t + 1)
  }, [])

  return {
    data: state.data,
    // Al habilitarse más tarde (p. ej. llega la institución) aún no hay datos ni error: sigue "cargando".
    loading: enabled && (state.loading || (state.data === undefined && state.error === undefined)),
    error: state.error,
    reload,
  }
}
