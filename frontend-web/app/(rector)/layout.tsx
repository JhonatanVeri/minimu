'use client'

import { useEffect, useState } from 'react'
import { useRouter, usePathname } from 'next/navigation'
import { useAuthStore } from '@/stores/auth.store'
import Link from 'next/link'
import {
  LayoutDashboard, Users, BookOpen, ClipboardList,
  GraduationCap, LogOut, MessageSquare, Calendar, Settings,
  BarChart2, Menu, X,
} from 'lucide-react'



const navItems = [
  { label: 'Dashboard',     href: '/r-dashboard',     icon: LayoutDashboard },
  { label: 'Estudiantes',   href: '/r-estudiantes',   icon: GraduationCap  },
  { label: 'Docentes',      href: '/r-docentes',      icon: Users          },
  { label: 'Académico',     href: '/r-academico',     icon: BookOpen       },
  { label: 'Notas',         href: '/r-notas',         icon: ClipboardList  },
  { label: 'Chat',          href: '/r-chat',          icon: MessageSquare  },
  { label: 'Calendario',    href: '/r-calendario',    icon: Calendar       },
  { label: 'Configuración', href: '/r-configuracion', icon: Settings       },
  { label: 'Analytics',     href: '/r-analytics',     icon: BarChart2      },
]

