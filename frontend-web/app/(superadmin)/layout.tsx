'use client'

import { useEffect, useState } from 'react'
import { useRouter, usePathname } from 'next/navigation'
import { useAuthStore } from '@/stores/auth.store'
import Link from 'next/link'
import {
  LayoutDashboard, Building2, FileText,
  Users, LogOut, Settings, ChevronLeft, ChevronRight, Menu, X,
} from 'lucide-react'

const navItems = [
  { label: 'Dashboard',     href: '/sa-dashboard',     icon: LayoutDashboard },
  { label: 'Instituciones', href: '/sa-instituciones', icon: Building2 },
  { label: 'Solicitudes',   href: '/sa-solicitudes',   icon: FileText },
  { label: 'Usuarios',      href: '/sa-usuarios',      icon: Users },
  { label: 'Configuración', href: '/sa-config',        icon: Settings },
]

const SB   = '#1d3528'
const SB2  = '#162a1f'   // tono más oscuro para el degradado
const PG   = '#edf0eb'
const GOLD = '#C9A84C'
const W    = 248
const WC   = 72

function Corner({ pos }: { pos: 'top' | 'bottom' }) {
  const R = 22
  const d = pos === 'top'
    ? `M 0,0 L ${R},0 L ${R},${R} A ${R},${R} 0 0,1 0,0 Z`
    : `M 0,${R} L ${R},${R} L ${R},0 A ${R},${R} 0 0,1 0,${R} Z`
  return (
    <svg
      width={R} height={R}
      viewBox={`0 0 ${R} ${R}`}
      style={{
        position: 'absolute',
        right: 0,
        [pos === 'top' ? 'bottom' : 'top']: '100%',
        display: 'block',
        zIndex: 10,
        pointerEvents: 'none',
      }}
    >
      <path d={d} fill={SB} />
    </svg>
  )
}

