'use client'

import { useEffect, useState } from 'react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { requestsService } from '@/lib/api/requests.service'
import {
  Building2, Users, FileText, CheckCircle,
  Clock, XCircle, ChevronRight, Bell, Search,
  ShieldCheck, TrendingUp, TrendingDown,
  UserCheck, AlertTriangle,
} from 'lucide-react'
import { useRouter } from 'next/navigation'
// ...

/* ─── TOKENS ─── */
const SB   = '#1d3528'
const SB2  = '#162a1f'
const PG   = '#edf0eb'
const GOLD = '#C9A84C'

/* ─── TIPOS DERIVADOS DEL SCHEMA ─── */
interface Institution {
  id:         string
  name:       string
  nit:        string
  status:     'ACTIVE' | 'SUSPENDED'
  created_at: string
}

interface User {
  id:         string
  name:       string
  email:      string
  role:       'SUPERADMIN' | 'RECTOR' | 'ADMIN' | 'DIRECTOR' | 'TEACHER' | 'STUDENT' | 'PARENT'
  is_active:  boolean
  created_at: string
}

interface Request {
  id:         string
  status:     'PENDING' | 'APPROVED' | 'REJECTED'
  created_at: string
}

interface NotificationLog {
  id:           string
  type:         'USER_CREATED' | 'CREDENTIALS_SENT' | 'GRADE_PUBLISHED'
  sent_at:      string
  success:      boolean
  recipient_id: string
}

/* ─── ESTADO ─── */
interface Stats {
  totalInstitutions:     number
  activeInstitutions:    number
  suspendedInstitutions: number
  totalUsers:            number
  activeUsers:           number
  totalRectors:          number
  totalTeachers:         number
  totalStudents:         number
  pendingRequests:       number
  approvedRequests:      number
  rejectedRequests:      number
}

const EMPTY: Stats = {
  totalInstitutions:0, activeInstitutions:0, suspendedInstitutions:0,
  totalUsers:0, activeUsers:0,
  totalRectors:0, totalTeachers:0, totalStudents:0,
  pendingRequests:0, approvedRequests:0, rejectedRequests:0,
}

/* ─── HELPERS ─── */
function Sk({ w, h }: { w: number | string; h: number }) {
  return (
    <div style={{
      width:w, height:h, borderRadius:8,
      background:'rgba(29,53,40,0.08)',
      animation:'skPulse 1.5s ease-in-out infinite',
    }} />
  )
}

function notifLabel(type: NotificationLog['type']) {
  const m: Record<string, string> = {
    USER_CREATED:     'Nuevo usuario creado en el sistema',
    CREDENTIALS_SENT: 'Credenciales enviadas por correo',
    GRADE_PUBLISHED:  'Calificaciones publicadas',
  }
  return m[type] ?? type
}

function notifDot(type: NotificationLog['type']) {
  return type === 'USER_CREATED' ? '#6ee7b7' : type === 'CREDENTIALS_SENT' ? GOLD : '#93c5fd'
}

function timeAgo(iso: string) {
  const s = Math.floor((Date.now() - new Date(iso).getTime()) / 1000)
  if (s < 60)    return 'hace un momento'
  if (s < 3600)  return `hace ${Math.floor(s / 60)} min`
  if (s < 86400) return `hace ${Math.floor(s / 3600)} h`
  return `hace ${Math.floor(s / 86400)} d`
}

