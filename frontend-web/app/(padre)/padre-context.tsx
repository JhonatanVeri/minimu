'use client'

import { createContext, useContext, useState, useEffect } from 'react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'

export interface ChildInfo {
  id:     string
  name:   string
  grade?: string
  group?: string
}

interface PadreContextType {
  children:    ChildInfo[]
  activeChild: ChildInfo | null
  setActive:   (c: ChildInfo) => void
  loading:     boolean
}

const PadreContext = createContext<PadreContextType>({
  children: [], activeChild: null, setActive: () => {}, loading: true,
})

export function PadreProvider({ children: reactChildren }: { children: React.ReactNode }) {
  const { user, isAuthenticated } = useAuthStore()
  const [children, setChildren]  = useState<ChildInfo[]>([])
  const [activeChild, setActive] = useState<ChildInfo | null>(null)
  const [loading, setLoading]    = useState(true)

  useEffect(() => {
    if (!isAuthenticated || user?.role !== 'PARENT') { setLoading(false); return }
    const load = async () => {
      try {
        const res = await apiClient.get('/students/my-children/')
        const list = Array.isArray(res.data)
          ? res.data
          : (res.data as { value: ChildInfo[] }).value ?? []
        setChildren(list as ChildInfo[])
        if (list.length > 0) setActive(list[0] as ChildInfo)
      } catch { } finally { setLoading(false) }
    }
    load()
  }, [isAuthenticated, user])

  return (
    <PadreContext.Provider value={{ children, activeChild, setActive, loading }}>
      {reactChildren}
    </PadreContext.Provider>
  )
}

export const usePadre = () => useContext(PadreContext)