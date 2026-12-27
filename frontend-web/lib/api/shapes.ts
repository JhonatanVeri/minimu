/** Formas que devuelve la API en las pantallas de notas, cursos y entregas. */
import { asList } from '@/lib/dashboard/helpers'

export interface CourseItem {
  id: string
  subject_name: string
  group: string
  group_name: string
  institution: string
  academic_period: string
  period_name: string
  period_is_active: boolean
}

export interface StudentItem {
  user: string
  name: string
  group: string
}

export interface GradeItem {
  id: string
  student_name: string
  course_name: string
  academic_period: string
  period_name: string
  score: number
  notes: string | null
  created_at: string
}

export interface SubmissionItem {
  id: string
  activity_title: string
  activity_closes_at: string
  course_name: string
  status: 'PENDING' | 'SUBMITTED' | 'GRADED' | 'LATE' | 'MISSING'
  score: number | null
}

/** La API envía los decimales como texto ("4.50"). */
export function toGrades(data: unknown): GradeItem[] {
  return asList<GradeItem>(data).map((g) => ({ ...g, score: Number(g.score) }))
}

export function toSubmissions(data: unknown): SubmissionItem[] {
  return asList<SubmissionItem>(data).map((s) => ({ ...s, score: s.score === null ? null : Number(s.score) }))
}

/** Escala de la institución; sin dato se asume la colombiana de 0 a 5. Se aprueba con el 60 %. */
export function gradeScale(institution?: { grading_min?: number | string; grading_max?: number | string } | null) {
  const min = Number(institution?.grading_min ?? 0)
  const max = Number(institution?.grading_max ?? 5) || 5
  return { min, max, pass: min + (max - min) * 0.6 }
}

/** Primer mensaje útil de un error de la API: `{ error }` o los errores por campo del serializer. */
export function errorMessage(err: unknown, fallback = 'Error al guardar'): string {
  const data = (err as { response?: { data?: unknown } }).response?.data
  if (!data || typeof data !== 'object') return fallback
  const first = (data as { error?: unknown }).error ?? Object.values(data)[0]
  const text = Array.isArray(first) ? first[0] : first
  return typeof text === 'string' ? text : fallback
}
