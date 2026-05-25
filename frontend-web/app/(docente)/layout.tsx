'use client'

import { useEffect, useState } from 'react'
import { useRouter, usePathname } from 'next/navigation'
import { useAuthStore } from '@/stores/auth.store'
import Link from 'next/link'
import {
  LayoutDashboard, BookOpen, ClipboardList,
  GraduationCap, LogOut, MessageSquare, Calendar, Menu, X,
} from 'lucide-react'

const navItems = [
  { label: 'Dashboard',      href: '/d-dashboard',      icon: LayoutDashboard },
  { label: 'Mis Cursos',     href: '/d-cursos',         icon: BookOpen        },
  { label: 'Actividades',    href: '/d-actividades',    icon: ClipboardList   },
  { label: 'Calificaciones', href: '/d-calificaciones', icon: GraduationCap   },
  { label: 'Chat',           href: '/d-chat',           icon: MessageSquare   },
  { label: 'Calendario',     href: '/d-calendario',     icon: Calendar        },
]

export default function DocenteLayout({ children }: { children: React.ReactNode }) {
  const { isAuthenticated, user, institution, logout } = useAuthStore()
  const router   = useRouter()
  const pathname = usePathname()
  const [hydrated, setHydrated] = useState(false)
  const [menuOpen, setMenuOpen] = useState(false)

  useEffect(() => { setHydrated(true) }, [])

  useEffect(() => {
    if (!hydrated) return
    if (!isAuthenticated) { router.push('/login'); return }
    if (user?.role !== 'TEACHER') { router.push('/login') }
  }, [hydrated, isAuthenticated, user, router])

  if (!hydrated) return null
  if (!isAuthenticated || user?.role !== 'TEACHER') return null

  const handleLogout = () => { logout(); window.location.href = '/login' }

  const primary   = institution?.primary_color   ?? '#0f2744'
  const secondary = institution?.secondary_color ?? '#3b82f6'
  const secDim    = `${secondary}26`

  const instName = institution?.name ?? user?.name ?? 'Mi Institución'
  const instLogo = institution?.logo_url
  const instInit = instName[0]?.toUpperCase() ?? 'D'

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
          --sb:   ${primary};
          --sbw:  248px;
          --pg:   #eef1f8;
          --acc:  ${secondary};
          --adim: ${secDim};
          --ph:   46px;
        }

        .dc-root {
          display: flex; min-height: 100vh;
          background: var(--pg);
          font-family: 'Plus Jakarta Sans', sans-serif;
        }

        .dc-sidebar {
          width: var(--sbw); min-height: 100vh;
          background: var(--sb);
          display: flex; flex-direction: column;
          position: fixed; left: 0; top: 0; z-index: 50;
          overflow-y: auto; overflow-x: visible;
        }
        .dc-sidebar::-webkit-scrollbar { width: 0; }

        .dc-sidebar::before {
          content: ''; position: absolute; top: -60px; left: -60px;
          width: 200px; height: 200px; border-radius: 50%;
          background: radial-gradient(circle, rgba(59,130,246,0.07) 0%, transparent 65%);
          pointer-events: none; z-index: 0;
        }

        .dc-inst {
          position: relative; z-index: 1;
          padding: 24px 18px 16px;
          display: flex; flex-direction: column; align-items: center; gap: 8px;
          flex-shrink: 0;
        }

        .dc-inst-logo {
          width: 52px; height: 52px; border-radius: 14px;
          background: var(--adim); border: 2px solid var(--acc);
          display: flex; align-items: center; justify-content: center;
          font-size: 18px; font-weight: 800; color: var(--acc);
          overflow: hidden; flex-shrink: 0;
        }
        .dc-inst-logo img { width: 100%; height: 100%; object-fit: cover; }

        .dc-inst-name {
          font-size: 12px; font-weight: 700; color: #fff;
          text-align: center; line-height: 1.3;
        }
        .dc-inst-role {
          font-size: 9px; font-weight: 700; color: var(--acc);
          letter-spacing: 2px; text-transform: uppercase;
        }

        .dc-sep {
          height: 1px; margin: 0 18px; flex-shrink: 0;
          background: linear-gradient(90deg, transparent, rgba(255,255,255,.09), transparent);
          position: relative; z-index: 1;
        }

        .dc-nav {
          flex: 1; padding: 12px 0 6px;
          display: flex; flex-direction: column;
          position: relative; z-index: 1; overflow: visible;
        }

        .dc-lbl {
          font-size: 9px; font-weight: 700; letter-spacing: 2px; text-transform: uppercase;
          color: rgba(255,255,255,.17); padding: 0 22px 6px;
        }

        .dc-item {
          position: relative;
          display: flex; align-items: center; gap: 10px;
          height: var(--ph); padding: 0 0 0 16px;
          text-decoration: none; color: rgba(255,255,255,.42);
          font-size: 13px; font-weight: 500;
          transition: color .18s; cursor: pointer; overflow: visible; z-index: 1;
          flex-shrink: 0;
        }
        .dc-item:hover:not(.on) { color: rgba(255,255,255,.78); }
        .dc-item:hover:not(.on) .dc-ico { background: rgba(255,255,255,.07); transform: translateX(2px); }

        .dc-ico {
          width: 30px; height: 30px; border-radius: 9px;
          display: flex; align-items: center; justify-content: center;
          transition: background .18s, transform .18s;
          flex-shrink: 0; position: relative; z-index: 3;
        }
        .dc-txt { position: relative; z-index: 3; }

        .dc-item.on { color: var(--sb); font-weight: 700; }
        .dc-item.on::before {
          content: ''; position: absolute; inset: 0;
          background: var(--pg);
          border-radius: 36px 0 0 36px;
          z-index: 2;
        }
        .dc-item.on::after {
          content: ''; position: absolute; right: 0;
          top: -18px; width: 18px; height: 18px;
          background: var(--sb);
          -webkit-mask-image: radial-gradient(circle at 0% 100%, transparent 70%, black 71%);
          mask-image: radial-gradient(circle at 0% 100%, transparent 70%, black 71%);
          z-index: 2; pointer-events: none;
        }
        .dc-corner {
          display: none; position: absolute; right: 0;
          bottom: -18px; width: 18px; height: 18px;
          background: var(--sb);
          -webkit-mask-image: radial-gradient(circle at 0% 0%, transparent 70%, black 71%);
          mask-image: radial-gradient(circle at 0% 0%, transparent 70%, black 71%);
          z-index: 2; pointer-events: none;
        }
        .dc-item.on .dc-corner { display: block; }
        .dc-item.on .dc-ico { background: var(--adim); }

        .dc-user {
          position: relative; z-index: 1;
          padding: 12px 18px 16px;
          display: flex; align-items: center; gap: 10px;
          flex-shrink: 0;
        }
        .dc-av {
          width: 34px; height: 34px; border-radius: 50%;
          background: var(--adim); border: 1.5px solid var(--acc);
          display: flex; align-items: center; justify-content: center;
          font-size: 13px; font-weight: 800; color: var(--acc);
          flex-shrink: 0;
        }
        .dc-uname  { font-size: 12px; font-weight: 700; color: #fff; }
        .dc-uemail { font-size: 10px; color: rgba(255,255,255,.28); }

        .dc-logout {
          display: flex; align-items: center; gap: 10px;
          height: 42px; padding: 0 0 0 16px;
          width: 100%; background: none; border: none; cursor: pointer;
          font-family: 'Plus Jakarta Sans', sans-serif;
          font-size: 12px; font-weight: 600; color: rgba(255,255,255,.22);
          transition: color .18s; flex-shrink: 0;
        }
        .dc-logout:hover { color: #ff8888; }
        .dc-logout:hover .dc-ico-sm { background: rgba(255,100,100,.08); }

        .dc-ico-sm {
          width: 30px; height: 30px; border-radius: 9px;
          display: flex; align-items: center; justify-content: center;
          background: rgba(255,255,255,.04); transition: background .18s; flex-shrink: 0;
        }

        .dc-main {
          margin-left: var(--sbw); flex: 1;
          padding: 40px 40px 60px;
          min-height: 100vh; background: var(--pg);
        }

        .dc-topbar {
          display: none; position: fixed; top: 0; left: 0; right: 0; height: 56px;
          background: var(--sb); z-index: 60; align-items: center;
          padding: 0 16px; gap: 12px;
          border-bottom: 1px solid rgba(255,255,255,.08);
        }
        .dc-burger {
          background: none; border: none; cursor: pointer;
          width: 36px; height: 36px; border-radius: 9px;
          display: flex; align-items: center; justify-content: center;
          color: rgba(255,255,255,.8); flex-shrink: 0; transition: background .15s;
        }
        .dc-burger:hover { background: rgba(255,255,255,.1); }
        .dc-topbar-title { font-size: 14px; font-weight: 700; color: #fff; flex: 1; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .dc-overlay { display: none; position: fixed; inset: 0; background: rgba(0,0,0,.45); z-index: 49; }
        @media (max-width: 768px) {
          .dc-topbar { display: flex; }
          .dc-sidebar { transform: translateX(-100%); transition: transform .3s cubic-bezier(.4,0,.2,1); }
          .dc-sidebar.open { transform: translateX(0); }
          .dc-overlay { display: block; opacity: 0; pointer-events: none; transition: opacity .3s; }
          .dc-overlay.open { opacity: 1; pointer-events: auto; }
          .dc-main { margin-left: 0 !important; padding: 72px 16px 80px !important; }
        }
      `}</style>

      <div className="dc-root">
        <div className="dc-topbar">
          <button type="button" className="dc-burger" onClick={() => setMenuOpen(m => !m)}>
            {menuOpen ? <X size={20} strokeWidth={2} /> : <Menu size={20} strokeWidth={2} />}
          </button>
          <span className="dc-topbar-title">{instName}</span>
        </div>
        <div className={`dc-overlay${menuOpen ? ' open' : ''}`} onClick={() => setMenuOpen(false)} />
        <aside className={`dc-sidebar${menuOpen ? ' open' : ''}`}>

          <div className="dc-inst">
            <div className="dc-inst-logo">
              {instLogo ? <img src={instLogo} alt={instName} /> : instInit}
            </div>
            <div className="dc-inst-name">{instName}</div>
            <div className="dc-inst-role">Docente</div>
          </div>

          <div className="dc-sep" />

          <nav className="dc-nav">
            <div className="dc-lbl">Menú principal</div>
            {navItems.map((item) => {
              const isActive = pathname === item.href || pathname.startsWith(item.href + '/')
              return (
                <Link
                  key={item.href}
                  href={item.href}
                  className={`dc-item${isActive ? ' on' : ''}`}
                  onClick={() => setMenuOpen(false)}
                >
                  <div className="dc-ico">
                    <item.icon
                      size={14}
                      strokeWidth={isActive ? 2.5 : 1.8}
                      color={isActive ? secondary : 'currentColor'}
                    />
                  </div>
                  <span className="dc-txt">{item.label}</span>
                  <span className="dc-corner" />
                </Link>
              )
            })}
          </nav>

          <div className="dc-sep" />

          <div className="dc-user">
            <div className="dc-av">{user?.name?.[0] ?? 'D'}</div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div className="dc-uname" style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {user?.name}
              </div>
              <div className="dc-uemail" style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {user?.email}
              </div>
            </div>
          </div>

          <button className="dc-logout" onClick={handleLogout}>
            <div className="dc-ico-sm"><LogOut size={13} strokeWidth={1.8} /></div>
            Cerrar sesión
          </button>

        </aside>

        <main className="dc-main">{children}</main>
      </div>
    </>
  )
}