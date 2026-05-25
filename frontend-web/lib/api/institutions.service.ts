import { apiClient } from './client'
import { Institution, StaffMembership } from '@/types'

export const institutionsService = {
  getAll: async () => {
    const { data } = await apiClient.get<Institution[]>('/institutions/')
    return data
  },

  getById: async (id: string) => {
    const { data } = await apiClient.get<Institution>(`/institutions/${id}/`)
    return data
  },

  update: async (id: string, payload: Partial<Institution>) => {
    const { data } = await apiClient.patch<Institution>(`/institutions/${id}/`, payload)
    return data
  },

  getConfig: async (id: string) => {
    const { data } = await apiClient.get(`/institutions/${id}/config/`)
    return data
  },

  updateConfig: async (id: string, payload: Record<string, unknown>) => {
    const { data } = await apiClient.patch(`/institutions/${id}/config/`, payload)
    return data
  },

  getStaff: async (institutionId: string) => {
    const { data } = await apiClient.get<StaffMembership[]>(
      `/institutions/staff/?institution_id=${institutionId}`
    )
    return data
  },

  addStaff: async (payload: Partial<StaffMembership>) => {
    const { data } = await apiClient.post<StaffMembership>('/institutions/staff/', payload)
    return data
  },
}