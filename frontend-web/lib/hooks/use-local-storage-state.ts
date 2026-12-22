import { useCallback, useSyncExternalStore } from 'react'

const EVENT = 'minimu:local-storage'

function read(key: string): string | null {
  try {
    return window.localStorage.getItem(key)
  } catch {
    return null
  }
}

/**
 * Estado persistente en localStorage sin setState en efectos: usa
 * useSyncExternalStore (servidor y primer render usan `initial`, sin desajuste
 * de hidratación) y se sincroniza entre pestañas.
 */
export function useLocalStorageState<T extends string>(key: string, initial: T) {
  const subscribe = useCallback(
    (cb: () => void) => {
      const onStorage = (e: StorageEvent) => {
        if (e.key === key || e.key === null) cb()
      }
      window.addEventListener('storage', onStorage)
      window.addEventListener(EVENT, cb)
      return () => {
        window.removeEventListener('storage', onStorage)
        window.removeEventListener(EVENT, cb)
      }
    },
    [key]
  )

  const value = useSyncExternalStore(
    subscribe,
    () => (read(key) as T | null) ?? initial,
    () => initial
  )

  const set = useCallback(
    (next: T) => {
      try {
        window.localStorage.setItem(key, next)
      } catch {
        /* modo privado: el valor solo vive en esta sesión */
      }
      window.dispatchEvent(new Event(EVENT))
    },
    [key]
  )

  return [value, set] as const
}
