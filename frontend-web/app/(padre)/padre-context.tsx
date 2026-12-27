'use client'

import { createContext, useContext, useState, useEffect } from 'react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { asList } from '@/lib/dashboard/helpers'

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
        const list = asList<{ user: string; name: string; grade_name?: string; group_name?: string }>(res.data)
          .map((c) => ({ id: c.user, name: c.name, grade: c.grade_name, group: c.group_name }))
        setChildren(list)
        if (list.length > 0) setActive(list[0])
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