import {
  BarChart2,
  BookOpen,
  Building2,
  Calendar,
  ClipboardList,
  FileText,
  GraduationCap,
  LayoutDashboard,
  MessageSquare,
  Settings,
  Users,
  type LucideIcon,
} from 'lucide-react'

/** Clave dentro del namespace `nav` de los mensajes. */
export type NavLabelKey =
  | 'dashboard'
  | 'students'
  | 'teachers'
  | 'academic'
  | 'grades'
  | 'chat'
  | 'calendar'
  | 'settings'
  | 'analytics'
  | 'courses'
  | 'activities'
  | 'gradebook'
  | 'myGrades'
  | 'institutions'
  | 'requests'
  | 'users'
  | 'staff'

export interface NavItem {
  label: NavLabelKey
  href: string
  icon: LucideIcon
}

export type ShellKey = 'rector' | 'docente' | 'estudiante' | 'padre' | 'superadmin' | 'dashboard'

export interface ShellConfig {
  key: ShellKey
  /** Roles autorizados. Vacío = cualquier usuario autenticado. */
  roles: string[]
  /** Ruta de inicio del rol (primer elemento de breadcrumbs). */
  home: string
  /** Adónde enviar a quien no tiene acceso. */
  deniedRedirect: string
  items: NavItem[]
}

export const SHELLS: Record<ShellKey, ShellConfig> = {
  rector: {
    key: 'rector',
    roles: ['RECTOR', 'ADMIN'],
    home: '/r-dashboard',
    deniedRedirect: '/login',
    items: [
      { label: 'dashboard', href: '/r-dashboard', icon: LayoutDashboard },
      { label: 'students', href: '/r-estudiantes', icon: GraduationCap },
      { label: 'teachers', href: '/r-docentes', icon: Users },
      { label: 'academic', href: '/r-academico', icon: BookOpen },
      { label: 'grades', href: '/r-notas', icon: ClipboardList },
      { label: 'chat', href: '/r-chat', icon: MessageSquare },
      { label: 'calendar', href: '/r-calendario', icon: Calendar },
      { label: 'settings', href: '/r-configuracion', icon: Settings },
      { label: 'analytics', href: '/r-analytics', icon: BarChart2 },
    ],
  },
  docente: {
    key: 'docente',
    roles: ['TEACHER'],
    home: '/d-dashboard',
    deniedRedirect: '/login',
    items: [
      { label: 'dashboard', href: '/d-dashboard', icon: LayoutDashboard },
      { label: 'courses', href: '/d-cursos', icon: BookOpen },
      { label: 'activities', href: '/d-actividades', icon: ClipboardList },
      { label: 'gradebook', href: '/d-calificaciones', icon: GraduationCap },
      { label: 'chat', href: '/d-chat', icon: MessageSquare },
      { label: 'calendar', href: '/d-calendario', icon: Calendar },
    ],
  },
  estudiante: {
    key: 'estudiante',
    roles: ['STUDENT'],
    home: '/e-dashboard',
    deniedRedirect: '/login',
    items: [
      { label: 'dashboard', href: '/e-dashboard', icon: LayoutDashboard },
      { label: 'myGrades', href: '/e-notas', icon: GraduationCap },
      { label: 'activities', href: '/e-actividades', icon: ClipboardList },
      { label: 'calendar', href: '/e-calendario', icon: Calendar },
    ],
  },
  padre: {
    key: 'padre',
    roles: ['PARENT'],
    home: '/p-dashboard',
    deniedRedirect: '/login',
    items: [
      { label: 'dashboard', href: '/p-dashboard', icon: LayoutDashboard },
      { label: 'grades', href: '/p-notas', icon: GraduationCap },
      { label: 'calendar', href: '/p-calendario', icon: Calendar },
    ],
  },
  superadmin: {
    key: 'superadmin',
    roles: ['SUPERADMIN'],
    home: '/sa-dashboard',
    deniedRedirect: '/dashboard',
    items: [
      { label: 'dashboard', href: '/sa-dashboard', icon: LayoutDashboard },
      { label: 'institutions', href: '/sa-instituciones', icon: Building2 },
      { label: 'requests', href: '/sa-solicitudes', icon: FileText },
      { label: 'users', href: '/sa-usuarios', icon: Users },
      { label: 'settings', href: '/sa-config', icon: Settings },
    ],
  },
  dashboard: {
    key: 'dashboard',
    roles: [],
    home: '/dashboard',
    deniedRedirect: '/login',
    items: [
      { label: 'dashboard', href: '/dashboard', icon: LayoutDashboard },
      { label: 'staff', href: '/staff', icon: Users },
    ],
  },
}

/** ¿Está `pathname` dentro de la sección `href`? (igual o subruta). */
export function isActivePath(pathname: string, href: string): boolean {
  return pathname === href || pathname.startsWith(href + '/')
}

export function findActiveItem(items: NavItem[], pathname: string): NavItem | undefined {
  // El más específico gana (por si una ruta es prefijo de otra).
  return [...items]
    .filter((i) => isActivePath(pathname, i.href))
    .sort((a, b) => b.href.length - a.href.length)[0]
}

export function canAccess(config: ShellConfig, role: string | undefined): boolean {
  if (!role) return false
  return config.roles.length === 0 || config.roles.includes(role)
}

export interface Crumb {
  label: string
  href?: string
}

/** Migas de pan: [institución/rol → sección actual]. La última no es enlace. */
export function buildBreadcrumbs(opts: {
  rootLabel: string
  home: string
  sectionLabel?: string
  isHome: boolean
}): Crumb[] {
  const { rootLabel, home, sectionLabel, isHome } = opts
  if (!sectionLabel) return [{ label: rootLabel }]
  if (isHome) return [{ label: rootLabel }, { label: sectionLabel }]
  return [{ label: rootLabel, href: home }, { label: sectionLabel }]
}

/** Iniciales para el avatar (máx. 2). */
export function initials(name?: string | null): string {
  const parts = (name ?? '').trim().split(/\s+/).filter(Boolean)
  if (parts.length === 0) return '?'
  const first = parts[0][0]
  const last = parts.length > 1 ? parts[parts.length - 1][0] : ''
  return (first + last).toUpperCase()
}
