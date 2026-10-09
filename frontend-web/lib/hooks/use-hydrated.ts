import { useSyncExternalStore } from 'react'

const subscribe = () => () => {}

/** true solo en el cliente, tras la hidratación (sin setState dentro de un efecto). */
export function useHydrated(): boolean {
  return useSyncExternalStore(subscribe, () => true, () => false)
}
