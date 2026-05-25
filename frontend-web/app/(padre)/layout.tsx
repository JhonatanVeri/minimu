'use client'

import { useEffect, useState } from 'react'
import { useRouter, usePathname } from 'next/navigation'
import { useAuthStore } from '@/stores/auth.store'
import Link from 'next/link'
import { LayoutDashboard, GraduationCap, Calendar, LogOut, ChevronDown, Menu, X } from 'lucide-react'
import { PadreProvider, usePadre } from './padre-context'

const navItems = [
  { label: 'Dashboard',  href: '/p-dashboard',  icon: LayoutDashboard },
  { label: 'Notas',      href: '/p-notas',      icon: GraduationCap  },
  { label: 'Calendario', href: '/p-calendario', icon: Calendar       },
]

function PadreSidebar() {
  const { user, institution, logout } = useAuthStore()
  const pathname = usePathname()
  const { children, activeChild, setActive, loading } = usePadre()
  const [showPicker, setShowPicker] = useState(false)
  const [menuOpen, setMenuOpen] = useState(false)

  const primary   = institution?.primary_color   ?? '#1d3528'
  const secondary = institution?.secondary_color ?? '#C9A84C'
  const secDim    = `${secondary}26`
  const instName  = institution?.name ?? 'Mi Institución'
  const instLogo  = institution?.logo_url
  const instInit  = instName[0]?.toUpperCase() ?? 'P'

  const handleLogout = () => { logout(); window.location.href = '/login' }

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
        :root {
          --sb:   ${primary}; --sbw: 248px; --pg: #edf0eb;
          --acc:  ${secondary}; --adim: ${secDim}; --ph: 46px;
        }
        .pd-root { display:flex; min-height:100vh; background:var(--pg); font-family:'Plus Jakarta Sans',sans-serif; }
        .pd-sidebar {
          width:var(--sbw); min-height:100vh; background:var(--sb);
          display:flex; flex-direction:column;
          position:fixed; left:0; top:0; z-index:50;
          overflow-y:auto; overflow-x:visible;
        }
        .pd-sidebar::-webkit-scrollbar { width:0; }
        .pd-inst {
          position:relative; z-index:1; padding:24px 18px 16px;
          display:flex; flex-direction:column; align-items:center; gap:8px; flex-shrink:0;
        }
        .pd-inst-logo {
          width:52px; height:52px; border-radius:14px;
          background:var(--adim); border:2px solid var(--acc);
          display:flex; align-items:center; justify-content:center;
          font-size:18px; font-weight:800; color:var(--acc); overflow:hidden; flex-shrink:0;
        }
        .pd-inst-logo img { width:100%; height:100%; object-fit:cover; }
        .pd-inst-name { font-size:12px; font-weight:700; color:#fff; text-align:center; line-height:1.3; }
        .pd-inst-role { font-size:9px; font-weight:700; color:var(--acc); letter-spacing:2px; text-transform:uppercase; }
        .pd-sep {
          height:1px; margin:0 18px; flex-shrink:0;
          background:linear-gradient(90deg,transparent,rgba(255,255,255,.09),transparent);
          position:relative; z-index:1;
        }
        .pd-child-selector { position:relative; z-index:10; margin:12px 14px 6px; flex-shrink:0; }
        .pd-child-btn {
          width:100%; display:flex; align-items:center; gap:10px;
          background:rgba(255,255,255,.08); border:1px solid rgba(255,255,255,.12);
          border-radius:12px; padding:10px 12px; cursor:pointer; transition:background .15s;
        }
        .pd-child-btn:hover { background:rgba(255,255,255,.12); }
        .pd-child-av {
          width:32px; height:32px; border-radius:50%;
          background:var(--adim); border:1.5px solid var(--acc);
          display:flex; align-items:center; justify-content:center;
          font-size:12px; font-weight:800; color:var(--acc); flex-shrink:0;
        }
        .pd-child-info { flex:1; min-width:0; text-align:left; }
        .pd-child-name  { font-size:12px; font-weight:700; color:#fff; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
        .pd-child-grade { font-size:10px; color:rgba(255,255,255,.4); margin-top:1px; }
        .pd-child-dropdown {
          position:absolute; top:calc(100% + 6px); left:0; right:0;
          background:#fff; border-radius:12px;
          box-shadow:0 8px 24px rgba(0,0,0,.18); overflow:hidden; z-index:100;
        }
        .pd-child-option {
          display:flex; align-items:center; gap:10px; padding:10px 14px; cursor:pointer;
          transition:background .12s; border-bottom:.5px solid rgba(29,53,40,.06);
        }
        .pd-child-option:last-child { border-bottom:none; }
        .pd-child-option:hover { background:#f7faf7; }
        .pd-child-option.sel { background:rgba(29,53,40,.06); }
        .pd-opt-av {
          width:30px; height:30px; border-radius:50%;
          background:rgba(201,168,76,.15); border:1.5px solid rgba(201,168,76,.3);
          display:flex; align-items:center; justify-content:center;
          font-size:11px; font-weight:800; color:#92731f; flex-shrink:0;
        }
        .pd-opt-name  { font-size:12px; font-weight:700; color:#1d3528; }
        .pd-opt-grade { font-size:10px; color:#9aab9f; margin-top:1px; }
        .pd-nav { flex:1; padding:12px 0 6px; display:flex; flex-direction:column; position:relative; z-index:1; overflow:visible; }
        .pd-lbl { font-size:9px; font-weight:700; letter-spacing:2px; text-transform:uppercase; color:rgba(255,255,255,.17); padding:0 22px 6px; }
        .pd-item {
          position:relative; display:flex; align-items:center; gap:10px;
          height:var(--ph); padding:0 0 0 16px;
          text-decoration:none; color:rgba(255,255,255,.42);
          font-size:13px; font-weight:500;
          transition:color .18s; cursor:pointer; overflow:visible; z-index:1; flex-shrink:0;
        }
        .pd-item:hover:not(.on) { color:rgba(255,255,255,.78); }
        .pd-item:hover:not(.on) .pd-ico { background:rgba(255,255,255,.07); transform:translateX(2px); }
        .pd-ico {
          width:30px; height:30px; border-radius:9px;
          display:flex; align-items:center; justify-content:center;
          transition:background .18s,transform .18s; flex-shrink:0; position:relative; z-index:3;
        }
        .pd-txt { position:relative; z-index:3; }
        .pd-item.on { color:var(--sb); font-weight:700; }
        .pd-item.on::before { content:''; position:absolute; inset:0; background:var(--pg); border-radius:36px 0 0 36px; z-index:2; }
        .pd-item.on::after {
          content:''; position:absolute; right:0; top:-18px; width:18px; height:18px;
          background:var(--sb);
          -webkit-mask-image:radial-gradient(circle at 0% 100%,transparent 70%,black 71%);
          mask-image:radial-gradient(circle at 0% 100%,transparent 70%,black 71%);
          z-index:2; pointer-events:none;
        }
        .pd-corner {
          display:none; position:absolute; right:0; bottom:-18px; width:18px; height:18px;
          background:var(--sb);
          -webkit-mask-image:radial-gradient(circle at 0% 0%,transparent 70%,black 71%);
          mask-image:radial-gradient(circle at 0% 0%,transparent 70%,black 71%);
          z-index:2; pointer-events:none;
        }
        .pd-item.on .pd-corner { display:block; }
        .pd-item.on .pd-ico { background:var(--adim); }
        .pd-user { position:relative; z-index:1; padding:12px 18px 16px; display:flex; align-items:center; gap:10px; flex-shrink:0; }
        .pd-av {
          width:34px; height:34px; border-radius:50%;
          background:var(--adim); border:1.5px solid var(--acc);
          display:flex; align-items:center; justify-content:center;
          font-size:13px; font-weight:800; color:var(--acc); flex-shrink:0;
        }
        .pd-uname  { font-size:12px; font-weight:700; color:#fff; }
        .pd-uemail { font-size:10px; color:rgba(255,255,255,.28); }
        .pd-logout {
          display:flex; align-items:center; gap:10px; height:42px; padding:0 0 0 16px;
          width:100%; background:none; border:none; cursor:pointer;
          font-family:'Plus Jakarta Sans',sans-serif; font-size:12px; font-weight:600;
          color:rgba(255,255,255,.22); transition:color .18s; flex-shrink:0;
        }
        .pd-logout:hover { color:#ff8888; }
        .pd-logout:hover .pd-ico-sm { background:rgba(255,100,100,.08); }
        .pd-ico-sm {
          width:30px; height:30px; border-radius:9px;
          display:flex; align-items:center; justify-content:center;
          background:rgba(255,255,255,.04); transition:background .18s; flex-shrink:0;
        }
        .pd-main { margin-left:var(--sbw); flex:1; padding:40px 40px 60px; min-height:100vh; background:var(--pg); }

        .pd-topbar {
          display:none; position:fixed; top:0; left:0; right:0; height:56px;
          background:var(--sb); z-index:60; align-items:center;
          padding:0 16px; gap:12px; border-bottom:1px solid rgba(255,255,255,.08);
        }
        .pd-burger {
          background:none; border:none; cursor:pointer;
          width:36px; height:36px; border-radius:9px;
          display:flex; align-items:center; justify-content:center;
          color:rgba(255,255,255,.8); flex-shrink:0; transition:background .15s;
        }
        .pd-burger:hover { background:rgba(255,255,255,.1); }
        .pd-topbar-title { font-size:14px; font-weight:700; color:#fff; flex:1; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
        .pd-overlay { display:none; position:fixed; inset:0; background:rgba(0,0,0,.45); z-index:49; }
        @media (max-width: 768px) {
          .pd-topbar { display:flex; }
          .pd-sidebar { transform:translateX(-100%); transition:transform .3s cubic-bezier(.4,0,.2,1); }
          .pd-sidebar.open { transform:translateX(0); }
          .pd-overlay { display:block; opacity:0; pointer-events:none; transition:opacity .3s; }
          .pd-overlay.open { opacity:1; pointer-events:auto; }
          .pd-main { margin-left:0 !important; padding:72px 16px 80px !important; }
        }
      `}</style>

      <div className="pd-topbar">
        <button type="button" className="pd-burger" onClick={() => setMenuOpen(m => !m)}>
          {menuOpen ? <X size={20} strokeWidth={2} /> : <Menu size={20} strokeWidth={2} />}
        </button>
        <span className="pd-topbar-title">{instName}</span>
      </div>
      <div className={`pd-overlay${menuOpen ? ' open' : ''}`} onClick={() => setMenuOpen(false)} />

      {showPicker && <div style={{ position:'fixed', inset:0, zIndex:9 }} onClick={() => setShowPicker(false)} />}

      <aside className={`pd-sidebar${menuOpen ? ' open' : ''}`}>
        <div className="pd-inst">
          <div className="pd-inst-logo">
            {instLogo ? <img src={instLogo} alt={instName} /> : instInit}
          </div>
          <div className="pd-inst-name">{instName}</div>
          <div className="pd-inst-role">Padre / Acudiente</div>
        </div>

        <div className="pd-sep" />

        {/* Selector de hijo */}
        <div className="pd-child-selector">
          <button className="pd-child-btn" onClick={() => setShowPicker(p => !p)}>
            <div className="pd-child-av">{activeChild?.name?.[0] ?? '?'}</div>
            <div className="pd-child-info">
              <div className="pd-child-name">
                {loading ? 'Cargando...' : (activeChild?.name ?? 'Sin hijos vinculados')}
              </div>
              <div className="pd-child-grade">
                {activeChild
                  ? `${activeChild.grade ?? 'Sin grado'}${activeChild.group ? ` · ${activeChild.group}` : ''}`
                  : 'Contacta al rector'}
              </div>
            </div>
            {children.length > 1 && (
              <ChevronDown
                size={13} color="rgba(255,255,255,.4)"
                style={{ transform: showPicker ? 'rotate(180deg)' : 'none', transition: 'transform .2s', flexShrink: 0 }}
              />
            )}
          </button>

          {showPicker && children.length > 1 && (
            <div className="pd-child-dropdown">
              {children.map(c => (
                <div key={c.id}
                  className={`pd-child-option${activeChild?.id === c.id ? ' sel' : ''}`}
                  onClick={() => { setActive(c); setShowPicker(false) }}
                >
                  <div className="pd-opt-av">{c.name[0]}</div>
                  <div>
                    <div className="pd-opt-name">{c.name}</div>
                    <div className="pd-opt-grade">
                      {c.grade ?? 'Sin grado'}{c.group ? ` · ${c.group}` : ''}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>

        <nav className="pd-nav">
          <div className="pd-lbl">Menú principal</div>
          {navItems.map((item) => {
            const isActive = pathname === item.href || pathname.startsWith(item.href + '/')
            return (
              <Link key={item.href} href={item.href} className={`pd-item${isActive ? ' on' : ''}`}
                onClick={() => setMenuOpen(false)}>
                <div className="pd-ico">
                  <item.icon size={14} strokeWidth={isActive ? 2.5 : 1.8}
                    color={isActive ? secondary : 'currentColor'} />
                </div>
                <span className="pd-txt">{item.label}</span>
                <span className="pd-corner" />
              </Link>
            )
          })}
        </nav>

        <div className="pd-sep" />

        <div className="pd-user">
          <div className="pd-av">{user?.name?.[0] ?? 'P'}</div>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div className="pd-uname" style={{ overflow:'hidden', textOverflow:'ellipsis', whiteSpace:'nowrap' }}>
              {user?.name}
            </div>
            <div className="pd-uemail" style={{ overflow:'hidden', textOverflow:'ellipsis', whiteSpace:'nowrap' }}>
              {user?.email}
            </div>
          </div>
        </div>

        <button className="pd-logout" onClick={handleLogout}>
          <div className="pd-ico-sm"><LogOut size={13} strokeWidth={1.8} /></div>
          Cerrar sesión
        </button>
      </aside>
    </>
  )
}

export default function PadreLayout({ children }: { children: React.ReactNode }) {
  const { isAuthenticated, user, institution } = useAuthStore()
  const router   = useRouter()
  const [hydrated, setHydrated] = useState(false)

  useEffect(() => { setHydrated(true) }, [])

  useEffect(() => {
    if (!hydrated) return
    if (!isAuthenticated) { router.push('/login'); return }
    if (user?.role !== 'PARENT') { router.push('/login') }
  }, [hydrated, isAuthenticated, user, router])

  if (!hydrated) return null
  if (!isAuthenticated || user?.role !== 'PARENT') return null

  // Verificar enable_parents
  const enableParents = (institution as unknown as { enable_parents?: boolean })?.enable_parents

  if (enableParents === false) {
    return (
      <div style={{
        minHeight: '100vh', display: 'flex', alignItems: 'center', justifyContent: 'center',
        background: '#f0f7eb', fontFamily: "'Plus Jakarta Sans', sans-serif",
        flexDirection: 'column', gap: 16, padding: 40, textAlign: 'center',
      }}>
        <div style={{
          width: 64, height: 64, borderRadius: 18,
          background: 'rgba(239,68,68,.1)', border: '2px solid rgba(239,68,68,.2)',
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          fontSize: 28,
        }}>🔒</div>
        <div style={{ fontSize: 20, fontWeight: 800, color: '#1d3528' }}>
          Acceso no disponible
        </div>
        <div style={{ fontSize: 14, color: '#6b8070', maxWidth: 360, lineHeight: 1.6 }}>
          El módulo de padres de familia no está habilitado para esta institución.
          Contacta al rector si crees que esto es un error.
        </div>
        <button
          onClick={() => { useAuthStore.getState().logout(); window.location.href = '/login' }}
          style={{
            marginTop: 8, padding: '12px 28px', borderRadius: 11, border: 'none',
            background: 'linear-gradient(135deg,#1d3528,#2a4a36)',
            color: '#fff', fontWeight: 700, fontSize: 13,
            fontFamily: "'Plus Jakarta Sans', sans-serif", cursor: 'pointer',
          }}
        >
          Cerrar sesión
        </button>
      </div>
    )
  }

  return (
    <PadreProvider>
      <div className="pd-root">
        <PadreSidebar />
        <main className="pd-main">{children}</main>
      </div>
    </PadreProvider>
  )
}