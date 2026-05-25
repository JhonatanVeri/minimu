import { apiClient } from './client'

export interface InstitutionRequest {
  id: string
  institution_name: string
  nit: string
  rector_name: string
  rector_email: string
  rector_phone: string | null
  city: string | null
  country: string
  logo_url: string | null
  primary_color: string
  secondary_color: string
  grading_min: string
  grading_max: string
  period_mode: string
  status: 'PENDING' | 'APPROVED' | 'REJECTED'
  rejection_reason: string | null
  reviewed_by: string | null
  reviewed_at: string | null
  created_at: string
  updated_at: string
  enable_parents?: boolean
}

export const requestsService = {
  getAll: async (status?: string) => {
    let url = '/solicitudes/list/'
    if (status) url += `?status=${status}`
    const { data } = await apiClient.get<InstitutionRequest[]>(url)
    return data
  },
  create: async (payload: Partial<InstitutionRequest>) => {
    const { data } = await apiClient.post<InstitutionRequest>('/solicitudes/', payload)
    return data
  },
  approve: async (id: string) => {
    const { data } = await apiClient.patch<{
      message: string
      institution_id: string
      rector_email: string
      temp_password: string
    }>(`/solicitudes/${id}/`, { action: 'approve' })
    return data
  },
  reject: async (id: string, reason: string) => {
    const { data } = await apiClient.patch(`/solicitudes/${id}/`, {
      action: 'reject',
      rejection_reason: reason,
    })
    return data
  },
}