/**
 * Archivo:      types/index.ts
 * Descripción:  Definiciones de tipos TypeScript del dominio MINIMU. Contiene
 *               todas las interfaces y tipos compartidos entre páginas, servicios
 *               y stores: User, UserRole, Institution, AcademicPeriod, Grade,
 *               Group, Subject, Course, Student, StaffMember y la forma
 *               genérica PaginatedResponse<T> del API Django REST.
 * Autor:        Jhonatan Felipe Vera Rico
 * Creado:       2026-05-25
 * Modificado:   2026-05-25
 * Dependencias: (ninguna — solo TypeScript)
 */
export interface User {
  id: string
  name: string
  email: string
  role: UserRole
  is_active: boolean
  requires_2fa: boolean
}

export type UserRole =
  | 'SUPERADMIN'
  | 'RECTOR'
  | 'ADMIN'
  | 'DIRECTOR'
  | 'TEACHER'
  | 'STUDENT'
  | 'PARENT'

export interface Institution {
  id: string
  name: string
  nit: string
  logo_url: string | null
  primary_color: string
  secondary_color: string
  grading_min: number
  grading_max: number
  period_mode: 'ANNUAL' | 'SEMESTER'
  status: 'ACTIVE' | 'SUSPENDED'
  created_at: string
}

export interface StaffMembership {
  user: string
  name: string
  email: string
  role: UserRole
  is_active: boolean
  institution: string
}

export interface AcademicPeriod {
  id: string
  institution_id: string
  year: number
  number: number
  name: string
  start_date: string
  end_date: string
  is_active: boolean
}

export interface Grade {
  id: string
  institution_id: string
  name: string
  order_index: number
  created_at: string
}

export interface Group {
  id: string
  grade_id: string
  institution_id: string
  name: string
  created_at: string
}

export interface Subject {
  id: string
  grade_id: string
  institution_id: string
  name: string
  created_at: string
}

export interface Course {
  id: string
  subject_id: string
  group_id: string
  teacher_id: string
  institution_id: string
  academic_period_id: string
  created_at: string
}

export interface Student {
  user: string
  name: string
  email: string
  parent: string
  parent_name: string
  group: string
  group_name: string
  grade: string
  grade_name: string
  institution: string
  document_number: string
  enrolled_at: string
  created_at: string
}

export interface GradeRecord {
  id: string
  student: string
  student_name: string
  course: string
  course_name: string
  academic_period: string
  period_name: string
  institution: string
  score: number
  notes: string | null
  created_by: string
  created_by_name: string
  created_at: string
  updated_at: string
}

export interface CalendarEvent {
  id: string
  institution_id: string
  title: string
  description: string | null
  type: 'INSTITUTIONAL' | 'GRADE_DEADLINE' | 'PROGRAM'
  audience: 'ALL' | 'GRADE' | 'GROUP' | 'ROLE'
  starts_at: string
  ends_at: string | null
  created_at: string
}

export interface NotificationLog {
  id: string
  institution_id: string
  recipient_id: string
  type: string
  payload: Record<string, unknown> | null
  sent_at: string
  success: boolean
  error_msg: string | null
}

export interface StudentAvg {
  student_id: string
  academic_period_id: string
  institution_id: string
  average: number
  total_courses: number
  passed_courses: number
}

export interface GroupAvg {
  group_id: string
  academic_period_id: string
  institution_id: string
  average: number
  total_students: number
  pass_rate_pct: number
}

export interface ApiError {
  error: string
  detail?: string
}

export interface PaginatedResponse<T> {
  count: number
  next: string | null
  previous: string | null
  results: T[]
}