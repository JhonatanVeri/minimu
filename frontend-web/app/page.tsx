/**
 * Archivo:      app/page.tsx
 * Descripción:  Página raíz de la aplicación. Redirige al dashboard
 *               correspondiente según el rol del usuario autenticado.
 *               Si no hay sesión activa, redirige a /login.
 * Autor:        Jhonatan Felipe Vera Rico
 * Creado:       2026-05-25
 * Modificado:   2026-05-25
 * Dependencias: stores/auth.store, next/navigation
 */
'use client'

import { useEffect } from 'react'
import Image from 'next/image'
import { useRouter } from 'next/navigation'
import { useAuthStore } from '@/stores/auth.store'
import { useHydrated } from '@/lib/hooks/use-hydrated'

export default function Home() {
  const router = useRouter()
  const { isAuthenticated, user } = useAuthStore()
  const hydrated = useHydrated()

  useEffect(() => {
    if (!hydrated || !isAuthenticated) return
    switch (user?.role) {
      case 'SUPERADMIN':                          router.push('/sa-dashboard'); break
      case 'RECTOR': case 'ADMIN': case 'DIRECTOR': router.push('/r-dashboard'); break
      case 'TEACHER':                             router.push('/d-dashboard'); break
      case 'STUDENT':                             router.push('/e-dashboard'); break
      case 'PARENT':                              router.push('/p-dashboard'); break
      default:                                    router.push('/login')
    }
  }, [hydrated, isAuthenticated, user, router])

  if (!hydrated) return null
  if (isAuthenticated) return null // redirigiendo

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800;900&display=swap');
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        .lp {
          font-family: 'Plus Jakarta Sans', sans-serif;
          min-height: 100vh;
          background: #0d1f16;
          color: #fff;
          overflow-x: hidden;
        }

        /* ── NAV ── */
        .lp-nav {
          display: flex; align-items: center; justify-content: space-between;
          padding: 20px 60px;
          position: fixed; top: 0; left: 0; right: 0; z-index: 50;
          background: rgba(13,31,22,.85);
          backdrop-filter: blur(12px);
          border-bottom: .5px solid rgba(255,255,255,.06);
        }
        .lp-nav-logo {
          display: flex; align-items: center; gap: 10px;
        }
        .lp-nav-logo img { height: 36px; width: auto; object-fit: contain; }
        .lp-nav-links { display: flex; align-items: center; gap: 8px; }
        .lp-nav-link {
          padding: 9px 20px; border-radius: 10px;
          font-size: 13px; font-weight: 600; cursor: pointer;
          font-family: 'Plus Jakarta Sans', sans-serif;
          border: none; transition: all .2s;
        }
        .lp-nav-ghost {
          background: transparent; color: rgba(255,255,255,.6);
        }
        .lp-nav-ghost:hover { color: #fff; background: rgba(255,255,255,.07); }
        .lp-nav-solid {
          background: #C9A84C; color: #0d1f16; font-weight: 700;
        }
        .lp-nav-solid:hover { background: #d4b05a; transform: translateY(-1px); }

        /* ── HERO ── */
        .lp-hero {
          min-height: 100vh;
          display: flex; flex-direction: column;
          align-items: center; justify-content: center;
          text-align: center;
          padding: 120px 40px 80px;
          position: relative; overflow: hidden;
        }

        /* fondo animado */
        .lp-hero::before {
          content: '';
          position: absolute; inset: 0;
          background:
            radial-gradient(ellipse 80% 60% at 50% -10%, rgba(201,168,76,.18) 0%, transparent 60%),
            radial-gradient(ellipse 60% 50% at 80% 80%, rgba(29,53,40,.6) 0%, transparent 60%);
          pointer-events: none;
        }

        .lp-hero-badge {
          display: inline-flex; align-items: center; gap:8px;
          padding: 7px 16px; border-radius: 20px;
          background: rgba(201,168,76,.12); border: .5px solid rgba(201,168,76,.3);
          font-size: 12px; font-weight: 700; color: #C9A84C;
          letter-spacing: .5px; margin-bottom: 28px;
          animation: fadeUp .6s ease both;
        }
        .lp-hero-badge span {
          width: 6px; height: 6px; border-radius: 50%;
          background: #C9A84C; animation: pulse 2s ease infinite;
        }

        .lp-hero-title {
          font-size: clamp(40px, 7vw, 76px);
          font-weight: 900; line-height: 1.05;
          letter-spacing: -2px;
          margin-bottom: 24px;
          animation: fadeUp .6s .1s ease both; opacity: 0;
        }
        .lp-hero-title .gold { color: #C9A84C; }
        .lp-hero-title .dim  { color: rgba(255,255,255,.4); }

        .lp-hero-sub {
          font-size: 18px; color: rgba(255,255,255,.5);
          max-width: 560px; line-height: 1.7; margin-bottom: 44px;
          animation: fadeUp .6s .2s ease both; opacity: 0;
        }

        .lp-hero-btns {
          display: flex; gap: 12px; flex-wrap: wrap; justify-content: center;
          animation: fadeUp .6s .3s ease both; opacity: 0;
        }
        .lp-btn-primary {
          padding: 15px 36px; border-radius: 13px; border: none;
          background: linear-gradient(135deg, #C9A84C, #d4b05a);
          color: #0d1f16; font-size: 14px; font-weight: 800;
          font-family: 'Plus Jakarta Sans', sans-serif;
          cursor: pointer; transition: all .2s;
          box-shadow: 0 8px 24px rgba(201,168,76,.3);
        }
        .lp-btn-primary:hover { transform: translateY(-2px); box-shadow: 0 12px 32px rgba(201,168,76,.4); }
        .lp-btn-secondary {
          padding: 15px 36px; border-radius: 13px;
          border: 1.5px solid rgba(255,255,255,.15);
          background: rgba(255,255,255,.05);
          color: #fff; font-size: 14px; font-weight: 700;
          font-family: 'Plus Jakarta Sans', sans-serif;
          cursor: pointer; transition: all .2s;
        }
        .lp-btn-secondary:hover { background: rgba(255,255,255,.1); border-color: rgba(255,255,255,.3); }

        /* ── STATS ── */
        .lp-stats {
          display: flex; gap: 48px; justify-content: center; flex-wrap: wrap;
          margin-top: 72px; padding-top: 40px;
          border-top: .5px solid rgba(255,255,255,.07);
          animation: fadeUp .6s .4s ease both; opacity: 0;
        }
        .lp-stat-val   { font-size: 32px; font-weight: 900; color: #fff; }
        .lp-stat-label { font-size: 12px; color: rgba(255,255,255,.4); font-weight: 600; margin-top: 4px; }

        /* ── FEATURES ── */
        .lp-features {
          padding: 100px 60px;
          background: #0a1a10;
        }
        .lp-section-label {
          font-size: 11px; font-weight: 700; color: #C9A84C;
          letter-spacing: 3px; text-transform: uppercase;
          text-align: center; margin-bottom: 14px;
        }
        .lp-section-title {
          font-size: clamp(28px, 4vw, 44px); font-weight: 800;
          text-align: center; line-height: 1.2; margin-bottom: 60px;
          color: #fff;
        }
        .lp-section-title span { color: #C9A84C; }

        .lp-feat-grid {
          display: grid;
          grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
          gap: 20px; max-width: 1100px; margin: 0 auto;
        }
        .lp-feat-card {
          background: rgba(255,255,255,.04);
          border: .5px solid rgba(255,255,255,.08);
          border-radius: 20px; padding: 28px;
          transition: all .25s;
        }
        .lp-feat-card:hover {
          background: rgba(255,255,255,.07);
          border-color: rgba(201,168,76,.25);
          transform: translateY(-3px);
        }
        .lp-feat-ico {
          width: 48px; height: 48px; border-radius: 13px;
          background: rgba(201,168,76,.12);
          display: flex; align-items: center; justify-content: center;
          font-size: 22px; margin-bottom: 16px;
        }
        .lp-feat-title { font-size: 16px; font-weight: 700; color: #fff; margin-bottom: 8px; }
        .lp-feat-desc  { font-size: 13px; color: rgba(255,255,255,.45); line-height: 1.6; }

        /* ── ROLES ── */
        .lp-roles {
          padding: 100px 60px;
          background: #0d1f16;
        }
        .lp-roles-grid {
          display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
          gap: 16px; max-width: 900px; margin: 0 auto;
        }
        .lp-role-card {
          background: rgba(255,255,255,.03);
          border: .5px solid rgba(255,255,255,.07);
          border-radius: 16px; padding: 24px 20px;
          text-align: center; transition: all .2s;
        }
        .lp-role-card:hover {
          background: rgba(255,255,255,.06);
          border-color: rgba(201,168,76,.2);
        }
        .lp-role-ico   { font-size: 32px; margin-bottom: 12px; }
        .lp-role-title { font-size: 14px; font-weight: 700; color: #fff; margin-bottom: 6px; }
        .lp-role-desc  { font-size: 12px; color: rgba(255,255,255,.4); line-height: 1.5; }

        /* ── CTA ── */
        .lp-cta {
          padding: 100px 60px;
          background: linear-gradient(135deg, #1d3528, #0d1f16);
          text-align: center;
        }
        .lp-cta-title {
          font-size: clamp(28px, 4vw, 48px); font-weight: 900;
          margin-bottom: 16px; color: #fff;
        }
        .lp-cta-sub {
          font-size: 16px; color: rgba(255,255,255,.5);
          margin-bottom: 40px; max-width: 480px; margin-left: auto; margin-right: auto;
          line-height: 1.6;
        }

        /* ── FOOTER ── */
        .lp-footer {
          padding: 32px 60px;
          background: #080f0a;
          display: flex; align-items: center; justify-content: space-between;
          flex-wrap: wrap; gap: 12px;
          border-top: .5px solid rgba(255,255,255,.05);
        }
        .lp-footer-logo { font-size: 16px; font-weight: 900; color: rgba(255,255,255,.3); letter-spacing: 2px; }
        .lp-footer-copy { font-size: 12px; color: rgba(255,255,255,.2); }

        @keyframes fadeUp  { from{opacity:0;transform:translateY(20px)} to{opacity:1;transform:translateY(0)} }
        @keyframes pulse   { 0%,100%{opacity:1;transform:scale(1)} 50%{opacity:.5;transform:scale(.8)} }
      `}</style>

      <div className="lp">

        {/* NAV */}
        <nav className="lp-nav">
          <div className="lp-nav-logo">
            <Image src="/logo.png" alt="MINIMU" width={669} height={610} priority />
          </div>
          <div className="lp-nav-links">
            <button className="lp-nav-link lp-nav-ghost" onClick={() => router.push('/login')}>
              Iniciar sesión
            </button>
            <button className="lp-nav-link lp-nav-solid" onClick={() => router.push('/registro')}>
              Registrar institución
            </button>
          </div>
        </nav>

        {/* HERO */}
        <section className="lp-hero">
          <div className="lp-hero-badge">
            <span /> Sistema Académico Institucional
          </div>
          <h1 className="lp-hero-title">
            Gestión académica<br />
            <span className="gold">inteligente</span>{' '}
            <span className="dim">para</span><br />
            instituciones modernas
          </h1>
          <p className="lp-hero-sub">
            MINIMU centraliza estudiantes, docentes, notas, actividades y comunicación
            en una sola plataforma diseñada para colegios y universidades.
          </p>
          <div className="lp-hero-btns">
            <button className="lp-btn-primary" onClick={() => router.push('/registro')}>
              Registrar mi institución →
            </button>
            <button className="lp-btn-secondary" onClick={() => router.push('/login')}>
              Iniciar sesión
            </button>
          </div>
          <div className="lp-stats">
            {[
              { val: 'Multi-rol',   label: 'Rector · Docente · Estudiante · Padre' },
              { val: '2FA',         label: 'Acceso seguro con verificación' },
              { val: 'Tiempo real', label: 'Chat y notificaciones' },
              { val: '100%',        label: 'Personalizable por institución' },
            ].map(s => (
              <div key={s.val} style={{ textAlign: 'center' }}>
                <div className="lp-stat-val">{s.val}</div>
                <div className="lp-stat-label">{s.label}</div>
              </div>
            ))}
          </div>
        </section>

        {/* FEATURES */}
        <section className="lp-features">
          <div className="lp-section-label">Funcionalidades</div>
          <div className="lp-section-title">Todo lo que tu institución<br /><span>necesita</span></div>
          <div className="lp-feat-grid">
            {[
              { ico: '🎓', title: 'Gestión de estudiantes',   desc: 'Matrícula, historial, notas por período y seguimiento académico completo.' },
              { ico: '👨‍🏫', title: 'Panel de docentes',       desc: 'Cursos, actividades, calificaciones y comunicación directa con estudiantes.' },
              { ico: '📊', title: 'Analytics en tiempo real', desc: 'Promedios, rankings, estudiantes en riesgo y distribución de desempeño.' },
              { ico: '👨‍👩‍👧', title: 'Portal de padres',        desc: 'Los padres consultan notas, actividades y calendario de sus hijos.' },
              { ico: '💬', title: 'Chat institucional',       desc: 'Mensajería directa y canales entre rector, docentes y staff.' },
              { ico: '📅', title: 'Calendario académico',     desc: 'Eventos institucionales visibles para todos los roles.' },
              { ico: '🔒', title: 'Acceso seguro con 2FA',    desc: 'Verificación en dos pasos por correo para roles críticos.' },
              { ico: '🎨', title: 'Identidad personalizada',  desc: 'Logo, colores y nombre propios para cada institución.' },
            ].map(f => (
              <div key={f.title} className="lp-feat-card">
                <div className="lp-feat-ico">{f.ico}</div>
                <div className="lp-feat-title">{f.title}</div>
                <div className="lp-feat-desc">{f.desc}</div>
              </div>
            ))}
          </div>
        </section>

        {/* ROLES */}
        <section className="lp-roles">
          <div className="lp-section-label">Roles del sistema</div>
          <div className="lp-section-title">Una plataforma,<br /><span>múltiples actores</span></div>
          <div className="lp-roles-grid">
            {[
              { ico: '🏛️', title: 'Rector',    desc: 'Gestión completa de la institución, analytics y configuración.' },
              { ico: '👨‍🏫', title: 'Docente',   desc: 'Cursos, actividades, calificaciones y chat.' },
              { ico: '🎒', title: 'Estudiante', desc: 'Notas, actividades, calendario y comunicación.' },
              { ico: '👨‍👩‍👧', title: 'Padre',     desc: 'Consulta de notas y seguimiento de sus hijos.' },
              { ico: '⚙️', title: 'Superadmin', desc: 'Aprobación de instituciones y administración global.' },
            ].map(r => (
              <div key={r.title} className="lp-role-card">
                <div className="lp-role-ico">{r.ico}</div>
                <div className="lp-role-title">{r.title}</div>
                <div className="lp-role-desc">{r.desc}</div>
              </div>
            ))}
          </div>
        </section>

        {/* CTA */}
        <section className="lp-cta">
          <div className="lp-cta-title">¿Listo para modernizar<br />tu institución?</div>
          <p className="lp-cta-sub">
            Registra tu colegio o universidad en minutos y empieza a gestionar todo desde un solo lugar.
          </p>
          <div style={{ display: 'flex', gap: 12, justifyContent: 'center', flexWrap: 'wrap' }}>
            <button className="lp-btn-primary" onClick={() => router.push('/registro')}>
              Comenzar ahora →
            </button>
            <button className="lp-btn-secondary" onClick={() => router.push('/login')}>
              Ya tengo cuenta
            </button>
          </div>
        </section>

        {/* FOOTER */}
        <footer className="lp-footer">
          <div className="lp-footer-logo">MINIMU</div>
          <div className="lp-footer-copy">© 2026 MINIMU · Sistema de Gestión Académica</div>
        </footer>

      </div>
    </>
  )
}