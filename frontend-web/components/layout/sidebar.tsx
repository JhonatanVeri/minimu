'use client'

import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { useAuthStore } from '@/stores/auth.store'
import { cn } from '@/lib/utils'
import {
  LayoutDashboard, Users, GraduationCap,
  BookOpen, BarChart3, Calendar, Settings,
  LogOut, ChevronDown,
} from 'lucide-react'
import { useState } from 'react'

const nav = [
  { label: 'Panel',        href: '/dashboard',            icon: LayoutDashboard },
  { label: 'Personal',     href: '/staff',                icon: Users },
  {
    label: 'Académico', icon: BookOpen,
    children: [
      { label: 'Períodos',  href: '/academico/periodos' },
      { label: 'Grados',    href: '/academico/grados' },
      { label: 'Materias',  href: '/academico/materias' },
      { label: 'Cursos',    href: '/academico/cursos' },
    ],
  },
  { label: 'Estudiantes',  href: '/estudiantes',          icon: GraduationCap },
  { label: 'Notas',        href: '/notas',                icon: BookOpen },
  { label: 'Analítica',    href: '/analytics',            icon: BarChart3 },
  { label: 'Calendario',   href: '/calendario',           icon: Calendar },
  { label: 'Configuración',href: '/configuracion',        icon: Settings },
]

