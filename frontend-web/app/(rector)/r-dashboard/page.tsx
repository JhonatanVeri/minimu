'use client'

import { useEffect, useState } from 'react'
import { useRouter } from 'next/navigation'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import {
  GraduationCap, Users, BookOpen, ClipboardList,
  ChevronRight, Calendar, Bell, Award, AlertCircle,
} from 'lucide-react'

interface Stats {
  totalStudents: number
  totalTeachers: number
  totalSubjects: number
  totalGroups:   number
  totalPeriods:  number
  activePeriod:  string
}

const EMPTY: Stats = {
  totalStudents: 0, totalTeachers: 0,
  totalSubjects: 0, totalGroups: 0,
  totalPeriods: 0,  activePeriod: '—',
}

function Sk({ w, h }: { w: number | string; h: number }) {
  return (
    <div style={{
      width: w, height: h, borderRadius: 8,
      background: 'rgba(29,53,40,0.08)',
      animation: 'skPulse 1.5s ease-in-out infinite',
    }} />
  )
}

export default function RectorDashboard() {
  const { user, institution } = useAuthStore()
  const router  = useRouter()
  const [stats,   setStats]   = useState<Stats>(EMPTY)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    const load = async () => {
      try {
        const instId = institution?.id
        if (!instId) { setLoading(false); return }
        const [studentsRes, teachersRes, subjectsRes, groupsRes, periodsRes] = await Promise.all([
          apiClient.get(`/students/?institution_id=${instId}`).catch(() => ({ data: [] })),
          apiClient.get(`/institutions/staff/?institution_id=${instId}`).catch(() => ({ data: [] })),
          apiClient.get(`/academic/subjects/?institution_id=${instId}`).catch(() => ({ data: [] })),
          apiClient.get(`/academic/groups/?institution_id=${instId}`).catch(() => ({ data: [] })),
          apiClient.get(`/academic/periods/?institution_id=${instId}`).catch(() => ({ data: [] })),
        ])
        const periods = periodsRes.data as { name: string; is_active?: boolean }[]
        const active  = periods.find(p => p.is_active)
        setStats({
          totalStudents: (studentsRes.data as unknown[]).length,
          totalTeachers: (teachersRes.data as unknown[]).length,
          totalSubjects: (subjectsRes.data as unknown[]).length,
          totalGroups:   (groupsRes.data as unknown[]).length,
          totalPeriods:  periods.length,
          activePeriod:  active?.name ?? (periods[0]?.name ?? '—'),
        })
      } catch (e) {
        console.error(e)
      } finally {
        setLoading(false)
      }
    }
    load()
  }, [institution?.id])

  const hoy = new Intl.DateTimeFormat('es-CO', {
    weekday: 'long', day: 'numeric', month: 'long', year: 'numeric',
  }).format(new Date())
  const hoyFmt = hoy.charAt(0).toUpperCase() + hoy.slice(1)

  const statCards = [
    { label: 'Estudiantes', value: stats.totalStudents, sub: 'matriculados', icon: GraduationCap, accent: '#C9A84C', href: '/r-estudiantes' },
    { label: 'Docentes',    value: stats.totalTeachers, sub: 'activos',      icon: Users,         accent: '#6ee7b7', href: '/r-docentes'    },
    { label: 'Materias',    value: stats.totalSubjects, sub: 'registradas',  icon: BookOpen,      accent: '#93c5fd', href: '/r-academico'   },
    { label: 'Grupos',      value: stats.totalGroups,   sub: 'activos',      icon: ClipboardList, accent: '#f9a8d4', href: '/r-academico'   },
  ]

  const quickActions = [
    { label: 'Matricular estudiante', href: '/r-estudiantes', color: '#C9A84C' },
    { label: 'Registrar docente',     href: '/r-docentes',    color: '#6ee7b7' },
    { label: 'Gestionar materias',    href: '/r-academico',   color: '#93c5fd' },
    { label: 'Ver calificaciones',    href: '/r-notas',       color: '#f9a8d4' },
  ]

  return (
    <>
      <style>{`
        @keyframes fadeUp  { from{opacity:0;transform:translateY(14px)} to{opacity:1;transform:translateY(0)} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }

        .rd { font-family:'Plus Jakarta Sans',sans-serif; color:#1d3528; }

        .rd-header { display:flex; align-items:flex-start; justify-content:space-between; margin-bottom:28px; animation:fadeUp .35s ease both; }
        .rd-title  { font-size:24px; font-weight:800; color:#1d3528; line-height:1.2; }
        .rd-title span { color:#C9A84C; }
        .rd-sub    { font-size:12px; color:#6b8070; margin-top:4px; }

        .rd-bell { width:40px; height:40px; border-radius:11px; background:#fff; border:.5px solid rgba(29,53,40,.12); display:flex; align-items:center; justify-content:center; cursor:pointer; }

        .rd-period { background:linear-gradient(135deg,#1d3528,#2a4a36); border-radius:16px; padding:18px 24px; display:flex; align-items:center; justify-content:space-between; margin-bottom:18px; animation:fadeUp .35s .05s ease both; }
        .rd-period-left { display:flex; align-items:center; gap:14px; }
        .rd-period-ico  { width:42px; height:42px; border-radius:11px; background:rgba(201,168,76,.18); display:flex; align-items:center; justify-content:center; }
        .rd-period-label{ font-size:11px; color:rgba(255,255,255,.5); font-weight:600; text-transform:uppercase; letter-spacing:1px; }
        .rd-period-name { font-size:16px; font-weight:800; color:#fff; margin-top:2px; }
        .rd-period-badge{ font-size:10px; font-weight:700; padding:4px 12px; border-radius:20px; background:rgba(110,231,183,.15); color:#6ee7b7; border:.5px solid rgba(110,231,183,.3); }

        .rd-cards { display:grid; grid-template-columns:repeat(4,1fr); gap:14px; margin-bottom:18px; animation:fadeUp .35s .1s ease both; }
        .rd-card  { background:#fff; border-radius:16px; border:.5px solid rgba(29,53,40,.07); padding:20px; cursor:pointer; transition:transform .2s,box-shadow .2s; }
        .rd-card:hover { transform:translateY(-2px); box-shadow:0 8px 24px rgba(29,53,40,.1); }
        .rd-card-top { display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:16px; }
        .rd-card-ico { width:40px; height:40px; border-radius:11px; display:flex; align-items:center; justify-content:center; }
        .rd-card-arr { width:28px; height:28px; border-radius:8px; background:rgba(29,53,40,.05); display:flex; align-items:center; justify-content:center; opacity:0; transition:opacity .2s; }
        .rd-card:hover .rd-card-arr { opacity:1; }
        .rd-card-val   { font-size:30px; font-weight:800; color:#1d3528; line-height:1; }
        .rd-card-label { font-size:12px; font-weight:600; color:#6b8070; margin-top:4px; }
        .rd-card-sub   { font-size:10px; color:#9aab9f; margin-top:2px; }

        .rd-grid { display:grid; grid-template-columns:1fr 320px; gap:14px; animation:fadeUp .35s .15s ease both; }

        .rd-panel { background:#fff; border-radius:16px; border:.5px solid rgba(29,53,40,.07); padding:22px 24px; }
        .rd-panel-title { font-size:13px; font-weight:700; color:#1d3528; margin-bottom:16px; display:flex; align-items:center; justify-content:space-between; }

        .rd-qa-grid { display:grid; grid-template-columns:1fr 1fr; gap:10px; }
        .rd-qa-btn  { display:flex; align-items:center; justify-content:space-between; padding:12px 14px; border-radius:11px; font-size:12px; font-weight:600; color:#1d3528; border:none; background:none; cursor:pointer; font-family:'Plus Jakarta Sans',sans-serif; transition:background .15s,transform .15s; text-align:left; }
        .rd-qa-btn:hover { transform:translateY(-1px); }

        .rd-info-row { display:flex; align-items:center; justify-content:space-between; padding:10px 0; border-bottom:.5px solid rgba(29,53,40,.06); }
        .rd-info-row:last-child { border-bottom:none; }
        .rd-info-label { font-size:12px; color:#6b8070; }
        .rd-info-val   { font-size:13px; font-weight:700; color:#1d3528; }

        .rd-empty { padding:32px 0; text-align:center; font-size:12px; color:#9aab9f; }
      `}</style>

      <div className="rd">

        <div className="rd-header">
          <div>
            <div className="rd-title">Hola, <span>{user?.name?.split(' ')[0] ?? 'Rector'}</span> 👋</div>
            <div className="rd-sub">{hoyFmt}</div>
          </div>
          <div className="rd-bell"><Bell size={16} color="#1d3528" /></div>
        </div>

        <div className="rd-period">
          <div className="rd-period-left">
            <div className="rd-period-ico"><Calendar size={18} color="#C9A84C" /></div>
            <div>
              <div className="rd-period-label">Período académico activo</div>
              <div className="rd-period-name">{loading ? '...' : stats.activePeriod}</div>
            </div>
          </div>
          <div className="rd-period-badge">● EN CURSO</div>
        </div>

        <div className="rd-cards">
          {statCards.map((c) => (
            <div key={c.label} className="rd-card" onClick={() => router.push(c.href)}>
              <div className="rd-card-top">
                <div className="rd-card-ico" style={{ background: `${c.accent}18` }}>
                  <c.icon size={18} color={c.accent} strokeWidth={2} />
                </div>
                <div className="rd-card-arr"><ChevronRight size={13} color="#1d3528" /></div>
              </div>
              {loading ? <Sk w={60} h={30} /> : <div className="rd-card-val">{c.value}</div>}
              <div className="rd-card-label">{c.label}</div>
              <div className="rd-card-sub">{c.sub}</div>
            </div>
          ))}
        </div>

        <div className="rd-grid">
          <div className="rd-panel">
            <div className="rd-panel-title">Acciones rápidas</div>
            <div className="rd-qa-grid">
              {quickActions.map(q => (
                <button
                  key={q.label}
                  className="rd-qa-btn"
                  onClick={() => router.push(q.href)}
                  style={{ background: `${q.color}12`, border: `.5px solid ${q.color}28` }}
                  onMouseEnter={e => { (e.currentTarget as HTMLElement).style.background = `${q.color}22` }}
                  onMouseLeave={e => { (e.currentTarget as HTMLElement).style.background = `${q.color}12` }}
                >
                  {q.label}
                  <ChevronRight size={12} color="#8aa090" />
                </button>
              ))}
            </div>

            <div style={{ marginTop: 24 }}>
              <div className="rd-panel-title" style={{ marginBottom: 8 }}>Resumen institucional</div>
              {[
                { label: 'Período activo', val: loading ? '...' : stats.activePeriod },
                { label: 'Total períodos', val: loading ? '...' : stats.totalPeriods  },
                { label: 'Grupos activos', val: loading ? '...' : stats.totalGroups   },
                { label: 'Materias',       val: loading ? '...' : stats.totalSubjects },
              ].map(r => (
                <div key={r.label} className="rd-info-row">
                  <span className="rd-info-label">{r.label}</span>
                  <span className="rd-info-val">{r.val}</span>
                </div>
              ))}
            </div>
          </div>

          <div style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
            <div className="rd-panel">
              <div className="rd-panel-title">Estado del sistema</div>
              {[
                { label: 'API',           val: 'Operativo', color: '#4ade80' },
                { label: 'Base de datos', val: 'Conectada', color: '#4ade80' },
                { label: 'JWT',           val: 'Activo',    color: '#4ade80' },
              ].map(s => (
                <div key={s.label} className="rd-info-row">
                  <span className="rd-info-label">{s.label}</span>
                  <span style={{ display:'flex', alignItems:'center', gap:6, fontSize:12, fontWeight:700, color:s.color }}>
                    <span style={{ width:6, height:6, borderRadius:'50%', background:s.color, display:'inline-block' }} />
                    {s.val}
                  </span>
                </div>
              ))}
            </div>

            <div className="rd-panel">
              <div className="rd-panel-title">
                Avisos
                <Award size={14} color="#C9A84C" />
              </div>
              <div className="rd-empty">
                <AlertCircle size={28} color="#d1d9d4" style={{ marginBottom: 8 }} />
                <div>Sin avisos pendientes</div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </>
  )
}