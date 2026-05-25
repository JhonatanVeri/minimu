/**
 * Archivo:      lib/api/academic.service.ts
 * Descripción:  Servicio API para el módulo académico. Expone métodos para
 *               gestionar períodos, grados, grupos, materias y cursos contra
 *               el backend Django REST. Todos los métodos retornan el dato
 *               deserializado directamente desde la respuesta Axios.
 * Autor:        Jhonatan Felipe Vera Rico
 * Creado:       2026-05-25
 * Modificado:   2026-05-25
 * Dependencias: apiClient, types (AcademicPeriod, Grade, Group, Subject, Course)
 */
import { apiClient } from './client'
import { AcademicPeriod, Grade, Group, Subject, Course } from '@/types'

export const academicService = {
  // Períodos
  getPeriods: async (institutionId: string) => {
    const { data } = await apiClient.get<AcademicPeriod[]>(
      `/academic/periods/?institution_id=${institutionId}`
    )
    return data
  },

  createPeriod: async (payload: Partial<AcademicPeriod>) => {
    const { data } = await apiClient.post<AcademicPeriod>('/academic/periods/', payload)
    return data
  },

  // Grados
  getGrades: async (institutionId: string) => {
    const { data } = await apiClient.get<Grade[]>(
      `/academic/grades/?institution_id=${institutionId}`
    )
    return data
  },

  createGrade: async (payload: Partial<Grade>) => {
    const { data } = await apiClient.post<Grade>('/academic/grades/', payload)
    return data
  },

  // Grupos
  getGroups: async (institutionId: string, gradeId?: string) => {
    let url = `/academic/groups/?institution_id=${institutionId}`
    if (gradeId) url += `&grade_id=${gradeId}`
    const { data } = await apiClient.get<Group[]>(url)
    return data
  },

  createGroup: async (payload: Partial<Group>) => {
    const { data } = await apiClient.post<Group>('/academic/groups/', payload)
    return data
  },

  // Materias
  getSubjects: async (institutionId: string, gradeId?: string) => {
    let url = `/academic/subjects/?institution_id=${institutionId}`
    if (gradeId) url += `&grade_id=${gradeId}`
    const { data } = await apiClient.get<Subject[]>(url)
    return data
  },

  createSubject: async (payload: Partial<Subject>) => {
    const { data } = await apiClient.post<Subject>('/academic/subjects/', payload)
    return data
  },

  // Cursos
  getCourses: async (institutionId: string, filters?: {
    group_id?: string
    teacher_id?: string
    period_id?: string
  }) => {
    let url = `/academic/courses/?institution_id=${institutionId}`
    if (filters?.group_id) url += `&group_id=${filters.group_id}`
    if (filters?.teacher_id) url += `&teacher_id=${filters.teacher_id}`
    if (filters?.period_id) url += `&period_id=${filters.period_id}`
    const { data } = await apiClient.get<Course[]>(url)
    return data
  },

  createCourse: async (payload: Partial<Course>) => {
    const { data } = await apiClient.post<Course>('/academic/courses/', payload)
    return data
  },
}