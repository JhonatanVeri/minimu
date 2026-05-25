'use client'

import { useEffect, useState } from 'react'
import { useRouter, usePathname } from 'next/navigation'
import { useAuthStore } from '@/stores/auth.store'
import Link from 'next/link'
import {
  LayoutDashboard, BookOpen, ClipboardList,
  Calendar, LogOut, GraduationCap, Menu, X,
} from 'lucide-react'

const navItems = [
  { label: 'Dashboard',   href: '/e-dashboard',   icon: LayoutDashboard },
  { label: 'Mis Notas',   href: '/e-notas',       icon: GraduationCap   },
  { label: 'Actividades', href: '/e-actividades', icon: ClipboardList   },
  { label: 'Calendario',  href: '/e-calendario',  icon: Calendar        },
]

export default function EstudianteLayout({ children }: { children: React.ReactNode }) {
  const { isAuthenticated, user, institution, logout } = useAuthStore()
  const router   = useRouter()
  const pathname = usePathname()
  const [hydrated, setHydrated] = useState(false)
  const [menuOpen, setMenuOpen] = useState(false)

  useEffect(() => { setHydrated(true) }, [])

  useEffect(() => {
    if (!hydrated) return
    if (!isAuthenticated) { router.push('/login'); return }
    if (user?.role !== 'STUDENT') { router.push('/login') }
  }, [hydrated, isAuthenticated, user, router])

  if (!hydrated) return null
  if (!isAuthenticated || user?.role !== 'STUDENT') return null

  const handleLogout = () => { logout(); window.location.href = '/login' }

  const primary   = institution?.primary_color   ?? '#1d3528'
  const secondary = institution?.secondary_color ?? '#C9A84C'
  const secDim    = `${secondary}26`

  const instName = institution?.name ?? 'Mi Institución'
  const instLogo = institution?.logo_url
  const instInit = instName[0]?.toUpperCase() ?? 'E'

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
          --sb:   ${primary};
          --sbw:  248px;
          --pg:   #edf0eb;
          --acc:  ${secondary};
          --adim: ${secDim};
          --ph:   46px;
        }

        .es-root {
          display: flex; min-height: 100vh;
          background: var(--pg);
          font-family: 'Plus Jakarta Sans', sans-serif;
        }

        .es-sidebar {
          width: var(--sbw); min-height: 100vh;
          background: var(--sb);
          display: flex; flex-direction: column;
          position: fixed; left: 0; top: 0; z-index: 50;
          overflow-y: auto; overflow-x: visible;
        }
        .es-sidebar::-webkit-scrollbar { width: 0; }

        .es-inst {
          position: relative; z-index: 1;
          padding: 24px 18px 16px;
          display: flex; flex-direction: column; align-items: center; gap: 8px;
          flex-shrink: 0;
        }

        .es-inst-logo {
          width: 52px; height: 52px; border-radius: 14px;
          background: var(--adim); border: 2px solid var(--acc);
          display: flex; align-items: center; justify-content: center;
          font-size: 18px; font-weight: 800; color: var(--acc);
          overflow: hidden; flex-shrink: 0;
        }
        .es-inst-logo img { width: 100%; height: 100%; object-fit: cover; }

        .es-inst-name {
          font-size: 12px; font-weight: 700; color: #fff;
          text-align: center; line-height: 1.3;
        }
        .es-inst-role {
          font-size: 9px; font-weight: 700; color: var(--acc);
          letter-spacing: 2px; text-transform: uppercase;
        }

        .es-sep {
          height: 1px; margin: 0 18px; flex-shrink: 0;
          background: linear-gradient(90deg, transparent, rgba(255,255,255,.09), transparent);
          position: relative; z-index: 1;
        }

        .es-nav {
          flex: 1; padding: 12px 0 6px;
          display: flex; flex-direction: column;
          position: relative; z-index: 1; overflow: visible;
        }

        .es-lbl {
          font-size: 9px; font-weight: 700; letter-spacing: 2px; text-transform: uppercase;
          color: rgba(255,255,255,.17); padding: 0 22px 6px;
        }

        .es-item {
          position: relative;
          display: flex; align-items: center; gap: 10px;
          height: var(--ph); padding: 0 0 0 16px;
          text-decoration: none; color: rgba(255,255,255,.42);
          font-size: 13px; font-weight: 500;
          transition: color .18s; cursor: pointer; overflow: visible; z-index: 1;
          flex-shrink: 0;
        }
        .es-item:hover:not(.on) { color: rgba(255,255,255,.78); }
        .es-item:hover:not(.on) .es-ico { background: rgba(255,255,255,.07); transform: translateX(2px); }

        .es-ico {
          width: 30px; height: 30px; border-radius: 9px;
          display: flex; align-items: center; justify-content: center;
          transition: background .18s, transform .18s;
          flex-shrink: 0; position: relative; z-index: 3;
        }
        .es-txt { position: relative; z-index: 3; }

        .es-item.on { color: var(--sb); font-weight: 700; }
        .es-item.on::before {
          content: ''; position: absolute; inset: 0;
          background: var(--pg);
          border-radius: 36px 0 0 36px;
          z-index: 2;
        }
        .es-item.on::after {
          content: ''; position: absolute; right: 0;
          top: -18px; width: 18px; height: 18px;
          background: var(--sb);
          -webkit-mask-image: radial-gradient(circle at 0% 100%, transparent 70%, black 71%);
          mask-image: radial-gradient(circle at 0% 100%, transparent 70%, black 71%);
          z-index: 2; pointer-events: none;
        }
        .es-corner {
          display: none; position: absolute; right: 0;
          bottom: -18px; width: 18px; height: 18px;
          background: var(--sb);
          -webkit-mask-image: radial-gradient(circle at 0% 0%, transparent 70%, black 71%);
          mask-image: radial-gradient(circle at 0% 0%, transparent 70%, black 71%);
          z-index: 2; pointer-events: none;
        }
        .es-item.on .es-corner { display: block; }
        .es-item.on .es-ico { background: var(--adim); }

        .es-user {
          position: relative; z-index: 1;
          padding: 12px 18px 16px;
          display: flex; align-items: center; gap: 10px;
          flex-shrink: 0;
        }
        .es-av {
          width: 34px; height: 34px; border-radius: 50%;
          background: var(--adim); border: 1.5px solid var(--acc);
          display: flex; align-items: center; justify-content: center;
          font-size: 13px; font-weight: 800; color: var(--acc);
          flex-shrink: 0;
        }
        .es-uname  { font-size: 12px; font-weight: 700; color: #fff; }
        .es-uemail { font-size: 10px; color: rgba(255,255,255,.28); }

        .es-logout {
          display: flex; align-items: center; gap: 10px;
          height: 42px; padding: 0 0 0 16px;
          width: 100%; background: none; border: none; cursor: pointer;
          font-family: 'Plus Jakarta Sans', sans-serif;
          font-size: 12px; font-weight: 600; color: rgba(255,255,255,.22);
          transition: color .18s; flex-shrink: 0;
        }
        .es-logout:hover { color: #ff8888; }
        .es-logout:hover .es-ico-sm { background: rgba(255,100,100,.08); }

        .es-ico-sm {
          width: 30px; height: 30px; border-radius: 9px;
          display: flex; align-items: center; justify-content: center;
          background: rgba(255,255,255,.04); transition: background .18s; flex-shrink: 0;
        }

        .es-main {
          margin-left: var(--sbw); flex: 1;
          padding: 40px 40px 60px;
          min-height: 100vh; background: var(--pg);
        }

        .es-topbar {
          display: none; position: fixed; top: 0; left: 0; right: 0; height: 56px;
          background: var(--sb); z-index: 60; align-items: center;
          padding: 0 16px; gap: 12px;
          border-bottom: 1px solid rgba(255,255,255,.08);
        }
        .es-burger {
          background: none; border: none; cursor: pointer;
          width: 36px; height: 36px; border-radius: 9px;
          display: flex; align-items: center; justify-content: center;
          color: rgba(255,255,255,.8); flex-shrink: 0; transition: background .15s;
        }
        .es-burger:hover { background: rgba(255,255,255,.1); }
        .es-topbar-title { font-size: 14px; font-weight: 700; color: #fff; flex: 1; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .es-overlay { display: none; position: fixed; inset: 0; background: rgba(0,0,0,.45); z-index: 49; }
        @media (max-width: 768px) {
          .es-topbar { display: flex; }
          .es-sidebar { transform: translateX(-100%); transition: transform .3s cubic-bezier(.4,0,.2,1); }
          .es-sidebar.open { transform: translateX(0); }
          .es-overlay { display: block; opacity: 0; pointer-events: none; transition: opacity .3s; }
          .es-overlay.open { opacity: 1; pointer-events: auto; }
          .es-main { margin-left: 0 !important; padding: 72px 16px 80px !important; }
        }
      `}</style>

      <div className="es-root">
        <div className="es-topbar">
          <button type="button" className="es-burger" onClick={() => setMenuOpen(m => !m)}>
            {menuOpen ? <X size={20} strokeWidth={2} /> : <Menu size={20} strokeWidth={2} />}
          </button>
          <span className="es-topbar-title">{instName}</span>
        </div>
        <div className={`es-overlay${menuOpen ? ' open' : ''}`} onClick={() => setMenuOpen(false)} />
        <aside className={`es-sidebar${menuOpen ? ' open' : ''}`}>

          <div className="es-inst">
            <div className="es-inst-logo">
              {instLogo ? <img src={instLogo} alt={instName} /> : instInit}
            </div>
            <div className="es-inst-name">{instName}</div>
            <div className="es-inst-role">Estudiante</div>
          </div>

          <div className="es-sep" />

          <nav className="es-nav">
            <div className="es-lbl">Menú principal</div>
            {navItems.map((item) => {
              const isActive = pathname === item.href || pathname.startsWith(item.href + '/')
              return (
                <Link key={item.href} href={item.href} className={`es-item${isActive ? ' on' : ''}`}
                  onClick={() => setMenuOpen(false)}>
                  <div className="es-ico">
                    <item.icon size={14} strokeWidth={isActive ? 2.5 : 1.8}
                      color={isActive ? secondary : 'currentColor'} />
                  </div>
                  <span className="es-txt">{item.label}</span>
                  <span className="es-corner" />
                </Link>
              )
            })}
          </nav>

          <div className="es-sep" />

          <div className="es-user">
            <div className="es-av">{user?.name?.[0] ?? 'E'}</div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div className="es-uname" style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {user?.name}
              </div>
              <div className="es-uemail" style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {user?.email}
              </div>
            </div>
          </div>

          <button className="es-logout" onClick={handleLogout}>
            <div className="es-ico-sm"><LogOut size={13} strokeWidth={1.8} /></div>
            Cerrar sesión
          </button>

        </aside>

        <main className="es-main">{children}</main>
      </div>
    </>
  )
}