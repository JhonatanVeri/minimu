'use client'

import { useEffect } from 'react'
import { useTranslations } from 'next-intl'
import { toast } from 'sonner'
import { LOAD_ERROR_EVENT } from '@/lib/api/client'

/** Un solo aviso aunque fallen varias cargas a la vez. */
export function LoadErrorToast() {
  const t = useTranslations('loadErrors')
  useEffect(() => {
    const show = () => toast.error(t('load'), { id: 'load-error', description: t('loadHint') })
    window.addEventListener(LOAD_ERROR_EVENT, show)
    return () => window.removeEventListener(LOAD_ERROR_EVENT, show)
  }, [t])
  return null
}
