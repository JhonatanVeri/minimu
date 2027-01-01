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
  weeks_per_period?: number | string
  min_graded_activities?: number | string
  activity_loss_threshold?: number | string
  at_risk_threshold?: number | string
}

export const requestsService = {
  getAll: async (status?: string) => {
    // GET /solicitudes/ (solo superadmin); POST al mismo path crea una solicitud.
    let url = '/solicitudes/'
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
      activation_sent: boolean
    }>(`/solicitudes/${id}/review/`, { action: 'approve' })
    return data
  },
  reject: async (id: string, reason: string) => {
    const { data } = await apiClient.patch(`/solicitudes/${id}/review/`, {
      action: 'reject',
      rejection_reason: reason,
    })
    return data
  },
}