export default function RectorLayout({ children }: { children: React.ReactNode }) {
  const { isAuthenticated, user, institution, logout } = useAuthStore()
  const router   = useRouter()
  const pathname = usePathname()

  useEffect(() => {
    if (!isAuthenticated) { router.push('/login'); return }
    if (!['RECTOR', 'ADMIN'].includes(user?.role ?? '')) { router.push('/login') }
  }, [isAuthenticated, user, router])

  if (!isAuthenticated || !['RECTOR', 'ADMIN'].includes(user?.role ?? '')) return null

  const [menuOpen, setMenuOpen] = useState(false)

  const handleLogout = () => { logout(); window.location.href = '/login' }

  const primary   = institution?.primary_color   ?? '#1d3528'
  const secondary = institution?.secondary_color ?? '#C9A84C'
  const secDim    = `${secondary}26`

  const instName = institution?.name ?? user?.name ?? 'Mi Institución'
  const instLogo = institution?.logo_url
  const instInit = instName[0]?.toUpperCase() ?? 'R'

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
          --sb:   ${primary};
          --sbw:  248px;
          --pg:   #edf0eb;
          --gold: ${secondary};
          --gdim: ${secDim};
          --ph:   46px;
        }

        .rc-root {
          display: flex; min-height: 100vh;
          background: var(--pg);
          font-family: 'Plus Jakarta Sans', sans-serif;
        }

        .rc-sidebar {
          width: var(--sbw); min-height: 100vh;
          background: var(--sb);
          display: flex; flex-direction: column;
          position: fixed; left: 0; top: 0; z-index: 50;
          overflow-y: auto; overflow-x: visible;
        }
        .rc-sidebar::-webkit-scrollbar { width: 0; }

        .rc-sidebar::before {
          content: ''; position: absolute; top: -60px; left: -60px;
          width: 200px; height: 200px; border-radius: 50%;
          background: radial-gradient(circle, rgba(201,168,76,0.07) 0%, transparent 65%);
          pointer-events: none; z-index: 0;
        }

        .rc-inst {
          position: relative; z-index: 1;
          padding: 24px 18px 16px;
          display: flex; flex-direction: column; align-items: center; gap: 8px;
          flex-shrink: 0;
        }

        .rc-inst-logo {
          width: 52px; height: 52px; border-radius: 14px;
          background: var(--gdim); border: 2px solid var(--gold);
          display: flex; align-items: center; justify-content: center;
          font-size: 18px; font-weight: 800; color: var(--gold);
          overflow: hidden; flex-shrink: 0;
        }
        .rc-inst-logo img { width: 100%; height: 100%; object-fit: cover; }

        .rc-inst-name {
          font-size: 12px; font-weight: 700; color: #fff;
          text-align: center; line-height: 1.3;
        }
        .rc-inst-role {
          font-size: 9px; font-weight: 700; color: var(--gold);
          letter-spacing: 2px; text-transform: uppercase;
        }

        .rc-sep {
          height: 1px; margin: 0 18px; flex-shrink: 0;
          background: linear-gradient(90deg, transparent, rgba(255,255,255,.09), transparent);
          position: relative; z-index: 1;
        }

        .rc-nav {
          flex: 1; padding: 12px 0 6px;
          display: flex; flex-direction: column;
          position: relative; z-index: 1; overflow: visible;
        }

        .rc-lbl {
          font-size: 9px; font-weight: 700; letter-spacing: 2px; text-transform: uppercase;
          color: rgba(255,255,255,.17); padding: 0 22px 6px;
        }

        .rc-item {
          position: relative;
          display: flex; align-items: center; gap: 10px;
          height: var(--ph); padding: 0 0 0 16px;
          text-decoration: none; color: rgba(255,255,255,.42);
          font-size: 13px; font-weight: 500;
          transition: color .18s; cursor: pointer; overflow: visible; z-index: 1;
          flex-shrink: 0;
        }
        .rc-item:hover:not(.on) { color: rgba(255,255,255,.78); }
        .rc-item:hover:not(.on) .rc-ico { background: rgba(255,255,255,.07); transform: translateX(2px); }

        .rc-ico {
          width: 30px; height: 30px; border-radius: 9px;
          display: flex; align-items: center; justify-content: center;
          transition: background .18s, transform .18s;
          flex-shrink: 0; position: relative; z-index: 3;
        }
        .rc-txt { position: relative; z-index: 3; }

        .rc-item.on { color: var(--sb); font-weight: 700; }
        .rc-item.on::before {
          content: ''; position: absolute; inset: 0;
          background: var(--pg);
          border-radius: 36px 0 0 36px;
          z-index: 2;
        }
        .rc-item.on::after {
          content: ''; position: absolute; right: 0;
          top: -18px; width: 18px; height: 18px;
          background: var(--sb);
          -webkit-mask-image: radial-gradient(circle at 0% 100%, transparent 70%, black 71%);
          mask-image: radial-gradient(circle at 0% 100%, transparent 70%, black 71%);
          z-index: 2; pointer-events: none;
        }
        .rc-corner {
          display: none; position: absolute; right: 0;
          bottom: -18px; width: 18px; height: 18px;
          background: var(--sb);
          -webkit-mask-image: radial-gradient(circle at 0% 0%, transparent 70%, black 71%);
          mask-image: radial-gradient(circle at 0% 0%, transparent 70%, black 71%);
          z-index: 2; pointer-events: none;
        }
        .rc-item.on .rc-corner { display: block; }
        .rc-item.on .rc-ico { background: var(--gdim); }

        .rc-user {
          position: relative; z-index: 1;
          padding: 12px 18px 16px;
          display: flex; align-items: center; gap: 10px;
          flex-shrink: 0;
        }
        .rc-av {
          width: 34px; height: 34px; border-radius: 50%;
          background: var(--gdim); border: 1.5px solid var(--gold);
          display: flex; align-items: center; justify-content: center;
          font-size: 13px; font-weight: 800; color: var(--gold);
          flex-shrink: 0;
        }
        .rc-uname  { font-size: 12px; font-weight: 700; color: #fff; }
        .rc-uemail { font-size: 10px; color: rgba(255,255,255,.28); }

        .rc-logout {
          display: flex; align-items: center; gap: 10px;
          height: 42px; padding: 0 0 0 16px;
          width: 100%; background: none; border: none; cursor: pointer;
          font-family: 'Plus Jakarta Sans', sans-serif;
          font-size: 12px; font-weight: 600; color: rgba(255,255,255,.22);
          transition: color .18s; flex-shrink: 0;
        }
        .rc-logout:hover { color: #ff8888; }
        .rc-logout:hover .rc-ico-sm { background: rgba(255,100,100,.08); }

        .rc-ico-sm {
          width: 30px; height: 30px; border-radius: 9px;
          display: flex; align-items: center; justify-content: center;
          background: rgba(255,255,255,.04); transition: background .18s; flex-shrink: 0;
        }

        .rc-main {
          margin-left: var(--sbw); flex: 1;
          padding: 40px 40px 60px;
          min-height: 100vh; background: var(--pg);
        }

        .rc-topbar {
          display: none; position: fixed; top: 0; left: 0; right: 0; height: 56px;
          background: var(--sb); z-index: 60; align-items: center;
          padding: 0 16px; gap: 12px;
          border-bottom: 1px solid rgba(255,255,255,.08);
        }
        .rc-burger {
          background: none; border: none; cursor: pointer;
          width: 36px; height: 36px; border-radius: 9px;
          display: flex; align-items: center; justify-content: center;
          color: rgba(255,255,255,.8); flex-shrink: 0; transition: background .15s;
        }
        .rc-burger:hover { background: rgba(255,255,255,.1); }
        .rc-topbar-title { font-size: 14px; font-weight: 700; color: #fff; flex: 1; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .rc-overlay { display: none; position: fixed; inset: 0; background: rgba(0,0,0,.45); z-index: 49; }
        @media (max-width: 768px) {
          .rc-topbar { display: flex; }
          .rc-sidebar { transform: translateX(-100%); transition: transform .3s cubic-bezier(.4,0,.2,1); }
          .rc-sidebar.open { transform: translateX(0); }
          .rc-overlay { display: block; opacity: 0; pointer-events: none; transition: opacity .3s; }
          .rc-overlay.open { opacity: 1; pointer-events: auto; }
          .rc-main { margin-left: 0 !important; padding: 72px 16px 80px !important; }
        }
      `}</style>

      <div className="rc-root">
        <div className="rc-topbar">
          <button type="button" className="rc-burger" onClick={() => setMenuOpen(m => !m)}>
            {menuOpen ? <X size={20} strokeWidth={2} /> : <Menu size={20} strokeWidth={2} />}
          </button>
          <span className="rc-topbar-title">{instName}</span>
        </div>
        <div className={`rc-overlay${menuOpen ? ' open' : ''}`} onClick={() => setMenuOpen(false)} />
        <aside className={`rc-sidebar${menuOpen ? ' open' : ''}`}>

          <div className="rc-inst">
            <div className="rc-inst-logo">
              {instLogo ? <img src={instLogo} alt={instName} /> : instInit}
            </div>
            <div className="rc-inst-name">{instName}</div>
            <div className="rc-inst-role">
              {user?.role === 'RECTOR' ? 'Rector' : 'Administrador'}
            </div>
          </div>

          <div className="rc-sep" />

          <nav className="rc-nav">
            <div className="rc-lbl">Menú principal</div>
            {navItems.map((item) => {
              const isActive = pathname === item.href || pathname.startsWith(item.href + '/')
              return (
                <Link
                  key={item.href}
                  href={item.href}
                  className={`rc-item${isActive ? ' on' : ''}`}
                  onClick={() => setMenuOpen(false)}
                >
                  <div className="rc-ico">
                    <item.icon
                      size={14}
                      strokeWidth={isActive ? 2.5 : 1.8}
                      color={isActive ? secondary : 'currentColor'}
                    />
                  </div>
                  <span className="rc-txt">{item.label}</span>
                  <span className="rc-corner" />
                </Link>
              )
            })}
          </nav>

          <div className="rc-sep" />

          <div className="rc-user">
            <div className="rc-av">{user?.name?.[0] ?? 'R'}</div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div className="rc-uname" style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {user?.name}
              </div>
              <div className="rc-uemail" style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {user?.email}
              </div>
            </div>
          </div>

          <button className="rc-logout" onClick={handleLogout}>
            <div className="rc-ico-sm"><LogOut size={13} strokeWidth={1.8} /></div>
            Cerrar sesión
          </button>

        </aside>

        <main className="rc-main">{children}</main>
      </div>
    </>
  )
}