export function Sidebar() {
  const pathname = usePathname()
  const { user, institution, logout } = useAuthStore()
  const [acadOpen, setAcadOpen] = useState(false)

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Syne:wght@600;700;800&family=Outfit:wght@300;400;500;600;700&display=swap');
        .sb {
          font-family: 'Outfit', sans-serif;
          width: 240px;
          min-height: 100vh;
          background: linear-gradient(180deg, #1a3a0f 0%, #142d0c 100%);
          display: flex;
          flex-direction: column;
          padding: 0;
          position: relative;
          flex-shrink: 0;
        }

        /* subtle texture */
        .sb::before {
          content: '';
          position: absolute;
          inset: 0;
          background-image: radial-gradient(circle at 80% 20%, rgba(201,168,76,.06) 0%, transparent 60%),
                            radial-gradient(circle at 20% 80%, rgba(46,94,30,.15) 0%, transparent 50%);
          pointer-events: none;
        }

        .sb-logo {
          padding: 24px 20px 20px;
          display: flex;
          align-items: center;
          gap: 12px;
          border-bottom: 1px solid rgba(255,255,255,.07);
          position: relative;
        }
        .sb-logo-av {
          width: 40px; height: 40px;
          border-radius: 12px;
          background: linear-gradient(135deg,#C9A84C,#d4b86a);
          display: flex; align-items: center; justify-content: center;
          font-weight: 800; font-size: 16px; color: #1a1a1a;
          flex-shrink: 0;
        }
        .sb-inst { font-size: 13px; font-weight: 700; color: white; line-height: 1.2; }
        .sb-role { font-size: 10px; color: rgba(255,255,255,.4); font-weight: 400; margin-top: 2px; }

        .sb-nav {
          flex: 1;
          padding: 14px 12px;
          overflow-y: auto;
          position: relative;
        }
        .sb-nav::-webkit-scrollbar { display: none; }

        .sb-section { font-size: 9px; font-weight: 700; color: rgba(255,255,255,.25); letter-spacing: 1.2px; text-transform: uppercase; padding: 10px 8px 6px; }

        /* Normal link */
        .sb-link {
          display: flex;
          align-items: center;
          gap: 10px;
          padding: 10px 12px;
          border-radius: 12px;
          font-size: 13px;
          font-weight: 500;
          color: rgba(255,255,255,.55);
          text-decoration: none;
          transition: all .18s;
          cursor: pointer;
          border: none;
          background: none;
          width: 100%;
          margin-bottom: 2px;
        }
        .sb-link:hover {
          color: rgba(255,255,255,.9);
          background: rgba(255,255,255,.06);
        }

        /* ACTIVE — the key effect */
        .sb-link-active {
          color: #1a3a0f !important;
          background: #f4f5f0 !important;
          font-weight: 700;
          box-shadow: 0 2px 12px rgba(0,0,0,.15);
        }
        .sb-link-active .sb-icon { opacity: 1; }

        .sb-icon { opacity: .55; transition: opacity .18s; flex-shrink: 0; }
        .sb-link:hover .sb-icon { opacity: .9; }

        /* Accordion children */
        .sb-children {
          margin-left: 22px;
          margin-top: 2px;
          border-left: 1px solid rgba(255,255,255,.1);
          padding-left: 12px;
          margin-bottom: 4px;
        }
        .sb-child {
          display: block;
          padding: 8px 10px;
          border-radius: 8px;
          font-size: 12px;
          font-weight: 400;
          color: rgba(255,255,255,.45);
          text-decoration: none;
          transition: all .15s;
          margin-bottom: 1px;
        }
        .sb-child:hover { color: rgba(255,255,255,.85); background: rgba(255,255,255,.05); }
        .sb-child-active {
          color: #f4f5f0 !important;
          background: rgba(255,255,255,.1) !important;
          font-weight: 600;
        }

        /* Chevron */
        .sb-chevron { margin-left: auto; opacity: .4; transition: transform .2s; }
        .sb-chevron-open { transform: rotate(180deg); }

        /* User footer */
        .sb-footer {
          padding: 16px 12px;
          border-top: 1px solid rgba(255,255,255,.07);
          display: flex;
          align-items: center;
          gap: 10px;
          position: relative;
        }
        .sb-user-av {
          width: 34px; height: 34px;
          border-radius: 50%;
          background: linear-gradient(135deg,#2E5E1E,#3d7a25);
          display: flex; align-items: center; justify-content: center;
          font-size: 13px; font-weight: 800; color: white;
          flex-shrink: 0;
        }
        .sb-user-name  { font-size: 12px; font-weight: 600; color: white; line-height: 1.2; }
        .sb-user-email { font-size: 10px; color: rgba(255,255,255,.35); }
        .sb-logout {
          margin-left: auto;
          background: none; border: none; cursor: pointer;
          color: rgba(255,255,255,.3);
          padding: 6px;
          border-radius: 8px;
          transition: all .15s;
          display: flex;
        }
        .sb-logout:hover { color: rgba(255,255,255,.8); background: rgba(255,255,255,.08); }
      `}</style>

      <aside className="sb">
        {/* Logo */}
        <div className="sb-logo">
          <div className="sb-logo-av">
            {institution?.name?.[0] ?? 'M'}
          </div>
          <div>
            <div className="sb-inst">{institution?.name ?? 'MINIMU'}</div>
            <div className="sb-role">{user?.role}</div>
          </div>
        </div>

        {/* Nav */}
        <nav className="sb-nav">
          <div className="sb-section">Menú</div>

          {nav.map((item) => {
            if (item.children) {
              const childActive = item.children.some(c => pathname.startsWith(c.href))
              return (
                <div key={item.label}>
                  <button
                    className={cn('sb-link', childActive && 'sb-link-active')}
                    onClick={() => setAcadOpen(o => !o)}
                  >
                    <span className="sb-icon">
                      <item.icon size={16} />
                    </span>
                    {item.label}
                    <ChevronDown
                      size={13}
                      className={cn('sb-chevron', (acadOpen || childActive) && 'sb-chevron-open')}
                    />
                  </button>
                  {(acadOpen || childActive) && (
                    <div className="sb-children">
                      {item.children.map(c => (
                        <Link
                          key={c.href}
                          href={c.href}
                          className={cn('sb-child', pathname === c.href && 'sb-child-active')}
                        >
                          {c.label}
                        </Link>
                      ))}
                    </div>
                  )}
                </div>
              )
            }

            const active = pathname === item.href || (item.href !== '/dashboard' && pathname.startsWith(item.href + '/'))
            return (
              <Link
                key={item.href}
                href={item.href!}
                className={cn('sb-link', active && 'sb-link-active')}
              >
                <span className="sb-icon">
                  <item.icon size={16} />
                </span>
                {item.label}
              </Link>
            )
          })}
        </nav>

        {/* Footer */}
        <div className="sb-footer">
          <div className="sb-user-av">{user?.name?.[0] ?? 'U'}</div>
          <div>
            <div className="sb-user-name">{user?.name}</div>
            <div className="sb-user-email">{user?.email}</div>
          </div>
          <button className="sb-logout" onClick={() => { logout(); window.location.href = '/login' }} title="Cerrar sesión">
            <LogOut size={15} />
          </button>
        </div>
      </aside>
    </>
  )
}