/* ══════════════════════════════════════════════════════════ */
export default function SuperAdminDashboard() {
  const { user } = useAuthStore()
  const router = useRouter()
  const [stats,        setStats]        = useState<Stats>(EMPTY)
  const [recentInsts,  setRecentInsts]  = useState<Institution[]>([])
  const [recentNotifs, setRecentNotifs] = useState<NotificationLog[]>([])
  const [loading,      setLoading]      = useState(true)
  


  useEffect(() => {
    const load = async () => {
      try {
        const [instsRes, usersRes, pendingRes, approvedRes, rejectedRes] = await Promise.all([
          apiClient.get('/institutions/'),
          apiClient.get('/auth/users/'),
          requestsService.getAll('PENDING'),
          requestsService.getAll('APPROVED'),
          requestsService.getAll('REJECTED'),
        ])

        const insts    = instsRes.data   as Institution[]
        const users    = usersRes.data   as User[]
        const pending  = pendingRes      as Request[]
        const approved = approvedRes     as Request[]
        const rejected = rejectedRes     as Request[]

        setStats({
          totalInstitutions:     insts.length,
          activeInstitutions:    insts.filter(i => i.status === 'ACTIVE').length,
          suspendedInstitutions: insts.filter(i => i.status === 'SUSPENDED').length,
          totalUsers:            users.length,
          activeUsers:           users.filter(u => u.is_active).length,
          totalRectors:          users.filter(u => u.role === 'RECTOR').length,
          totalTeachers:         users.filter(u => u.role === 'TEACHER').length,
          totalStudents:         users.filter(u => u.role === 'STUDENT').length,
          pendingRequests:       pending.length,
          approvedRequests:      approved.length,
          rejectedRequests:      rejected.length,
        })

        setRecentInsts(
          [...insts]
            .sort((a, b) => new Date(b.created_at).getTime() - new Date(a.created_at).getTime())
            .slice(0, 5)
        )

        /* Actividad real: notification_log (endpoint opcional) */
        try {
          const notifRes = await apiClient.get('/notifications/?limit=5')
          setRecentNotifs((notifRes.data as NotificationLog[]).slice(0, 5))
        } catch { /* si no existe el endpoint, la sección no aparece */ }

      } catch (err) {
        console.error(err)
      } finally {
        setLoading(false)
      }
    }
    load()
  }, [])

  /* ─── derivados ─── */
  const totalReqs = stats.approvedRequests + stats.pendingRequests + stats.rejectedRequests || 1
  const hoy       = new Intl.DateTimeFormat('es-CO', {
    weekday:'long', day:'numeric', month:'long', year:'numeric',
  }).format(new Date())
  const hoyFmt = hoy.charAt(0).toUpperCase() + hoy.slice(1)

  const statCards = [
    {
      label:'Instituciones activas',
      value: stats.activeInstitutions,
      sub:`${stats.totalInstitutions} registradas · ${stats.suspendedInstitutions} suspendidas`,
      icon: Building2, accent: GOLD, up: true,
      bg:`linear-gradient(135deg,${SB2} 0%,${SB} 100%)`,
    },
    {
      label:'Solicitudes pendientes',
      value: stats.pendingRequests,
      sub:'Esperando revisión',
      icon: Clock, accent:'#fbbf24', up: stats.pendingRequests === 0,
      bg:'linear-gradient(135deg,#1d3528 0%,#2a4a36 100%)',
    },
    {
      label:'Solicitudes aprobadas',
      value: stats.approvedRequests,
      sub:`${stats.rejectedRequests} rechazadas`,
      icon: CheckCircle, accent:'#6ee7b7', up: true,
      bg:'linear-gradient(135deg,#162a1f 0%,#1d3528 100%)',
    },
    {
      label:'Usuarios totales',
      value: stats.totalUsers,
      sub:`${stats.activeUsers} activos`,
      icon: Users, accent:'#93c5fd', up: true,
      bg:'linear-gradient(135deg,#1d3528 0%,#2a4a36 100%)',
    },
  ]

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');

        @keyframes fadeUp  { from{opacity:0;transform:translateY(14px)} to{opacity:1;transform:translateY(0)} }
        @keyframes barGrowH{ from{transform:scaleX(0)} to{transform:scaleX(1)} }
        @keyframes shimmer { 0%{background-position:-200% center} 100%{background-position:200% center} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }
        @keyframes pDot    { 0%,100%{opacity:1} 50%{opacity:.3} }

        .dsh { font-family:'Plus Jakarta Sans',sans-serif; color:${SB}; }

        .dsh-header {
          display:flex; align-items:flex-start; justify-content:space-between;
          margin-bottom:28px; animation:fadeUp .35s ease both;
        }
        .dsh-title { font-size:25px; font-weight:800; color:${SB}; line-height:1.15; }
        .dsh-title span { color:${GOLD}; }
        .dsh-sub   { font-size:12px; color:#6b8070; margin-top:4px; }
        .dsh-actions { display:flex; gap:10px; align-items:center; }

        .dsh-search {
          display:flex; align-items:center; gap:8px; background:#fff;
          border:0.5px solid rgba(29,53,40,0.12); border-radius:10px;
          padding:8px 14px; font-family:'Plus Jakarta Sans',sans-serif;
          font-size:12px; color:#8aa090; cursor:pointer;
          transition:border-color .2s,box-shadow .2s;
        }
        .dsh-search:hover { border-color:rgba(29,53,40,0.25); box-shadow:0 2px 8px rgba(29,53,40,0.07); }

        .dsh-bell {
          width:38px; height:38px; border-radius:10px; background:#fff;
          border:0.5px solid rgba(29,53,40,0.12);
          display:flex; align-items:center; justify-content:center;
          cursor:pointer; position:relative; transition:border-color .2s;
        }
        .dsh-bell:hover { border-color:rgba(29,53,40,0.25); }
        .dsh-bell-dot {
          position:absolute; top:7px; right:7px; width:7px; height:7px;
          border-radius:50%; background:#ef4444; border:1.5px solid ${PG};
          animation:pDot 2s ease-in-out infinite;
        }

        .dsh-stats {
          display:grid; grid-template-columns:repeat(4,1fr);
          gap:14px; margin-bottom:18px; animation:fadeUp .35s .07s ease both;
        }
        .stat-card {
          border-radius:16px; padding:20px 22px;
          display:flex; flex-direction:column; gap:14px;
          position:relative; overflow:hidden; cursor:default;
          transition:transform .2s,box-shadow .2s;
        }
        .stat-card:hover { transform:translateY(-2px); box-shadow:0 10px 28px rgba(0,0,0,0.22); }
        .stat-card::after {
          content:''; position:absolute; top:-28px; right:-28px;
          width:90px; height:90px; border-radius:50%;
          background:rgba(255,255,255,.05); pointer-events:none;
        }
        .stat-top  { display:flex; justify-content:space-between; align-items:flex-start; }
        .stat-ico  { width:38px; height:38px; border-radius:10px; display:flex; align-items:center; justify-content:center; background:rgba(255,255,255,.1); }
        .stat-trend { display:flex; align-items:center; gap:3px; font-size:11px; font-weight:700; padding:3px 8px; border-radius:20px; background:rgba(255,255,255,.12); }
        .stat-value { font-size:32px; font-weight:800; color:#fff; line-height:1; }
        .stat-label { font-size:11px; font-weight:600; color:rgba(255,255,255,.5); text-transform:uppercase; letter-spacing:1px; }
        .stat-sub   { font-size:10px; color:rgba(255,255,255,.28); margin-top:2px; }

        .dsh-grid {
          display:grid; grid-template-columns:1fr 1fr 308px;
          gap:14px; animation:fadeUp .35s .14s ease both;
        }

        .d-card {
          background:#fff; border-radius:16px;
          border:0.5px solid rgba(29,53,40,0.08);
          padding:22px 24px; position:relative; overflow:hidden;
        }
        .d-title {
          font-size:13px; font-weight:700; color:${SB};
          margin-bottom:16px; display:flex; align-items:center; justify-content:space-between;
        }
        .d-link {
          font-size:11px; font-weight:500; color:#8aa090;
          background:none; border:none; font-family:inherit;
          cursor:pointer; display:flex; align-items:center; gap:2px; transition:color .15s;
        }
        .d-link:hover { color:${GOLD}; }

        .req-row { margin-bottom:12px; }
        .req-row:last-child { margin-bottom:0; }
        .req-hdr  { display:flex; justify-content:space-between; margin-bottom:5px; }
        .req-name { font-size:12px; font-weight:600; color:${SB}; }
        .req-val  { font-size:12px; font-weight:700; }
        .req-track { height:5px; border-radius:99px; background:rgba(29,53,40,0.08); overflow:hidden; }
        .req-fill  { height:100%; border-radius:99px; transform-origin:left; animation:barGrowH .7s cubic-bezier(.4,0,.2,1) both; }

        .rol-row { display:flex; align-items:center; gap:10px; padding:8px 0; border-bottom:0.5px solid rgba(29,53,40,0.06); }
        .rol-row:last-child { border-bottom:none; }
        .rol-dot  { width:7px; height:7px; border-radius:50%; flex-shrink:0; }
        .rol-name { font-size:12px; color:#5a7060; flex:1; }
        .rol-val  { font-size:13px; font-weight:700; color:${SB}; }
        .rol-bar-wrap { width:60px; height:4px; border-radius:99px; background:rgba(29,53,40,0.08); overflow:hidden; }
        .rol-bar-fill { height:100%; border-radius:99px; transform-origin:left; animation:barGrowH .6s ease both; }

        .inst-row { display:flex; align-items:center; gap:10px; padding:9px 0; border-bottom:0.5px solid rgba(29,53,40,0.06); }
        .inst-row:last-child { border-bottom:none; }
        .inst-av  { width:32px; height:32px; border-radius:8px; background:linear-gradient(135deg,${SB2},${SB}); display:flex; align-items:center; justify-content:center; font-size:10px; font-weight:800; color:${GOLD}; flex-shrink:0; }
        .inst-name{ font-size:12px; font-weight:700; color:${SB}; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; flex:1; min-width:0; }
        .inst-nit { font-size:9px; color:#8aa090; }
        .inst-badge { font-size:9px; font-weight:700; padding:2px 8px; border-radius:20px; text-transform:uppercase; letter-spacing:.5px; flex-shrink:0; }

        .act-item { display:flex; gap:10px; align-items:flex-start; padding:9px 0; border-bottom:0.5px solid rgba(29,53,40,0.06); }
        .act-item:last-child { border-bottom:none; }
        .act-col  { display:flex; flex-direction:column; align-items:center; padding-top:4px; }
        .act-dot  { width:7px; height:7px; border-radius:50%; flex-shrink:0; }
        .act-line { width:1px; flex:1; min-height:16px; background:rgba(29,53,40,0.08); margin-top:4px; }
        .act-txt  { font-size:12px; color:${SB}; font-weight:500; line-height:1.4; }
        .act-hora { font-size:10px; color:#8aa090; margin-top:2px; }

        .sys-panel  { margin-top:16px; background:linear-gradient(135deg,${SB2},${SB}); border-radius:12px; padding:14px 16px; }
        .sys-header { display:flex; align-items:center; gap:8px; margin-bottom:12px; }
        .sys-title  { font-size:10px; font-weight:700; color:rgba(255,255,255,.55); text-transform:uppercase; letter-spacing:1px; flex:1; }
        .gold-pill  {
          display:inline-flex; align-items:center; gap:5px; font-size:9px; font-weight:700;
          padding:3px 9px; border-radius:20px; color:#92640a;
          background-image:linear-gradient(90deg,rgba(201,168,76,.12),rgba(201,168,76,.3),rgba(201,168,76,.12));
          background-size:200% auto; animation:shimmer 3.5s linear infinite;
          border:1px solid rgba(201,168,76,.25);
        }
        .sys-row { display:flex; align-items:center; justify-content:space-between; margin-bottom:7px; }
        .sys-row:last-child { margin-bottom:0; }
        .sys-lbl { font-size:11px; color:rgba(255,255,255,.38); }
        .sys-val { font-size:10px; font-weight:600; display:flex; align-items:center; gap:5px; }
        .sys-dot { width:6px; height:6px; border-radius:50%; }

        .dsh-bottom {
          display:grid; grid-template-columns:1fr 1fr; gap:14px;
          margin-top:14px; grid-column:1/3; animation:fadeUp .35s .2s ease both;
        }

        .donut-wrap   { display:flex; align-items:center; gap:20px; margin-bottom:18px; }
        .donut-legend { display:flex; flex-direction:column; gap:10px; flex:1; }
        .donut-leg    { display:flex; align-items:center; gap:8px; }
        .donut-dot    { width:8px; height:8px; border-radius:50%; flex-shrink:0; }
        .donut-lbl    { font-size:11px; color:#5a7060; flex:1; }
        .donut-val    { font-size:12px; font-weight:700; color:${SB}; }

        .qa-grid { display:grid; grid-template-columns:1fr 1fr; gap:10px; }
        .qa-btn  { display:flex; align-items:center; justify-content:space-between; padding:10px 14px; border-radius:10px; text-decoration:none; font-size:12px; font-weight:600; color:${SB}; transition:background .15s,transform .15s; }
        .qa-btn:hover { transform:translateY(-1px); }
      `}</style>

      <div className="dsh">

        {/* HEADER */}
        <div className="dsh-header">
          <div>
            <div className="dsh-title">
              Bienvenido, <span>{user?.name?.split(' ')[0] ?? 'Admin'}</span>
            </div>
            <div className="dsh-sub">{hoyFmt} · Panel de administración global MINIMU</div>
          </div>
          <div className="dsh-actions">
            <button className="dsh-search">
              <Search size={13} color="#8aa090" />
              Buscar…
            </button>
            <div className="dsh-bell">
              <Bell size={15} color={SB} />
              {stats.pendingRequests > 0 && <div className="dsh-bell-dot" />}
            </div>
          </div>
        </div>

        {/* STAT CARDS */}
        <div className="dsh-stats">
          {statCards.map((s, i) => (
            <div
              key={s.label}
              className="stat-card"
              style={{ background: s.bg, animationDelay: `${0.08 + i * 0.06}s` }}
            >
              <div className="stat-top">
                <div className="stat-ico">
                  <s.icon size={17} color={s.accent} strokeWidth={2} />
                </div>
                <div className="stat-trend" style={{ color: s.up ? '#6ee7b7' : '#fca5a5' }}>
                  {s.up ? <TrendingUp size={10} /> : <TrendingDown size={10} />}
                  {s.up ? 'OK' : 'Revisar'}
                </div>
              </div>
              <div>
                {loading
                  ? <Sk w={60} h={34} />
                  : <div className="stat-value">{s.value}</div>
                }
                <div className="stat-label" style={{ marginTop: 6 }}>{s.label}</div>
                <div className="stat-sub">{s.sub}</div>
              </div>
            </div>
          ))}
        </div>

        {/* MAIN GRID */}
        <div className="dsh-grid">

          {/* COL 1 — Solicitudes + Usuarios por rol */}
          <div style={{ display:'flex', flexDirection:'column', gap:14 }}>

            <div className="d-card">
              <div className="d-title">
                Solicitudes de acceso
                <button className="d-link" onClick={() => window.location.href = '/sa-solicitudes'}>
                  Ver todas <ChevronRight size={11} />
                </button>
              </div>
              {loading ? (
                <div style={{ display:'flex', flexDirection:'column', gap:10 }}>
                  <Sk w="100%" h={14} /><Sk w="100%" h={14} /><Sk w="100%" h={14} />
                </div>
              ) : [
                { label:'Aprobadas',  val: stats.approvedRequests, color:'#6ee7b7' },
                { label:'Pendientes', val: stats.pendingRequests,  color:'#fbbf24' },
                { label:'Rechazadas', val: stats.rejectedRequests, color:'#fca5a5' },
              ].map(row => (
                <div key={row.label} className="req-row">
                  <div className="req-hdr">
                    <div className="req-name">{row.label}</div>
                    <div className="req-val" style={{ color: row.color }}>{row.val}</div>
                  </div>
                  <div className="req-track">
                    <div
                      className="req-fill"
                      style={{
                        width:`${(row.val / totalReqs) * 100}%`,
                        background:`linear-gradient(90deg,${SB2},${row.color})`,
                      }}
                    />
                  </div>
                </div>
              ))}
            </div>

            {/* Usuarios por rol — /users/ */}
            <div className="d-card" style={{ flex:1 }}>
              <div className="d-title">
                Usuarios por rol
                <button className="d-link" onClick={() => window.location.href = '/sa-usuarios'}>
                  Ver todos <ChevronRight size={11} />
                </button>
              </div>
              {loading ? (
                <div style={{ display:'flex', flexDirection:'column', gap:10 }}>
                  {[1,2,3,4].map(k => <Sk key={k} w="100%" h={18} />)}
                </div>
              ) : [
                { rol:'Rectores',    val: stats.totalRectors,  color: GOLD      },
                { rol:'Docentes',    val: stats.totalTeachers, color:'#6ee7b7'  },
                { rol:'Estudiantes', val: stats.totalStudents, color:'#93c5fd'  },
                {
                  rol:'Otros',
                  val: stats.totalUsers - stats.totalRectors - stats.totalTeachers - stats.totalStudents,
                  color:'#d1d5db',
                },
              ].map(r => (
                <div key={r.rol} className="rol-row">
                  <div className="rol-dot" style={{ background: r.color }} />
                  <div className="rol-name">{r.rol}</div>
                  <div className="rol-bar-wrap">
                    <div
                      className="rol-bar-fill"
                      style={{
                        width:`${stats.totalUsers > 0 ? (r.val / stats.totalUsers) * 100 : 0}%`,
                        background: r.color,
                      }}
                    />
                  </div>
                  <div className="rol-val">{r.val}</div>
                </div>
              ))}
            </div>
          </div>

          {/* COL 2 — Instituciones */}
          <div className="d-card">
            <div className="d-title">
              Instituciones
              <button className="d-link" onClick={() => window.location.href = '/sa-instituciones'}>
                Ver todas <ChevronRight size={11} />
              </button>
            </div>

            {/* Donut — solo ACTIVE / SUSPENDED (campos reales del schema) */}
            <div className="donut-wrap">
              <svg width={100} height={100} viewBox="0 0 100 100" style={{ flexShrink:0 }}>
                {loading ? (
                  <circle cx="50" cy="50" r="36" fill="none" stroke="rgba(29,53,40,0.08)" strokeWidth="12" />
                ) : (() => {
                  const tot  = stats.totalInstitutions || 1
                  const segs = [
                    { pct: stats.activeInstitutions    / tot, color: SB   },
                    { pct: stats.suspendedInstitutions / tot, color: GOLD  },
                  ]
                  const r = 36, circ = 2 * Math.PI * r
                  let off = 0
                  return segs.map((seg, idx) => {
                    const dash = seg.pct * circ
                    const el = (
                      <circle
                        key={idx} cx="50" cy="50" r={r}
                        fill="none" stroke={seg.color} strokeWidth="12"
                        strokeDasharray={`${dash} ${circ - dash}`}
                        strokeDashoffset={-off}
                        transform="rotate(-90 50 50)"
                      />
                    )
                    off += dash
                    return el
                  })
                })()}
                <text x="50" y="46" textAnchor="middle"
                  style={{ fontSize:14, fontWeight:800, fill:SB, fontFamily:"'Plus Jakarta Sans',sans-serif" }}>
                  {loading ? '–' : stats.totalInstitutions}
                </text>
                <text x="50" y="57" textAnchor="middle"
                  style={{ fontSize:8, fill:'#8aa090', fontFamily:"'Plus Jakarta Sans',sans-serif" }}>
                  total
                </text>
              </svg>
              <div className="donut-legend">
                {[
                  { color: SB,   label:'Activas',      val: loading ? '–' : stats.activeInstitutions    },
                  { color: GOLD, label:'Suspendidas',   val: loading ? '–' : stats.suspendedInstitutions },
                  { color:'#fbbf24', label:'Pendientes (sol.)', val: loading ? '–' : stats.pendingRequests },
                ].map(d => (
                  <div key={d.label} className="donut-leg">
                    <div className="donut-dot" style={{ background: d.color }} />
                    <div className="donut-lbl">{d.label}</div>
                    <div className="donut-val">{d.val}</div>
                  </div>
                ))}
              </div>
            </div>

            {/* Últimas instituciones registradas */}
            <div className="d-title" style={{ marginBottom:12 }}>Últimas registradas</div>
            {loading ? (
              <div style={{ display:'flex', flexDirection:'column', gap:10 }}>
                {[1,2,3].map(k => <Sk key={k} w="100%" h={36} />)}
              </div>
            ) : recentInsts.length === 0 ? (
              <div style={{ fontSize:12, color:'#8aa090', textAlign:'center', padding:'16px 0' }}>
                Sin instituciones registradas aún
              </div>
            ) : recentInsts.map(inst => (
              <div key={inst.id} className="inst-row">
                <div className="inst-av">{inst.name.slice(0,2).toUpperCase()}</div>
                <div style={{ flex:1, minWidth:0 }}>
                  <div className="inst-name">{inst.name}</div>
                  <div className="inst-nit">NIT {inst.nit}</div>
                </div>
                <div
                  className="inst-badge"
                  style={{
                    background: inst.status === 'ACTIVE' ? 'rgba(110,231,183,0.12)' : 'rgba(251,191,36,0.12)',
                    color:      inst.status === 'ACTIVE' ? '#059669' : '#d97706',
                  }}
                >
                  {inst.status === 'ACTIVE' ? 'Activa' : 'Suspendida'}
                </div>
              </div>
            ))}
          </div>

          {/* COL 3 — Actividad (notification_log si existe) + Sistema */}
          <div className="d-card" style={{ gridRow:'1/3' }}>
            <div className="d-title">
              {recentNotifs.length > 0 ? 'Actividad reciente' : 'Estado del sistema'}
            </div>

            {recentNotifs.length > 0 && recentNotifs.map((n, i) => (
              <div key={n.id} className="act-item">
                <div className="act-col">
                  <div className="act-dot" style={{ background: notifDot(n.type) }} />
                  {i < recentNotifs.length - 1 && <div className="act-line" />}
                </div>
                <div>
                  <div className="act-txt">{notifLabel(n.type)}</div>
                  <div className="act-hora">{timeAgo(n.sent_at)}</div>
                </div>
              </div>
            ))}

            <div className="sys-panel">
              <div className="sys-header">
                <ShieldCheck size={13} color={GOLD} />
                <div className="sys-title">Sistema</div>
                <div className="gold-pill">
                  <div style={{ width:5, height:5, borderRadius:'50%', background:'#6ee7b7', animation:'pDot 1.5s ease-in-out infinite' }} />
                  Operativo
                </div>
              </div>
              {[
                { label:'API Backend',       color:'#4ade80', val:'OK'         },
                { label:'Base de datos',     color:'#4ade80', val:'Conectada'  },
                { label:'Autenticación JWT', color:'#4ade80', val:'Activa'     },
                { label:'Entorno',           color:  GOLD,    val:'Producción' },
              ].map(srv => (
                <div key={srv.label} className="sys-row">
                  <div className="sys-lbl">{srv.label}</div>
                  <div className="sys-val" style={{ color: srv.color }}>
                    <div className="sys-dot" style={{ background: srv.color }} />
                    {srv.val}
                  </div>
                </div>
              ))}
            </div>

            {/* Mini KPIs derivados de la BD */}
            <div style={{ marginTop:16, display:'flex', flexDirection:'column', gap:8 }}>
              {[
                { label:'Rectores',     val: stats.totalRectors,          icon: UserCheck,     color: GOLD      },
                { label:'Docentes',     val: stats.totalTeachers,         icon: Users,         color:'#6ee7b7'  },
                { label:'Estudiantes',  val: stats.totalStudents,         icon: Users,         color:'#93c5fd'  },
                { label:'Suspendidas',  val: stats.suspendedInstitutions, icon: AlertTriangle, color:'#fbbf24'  },
              ].map(item => (
                <div key={item.label} style={{
                  display:'flex', alignItems:'center', gap:10,
                  padding:'8px 10px', borderRadius:10,
                  background:`${item.color}0d`,
                  border:`0.5px solid ${item.color}22`,
                }}>
                  <div style={{
                    width:28, height:28, borderRadius:7, flexShrink:0,
                    background:`${item.color}18`,
                    display:'flex', alignItems:'center', justifyContent:'center',
                  }}>
                    <item.icon size={13} color={item.color} strokeWidth={2} />
                  </div>
                  <div style={{ flex:1, fontSize:11, color:'#5a7060' }}>{item.label}</div>
                  {loading
                    ? <Sk w={28} h={18} />
                    : <div style={{ fontSize:14, fontWeight:800, color:SB }}>{item.val}</div>
                  }
                </div>
              ))}
            </div>
          </div>

          {/* BOTTOM */}
          <div className="dsh-bottom">

            {/* Resumen global — 3 métricas clave */}
            <div className="d-card" style={{ display:'flex', alignItems:'center' }}>
              {[
                { label:'Total instituciones', val: stats.totalInstitutions, icon: Building2, color: GOLD      },
                { label:'Usuarios activos',    val: stats.activeUsers,       icon: UserCheck, color:'#6ee7b7'  },
                { label:'Total solicitudes',   val: totalReqs - 1,           icon: FileText,  color:'#93c5fd'  },
              ].map((item, i) => (
                <div key={item.label} style={{
                  flex:1, display:'flex', flexDirection:'column', gap:8,
                  padding:'0 20px',
                  borderRight: i < 2 ? '0.5px solid rgba(29,53,40,0.08)' : 'none',
                }}>
                  <div style={{
                    width:32, height:32, borderRadius:9,
                    background:`${item.color}18`,
                    display:'flex', alignItems:'center', justifyContent:'center',
                  }}>
                    <item.icon size={14} color={item.color} strokeWidth={2} />
                  </div>
                  {loading
                    ? <Sk w={44} h={26} />
                    : <div style={{ fontSize:24, fontWeight:800, color:SB, lineHeight:1 }}>{item.val}</div>
                  }
                  <div style={{ fontSize:11, color:'#6b8070', fontWeight:500 }}>{item.label}</div>
                </div>
              ))}
            </div>

            {/* Accesos rápidos */}
            <div className="d-card">
              <div className="d-title">Accesos rápidos</div>
              <div className="qa-grid">
                {[
                  { label:'Nueva institución',  href:'/sa-instituciones/new', color: SB      },
                  { label:'Ver solicitudes',    href:'/sa-solicitudes',        color: GOLD     },
                  { label:'Gestionar usuarios', href:'/sa-usuarios',           color:'#6ee7b7' },
                  { label:'Configuración',      href:'/sa-config',             color:'#93c5fd' },
                ].map(q => (
                  <a
                    key={q.label}
                    href={q.href}
                    className="qa-btn"
                    style={{ background:`${q.color}0e`, border:`0.5px solid ${q.color}28` }}
                    onMouseEnter={e => { (e.currentTarget as HTMLElement).style.background = `${q.color}1c` }}
                    onMouseLeave={e => { (e.currentTarget as HTMLElement).style.background = `${q.color}0e` }}
                  >
                    {q.label}
                    <ChevronRight size={12} color="#8aa090" />
                  </a>
                ))}
              </div>
            </div>

          </div>
        </div>
      </div>
    </>
  )
}