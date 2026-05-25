import { apiClient } from './client'
import { StudentAvg, GroupAvg } from '@/types'

export const analyticsService = {
  getStudentAvg: async (institutionId: string, periodId?: string) => {
    let url = `/analytics/student-avg/?institution_id=${institutionId}`
    if (periodId) url += `&period_id=${periodId}`
    const { data } = await apiClient.get<StudentAvg[]>(url)
    return data
  },

  getGroupAvg: async (institutionId: string, periodId?: string) => {
    let url = `/analytics/group-avg/?institution_id=${institutionId}`
    if (periodId) url += `&period_id=${periodId}`
    const { data } = await apiClient.get<GroupAvg[]>(url)
    return data
  },

  getTeacherAvg: async (institutionId: string, periodId?: string) => {
    let url = `/analytics/teacher-avg/?institution_id=${institutionId}`
    if (periodId) url += `&period_id=${periodId}`
    const { data } = await apiClient.get(url)
    return data
  },

  getRanking: async (institutionId: string, periodId?: string, gradeId?: string) => {
    let url = `/analytics/ranking/?institution_id=${institutionId}`
    if (periodId) url += `&period_id=${periodId}`
    if (gradeId) url += `&grade_id=${gradeId}`
    const { data } = await apiClient.get(url)
    return data
  },
}