export default function SuperAdminLayout({ children }: { children: React.ReactNode }) {
  const { isAuthenticated, user, logout } = useAuthStore()
  const router   = useRouter()
  const pathname = usePathname()
  const [collapsed, setCollapsed] = useState(false)
  const [menuOpen, setMenuOpen] = useState(false)

  useEffect(() => {
    if (!isAuthenticated) { router.push('/login'); return }
    if (user?.role !== 'SUPERADMIN') { router.push('/dashboard') }
  }, [isAuthenticated, user, router])

  if (!isAuthenticated || user?.role !== 'SUPERADMIN') return null

  const handleLogout = () => { logout(); window.location.href = '/login' }
  const sbW = collapsed ? WC : W

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        /* ── ENTRADA ── */
        @keyframes fadeSlideIn {
          from { opacity: 0; transform: translateX(-12px); }
          to   { opacity: 1; transform: translateX(0); }
        }
        @keyframes fadeIn {
          from { opacity: 0; transform: translateY(6px); }
          to   { opacity: 1; transform: translateY(0); }
        }
        @keyframes pdot {
          0%, 100% { box-shadow: 0 0 0 0 rgba(74,222,128,.5); }
          50%       { box-shadow: 0 0 0 5px rgba(74,222,128,0); }
        }
        @keyframes shimmer {
          0%   { background-position: -200% center; }
          100% { background-position:  200% center; }
        }

        .sa-root {
          display: flex;
          min-height: 100vh;
          background: ${PG};
          font-family: 'Plus Jakarta Sans', sans-serif;
        }

        /* ── SIDEBAR ── */
        .sa-sidebar {
          min-height: 100vh;
          /* degradado sutil: más oscuro arriba, base abajo */
          background: linear-gradient(175deg, ${SB2} 0%, ${SB} 40%, #1f3b2a 100%);
          display: flex;
          flex-direction: column;
          position: fixed;
          left: 0; top: 0;
          z-index: 50;
          overflow: visible;
          transition: width .3s cubic-bezier(.4,0,.2,1);
          animation: fadeSlideIn .35s ease both;
        }

        /* línea dorada top */
        .sa-sidebar::before {
          content: '';
          position: absolute;
          top: 0; left: 0; right: 0;
          height: 3px;
          background: linear-gradient(90deg, transparent, ${GOLD}, transparent);
          opacity: 0.5;
          z-index: 10;
        }

        /* ── TOGGLE ── */
        .sa-toggle {
          position: absolute;
          right: -14px; top: 52px;
          width: 28px; height: 28px;
          border-radius: 8px;
          background: ${SB2};
          border: 1.5px solid rgba(255,255,255,.12);
          display: flex; align-items: center; justify-content: center;
          cursor: pointer;
          color: rgba(255,255,255,.4);
          transition: all .2s;
          z-index: 100;
          flex-shrink: 0;
          box-shadow: 2px 2px 8px rgba(0,0,0,.35);
        }
        .sa-toggle:hover {
          border-color: ${GOLD};
          color: ${GOLD};
          box-shadow: 0 0 0 3px rgba(201,168,76,0.15);
        }

        /* ── TOP ── */
        .sa-top {
          padding: 48px 12px 28px;
          display: flex;
          flex-direction: column;
          align-items: center;
          gap: 10px;
          position: relative;
          z-index: 1;
          flex-shrink: 0;
          overflow: hidden;
          transition: padding .3s;
        }

        .sa-av-wrap {
          position: relative;
          width: 64px; height: 64px;
          flex-shrink: 0;
          animation: fadeIn .4s .1s ease both;
        }

        .sa-av {
          width: 64px; height: 64px;
          border-radius: 50%;
          border: 2.5px solid ${GOLD};
          /* degradado sutil en el avatar */
          background: linear-gradient(135deg, rgba(201,168,76,0.18), rgba(201,168,76,0.06));
          display: flex; align-items: center; justify-content: center;
          transition: transform .25s, box-shadow .25s;
          cursor: default;
        }
        .sa-av:hover {
          transform: scale(1.06);
          box-shadow: 0 0 0 6px rgba(201,168,76,0.12);
        }
        .sa-av span {
          font-size: 24px; font-weight: 800; color: ${GOLD};
        }

        .sa-dot {
          position: absolute; bottom: 2px; right: 2px;
          width: 12px; height: 12px;
          border-radius: 50%;
          background: #4ade80;
          border: 2px solid ${SB2};
          animation: pdot 2.5s ease-in-out infinite;
        }

        /* ── USER INFO ── */
        .sa-userinfo {
          text-align: center;
          overflow: hidden;
          transition: opacity .25s, max-height .35s;
          max-height: 80px;
          animation: fadeIn .4s .2s ease both;
        }
        .sa-userinfo.hidden {
          opacity: 0; max-height: 0; pointer-events: none;
        }

        .sa-name {
          font-size: 13px; font-weight: 700; color: #fff;
          white-space: nowrap;
          margin-bottom: 4px;
        }

        /* badge de rol con shimmer */
        .sa-role {
          display: inline-block;
          font-size: 8px; font-weight: 700;
          letter-spacing: 2.5px; text-transform: uppercase;
          color: ${GOLD};
          background: rgba(201,168,76,0.1);
          border: 1px solid rgba(201,168,76,0.2);
          border-radius: 20px;
          padding: 2px 9px;
          margin-bottom: 5px;
          /* shimmer muy sutil */
          background-image: linear-gradient(
            90deg,
            rgba(201,168,76,0.08) 0%,
            rgba(201,168,76,0.22) 50%,
            rgba(201,168,76,0.08) 100%
          );
          background-size: 200% auto;
          animation: shimmer 3.5s linear infinite;
        }

        .sa-email {
          font-size: 9px;
          color: rgba(255,255,255,.2);
          white-space: nowrap;
        }

        /* ── SEPARATOR ── */
        .sa-sep {
          height: 1px; margin: 0 14px;
          flex-shrink: 0;
          background: linear-gradient(90deg, transparent, rgba(255,255,255,.07), transparent);
          position: relative; z-index: 1;
        }

        /* ── NAV ── */
        .sa-nav {
          flex: 1; padding: 16px 0 10px;
          display: flex; flex-direction: column;
          position: relative; z-index: 1;
          overflow: visible;
        }

        .sa-section {
          font-size: 9px; font-weight: 700;
          letter-spacing: 2px; text-transform: uppercase;
          color: rgba(255,255,255,.14);
          padding: 0 18px 8px;
          flex-shrink: 0; overflow: hidden;
          transition: opacity .2s, max-height .2s;
          max-height: 30px; white-space: nowrap;
        }
        .sa-section.hidden { opacity: 0; max-height: 0; }

        /* ── NAV ITEM ── */
        .sa-item {
          position: relative;
          display: flex; align-items: center; gap: 10px;
          height: 50px;
          text-decoration: none;
          color: rgba(255,255,255,.38);
          font-size: 13px; font-weight: 500;
          transition: color .2s, padding .3s;
          cursor: pointer; flex-shrink: 0;
          overflow: visible; white-space: nowrap;
        }

        .sa-item:hover:not(.on) { color: rgba(255,255,255,.82); }
        .sa-item:hover:not(.on) .sa-ico {
          background: rgba(255,255,255,.07);
          transform: translateX(2px);
        }

        /* tooltip */
        .sa-tooltip {
          position: absolute;
          left: calc(100% + 14px); top: 50%;
          transform: translateY(-50%);
          background: rgba(10,20,14,.94);
          color: #fff; font-size: 11px; font-weight: 600;
          padding: 6px 12px; border-radius: 8px;
          border: 1px solid rgba(255,255,255,.08);
          white-space: nowrap; opacity: 0; pointer-events: none;
          transition: opacity .15s; z-index: 200;
          box-shadow: 0 4px 14px rgba(0,0,0,.35);
        }
        .sa-item:hover .sa-tooltip { opacity: 1; }

        .sa-ico {
          width: 36px; height: 36px; border-radius: 10px;
          display: flex; align-items: center; justify-content: center;
          transition: background .2s, transform .2s;
          flex-shrink: 0; position: relative; z-index: 3;
        }

        .sa-txt {
          position: relative; z-index: 3;
          overflow: hidden;
          transition: opacity .2s, max-width .3s;
          max-width: 160px;
        }
        .sa-txt.hidden { opacity: 0; max-width: 0; }

        /* ── ACTIVE PILL ── */
        .sa-item.on { color: ${SB}; font-weight: 700; }
        .sa-item.on::before {
          content: '';
          position: absolute;
          top: 5px; bottom: 5px; right: 0; left: 8px;
          background: ${PG};
          border-radius: 999px 0 0 999px;
          z-index: 1;
        }
        .sa-item.on .sa-ico { background: rgba(201,168,76,0.18); }

        /* ── FOOTER ── */
        .sa-footer {
          padding: 4px 0 28px;
          flex-shrink: 0; position: relative; z-index: 1;
        }

        .sa-logout {
          display: flex; align-items: center; gap: 10px;
          height: 46px; width: 100%;
          background: none; border: none; cursor: pointer;
          font-family: 'Plus Jakarta Sans', sans-serif;
          font-size: 12px; font-weight: 600;
          color: rgba(255,255,255,.18);
          transition: color .2s, padding .3s;
          white-space: nowrap; overflow: hidden;
        }
        .sa-logout:hover { color: #ff8a8a; }
        .sa-logout:hover .sa-ico-sm { background: rgba(255,100,100,.07); }

        .sa-ico-sm {
          width: 34px; height: 34px; border-radius: 9px;
          display: flex; align-items: center; justify-content: center;
          background: rgba(255,255,255,.04);
          transition: background .2s; flex-shrink: 0;
        }

        .sa-logout-txt {
          overflow: hidden;
          transition: opacity .2s, max-width .3s;
          max-width: 160px;
        }
        .sa-logout-txt.hidden { opacity: 0; max-width: 0; }

        /* ── MAIN ── */
        .sa-main {
          flex: 1;
          padding: 42px 44px 60px;
          min-height: 100vh;
          background: ${PG};
          transition: margin-left .3s cubic-bezier(.4,0,.2,1);
        }

        .sa-topbar {
          display: none; position: fixed; top: 0; left: 0; right: 0; height: 56px;
          background: ${SB}; z-index: 60; align-items: center;
          padding: 0 16px; gap: 12px;
          border-bottom: 1px solid rgba(255,255,255,.08);
        }
        .sa-mob-burger {
          background: none; border: none; cursor: pointer;
          width: 36px; height: 36px; border-radius: 9px;
          display: flex; align-items: center; justify-content: center;
          color: rgba(255,255,255,.8); flex-shrink: 0; transition: background .15s;
        }
        .sa-mob-burger:hover { background: rgba(255,255,255,.1); }
        .sa-topbar-title { font-size: 14px; font-weight: 700; color: #fff; flex: 1; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .sa-overlay { display: none; position: fixed; inset: 0; background: rgba(0,0,0,.45); z-index: 49; }
        @media (max-width: 768px) {
          .sa-topbar { display: flex; }
          .sa-toggle { display: none; }
          .sa-sidebar { transform: translateX(-100%) !important; width: ${W}px !important; transition: transform .3s cubic-bezier(.4,0,.2,1); }
          .sa-sidebar.open { transform: translateX(0) !important; }
          .sa-overlay { display: block; opacity: 0; pointer-events: none; transition: opacity .3s; }
          .sa-overlay.open { opacity: 1; pointer-events: auto; }
          .sa-main { margin-left: 0 !important; padding: 72px 16px 80px !important; }
          .sa-txt.hidden { opacity: 1 !important; max-width: 160px !important; }
          .sa-userinfo.hidden { opacity: 1 !important; max-height: 80px !important; pointer-events: auto !important; }
          .sa-section.hidden { opacity: 1 !important; max-height: 30px !important; }
          .sa-logout-txt.hidden { opacity: 1 !important; max-width: 160px !important; }
        }
      `}</style>

      <div className="sa-root">
        <div className="sa-topbar">
          <button type="button" className="sa-mob-burger" onClick={() => setMenuOpen(m => !m)}>
            {menuOpen ? <X size={20} strokeWidth={2} /> : <Menu size={20} strokeWidth={2} />}
          </button>
          <span className="sa-topbar-title">Super Admin</span>
        </div>
        <div className={`sa-overlay${menuOpen ? ' open' : ''}`} onClick={() => setMenuOpen(false)} />
        <aside className={`sa-sidebar${menuOpen ? ' open' : ''}`} style={{ width: sbW }}>

          <button
            className="sa-toggle"
            onClick={() => setCollapsed(!collapsed)}
            title={collapsed ? 'Expandir' : 'Colapsar'}
          >
            {collapsed
              ? <ChevronRight size={12} strokeWidth={2.5} />
              : <ChevronLeft  size={12} strokeWidth={2.5} />
            }
          </button>

          <div className="sa-top">
            <div className="sa-av-wrap">
              <div className="sa-av">
                <span>{user?.name?.[0] ?? 'S'}</span>
              </div>
              <div className="sa-dot" />
            </div>
            <div className={`sa-userinfo${collapsed ? ' hidden' : ''}`}>
              <div className="sa-name">{user?.name}</div>
              <div className="sa-role">Super Admin</div>
              <div className="sa-email">{user?.email}</div>
            </div>
          </div>

          <div className="sa-sep" />

          <nav className="sa-nav">
            <div className={`sa-section${collapsed ? ' hidden' : ''}`}>
              Menú principal
            </div>

            {navItems.map((item) => {
              const isActive = pathname === item.href || pathname.startsWith(item.href + '/')
              return (
                <Link
                  key={item.href}
                  href={item.href}
                  className={`sa-item${isActive ? ' on' : ''}`}
                  style={{ padding: collapsed ? '0 0 0 18px' : '0 0 0 14px' }}
                  onClick={() => setMenuOpen(false)}
                >
                  {isActive && <Corner pos="top" />}
                  {isActive && <Corner pos="bottom" />}
                  {collapsed && <span className="sa-tooltip">{item.label}</span>}

                  <div className="sa-ico">
                    <item.icon
                      size={17}
                      strokeWidth={isActive ? 2.5 : 1.8}
                      color={isActive ? GOLD : 'currentColor'}
                    />
                  </div>
                  <span className={`sa-txt${collapsed ? ' hidden' : ''}`}>
                    {item.label}
                  </span>
                </Link>
              )
            })}
          </nav>

          <div className="sa-sep" />

          <div className="sa-footer">
            <button
              className="sa-logout"
              onClick={handleLogout}
              style={{ padding: collapsed ? '0 0 0 18px' : '0 0 0 14px' }}
            >
              <div className="sa-ico-sm">
                <LogOut size={14} strokeWidth={1.8} />
              </div>
              <span className={`sa-logout-txt${collapsed ? ' hidden' : ''}`}>
                Cerrar sesión
              </span>
            </button>
          </div>

        </aside>

        <main className="sa-main" style={{ marginLeft: sbW }}>
          {children}
        </main>
      </div>
    </>
  )
}