import { useCallback, useEffect, useRef, useState } from 'react'

/**
 * Cuenta regresiva en segundos. `reset(n)` la reinicia. Usa un único
 * setInterval y se limpia al desmontar (sin setState síncrono en efectos).
 */
export function useCountdown(initialSeconds = 0) {
  const [remaining, setRemaining] = useState(Math.max(0, initialSeconds))
  const [run, setRun] = useState(0) // cambia en cada reset para reiniciar el intervalo
  const active = useRef(initialSeconds > 0)

  const reset = useCallback((seconds: number) => {
    active.current = seconds > 0
    setRemaining(Math.max(0, seconds))
    setRun((r) => r + 1)
  }, [])

  useEffect(() => {
    if (!active.current) return
    const id = setInterval(() => {
      setRemaining((s) => {
        if (s <= 1) {
          clearInterval(id)
          active.current = false
          return 0
        }
        return s - 1
      })
    }, 1000)
    return () => clearInterval(id)
  }, [run])

  return { remaining, reset, done: remaining <= 0 }
}
