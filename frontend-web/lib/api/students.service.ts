import { apiClient } from './client'
import { Student } from '@/types'

export const studentsService = {
  getAll: async (institutionId: string, filters?: {
    group_id?: string
    grade_id?: string
  }) => {
    let url = `/students/?institution_id=${institutionId}`
    if (filters?.group_id) url += `&group_id=${filters.group_id}`
    if (filters?.grade_id) url += `&grade_id=${filters.grade_id}`
    const { data } = await apiClient.get<Student[]>(url)
    return data
  },

  getById: async (id: string) => {
    const { data } = await apiClient.get<Student>(`/students/${id}/`)
    return data
  },

  getParents: async (institutionId: string) => {
    const { data } = await apiClient.get(`/students/parents/?institution_id=${institutionId}`)
    return data
  },

  importExcel: async (institutionId: string, file: File) => {
    const formData = new FormData()
    formData.append('file', file)
    formData.append('institution_id', institutionId)
    const { data } = await apiClient.post('/students/import/', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    })
    return data
  },

  getImports: async (institutionId: string) => {
    const { data } = await apiClient.get(
      `/students/imports/?institution_id=${institutionId}`
    )
    return data
  },
}