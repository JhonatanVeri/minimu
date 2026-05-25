'use client'

import { useEffect, useState } from 'react'
import { useRouter } from 'next/navigation'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import {
  BookOpen, ClipboardList, GraduationCap,
  ChevronRight, Bell, Calendar, Users,
} from 'lucide-react'

interface Course {
  id: string
  subject: { id: string; name: string }
  group:   { id: string; name: string }
  academic_period: { id: string; name: string; is_active: boolean }
}

function Sk({ w, h }: { w: number | string; h: number }) {
  return (
    <div style={{
      width: w, height: h, borderRadius: 8,
      background: 'rgba(15,39,68,0.08)',
      animation: 'skPulse 1.5s ease-in-out infinite',
    }} />
  )
}

export default function DocenteDashboard() {
  const { user } = useAuthStore()
  const router   = useRouter()
  const [courses,  setCourses]  = useState<Course[]>([])
  const [loading,  setLoading]  = useState(true)

  useEffect(() => {
    const load = async () => {
      try {
        const res = await apiClient.get('/academic/courses/').catch(() => ({ data: [] }))
        setCourses(res.data as Course[])
      } catch { } finally { setLoading(false) }
    }
    load()
  }, [])

  const hoy = new Intl.DateTimeFormat('es-CO', {
    weekday: 'long', day: 'numeric', month: 'long', year: 'numeric',
  }).format(new Date())
  const hoyFmt = hoy.charAt(0).toUpperCase() + hoy.slice(1)

  const activeCourses = courses.filter(c => c.academic_period?.is_active)

  const statCards = [
    {
      label: 'Cursos activos',
      value: activeCourses.length,
      sub:   'este período',
      icon:  BookOpen,
      accent:'#3b82f6',
      href:  '/d-cursos',
    },
    {
      label: 'Total cursos',
      value: courses.length,
      sub:   'asignados',
      icon:  GraduationCap,
      accent:'#8b5cf6',
      href:  '/d-cursos',
    },
    {
      label: 'Actividades',
      value: '—',
      sub:   'creadas',
      icon:  ClipboardList,
      accent:'#10b981',
      href:  '/d-actividades',
    },
    {
      label: 'Estudiantes',
      value: '—',
      sub:   'a cargo',
      icon:  Users,
      accent:'#f59e0b',
      href:  '/d-cursos',
    },
  ]

  return (
    <>
      <style>{`
        @keyframes fadeUp  { from{opacity:0;transform:translateY(14px)} to{opacity:1;transform:translateY(0)} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }

        .dd { font-family:'Plus Jakarta Sans',sans-serif; color:#0f2744; }

        .dd-header {
          display:flex; align-items:flex-start; justify-content:space-between;
          margin-bottom:28px; animation:fadeUp .35s ease both;
        }
        .dd-title { font-size:24px; font-weight:800; color:#0f2744; line-height:1.2; }
        .dd-title span { color:#3b82f6; }
        .dd-sub { font-size:12px; color:#5a7a9a; margin-top:4px; }

        .dd-bell {
          width:40px; height:40px; border-radius:11px; background:#fff;
          border:.5px solid rgba(15,39,68,.12);
          display:flex; align-items:center; justify-content:center;
          cursor:pointer; transition:border-color .2s;
        }
        .dd-bell:hover { border-color:rgba(15,39,68,.28); }

        .dd-cards {
          display:grid; grid-template-columns:repeat(4,1fr);
          gap:14px; margin-bottom:18px;
          animation:fadeUp .35s .08s ease both;
        }
        .dd-card {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(15,39,68,.07);
          padding:20px; cursor:pointer;
          transition:transform .2s, box-shadow .2s;
        }
        .dd-card:hover { transform:translateY(-2px); box-shadow:0 8px 24px rgba(15,39,68,.1); }

        .dd-card-top { display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:16px; }
        .dd-card-ico {
          width:40px; height:40px; border-radius:11px;
          display:flex; align-items:center; justify-content:center;
        }
        .dd-card-arr {
          width:28px; height:28px; border-radius:8px;
          background:rgba(15,39,68,.05);
          display:flex; align-items:center; justify-content:center;
          opacity:0; transition:opacity .2s;
        }
        .dd-card:hover .dd-card-arr { opacity:1; }
        .dd-card-val   { font-size:30px; font-weight:800; color:#0f2744; line-height:1; }
        .dd-card-label { font-size:12px; font-weight:600; color:#5a7a9a; margin-top:4px; }
        .dd-card-sub   { font-size:10px; color:#9ab0c4; margin-top:2px; }

        .dd-grid {
          display:grid; grid-template-columns:1fr 300px;
          gap:14px; animation:fadeUp .35s .12s ease both;
        }

        .dd-panel {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(15,39,68,.07);
          padding:22px 24px;
        }
        .dd-panel-title {
          font-size:13px; font-weight:700; color:#0f2744;
          margin-bottom:16px;
          display:flex; align-items:center; justify-content:space-between;
        }

        .dd-course-row {
          display:flex; align-items:center; justify-content:space-between;
          padding:12px 14px; border-radius:12px; margin-bottom:8px;
          background:#f8faff; border:.5px solid rgba(59,130,246,.1);
          cursor:pointer; transition:all .15s;
        }
        .dd-course-row:hover { background:#eff6ff; border-color:rgba(59,130,246,.25); }
        .dd-course-row:last-child { margin-bottom:0; }

        .dd-course-name  { font-size:13px; font-weight:700; color:#0f2744; }
        .dd-course-group { font-size:11px; color:#5a7a9a; margin-top:2px; }

        .dd-badge {
          font-size:10px; font-weight:700; padding:3px 10px; border-radius:20px;
          background:rgba(59,130,246,.1); color:#3b82f6;
        }

        .dd-empty {
          padding:32px 0; text-align:center;
          font-size:12px; color:#9ab0c4;
        }

        .dd-info-row {
          display:flex; align-items:center; justify-content:space-between;
          padding:10px 0; border-bottom:.5px solid rgba(15,39,68,.06);
        }
        .dd-info-row:last-child { border-bottom:none; }
        .dd-info-label { font-size:12px; color:#5a7a9a; }
        .dd-info-val   { font-size:13px; font-weight:700; color:#0f2744; }

        .dd-qa-grid { display:grid; grid-template-columns:1fr; gap:8px; }
        .dd-qa-btn {
          display:flex; align-items:center; justify-content:space-between;
          padding:11px 14px; border-radius:11px;
          font-size:12px; font-weight:600; color:#0f2744;
          border:none; background:rgba(59,130,246,.07);
          border:.5px solid rgba(59,130,246,.15);
          cursor:pointer; font-family:'Plus Jakarta Sans',sans-serif;
          transition:background .15s; text-align:left;
        }
        .dd-qa-btn:hover { background:rgba(59,130,246,.14); }
      `}</style>

      <div className="dd">

        {/* Header */}
        <div className="dd-header">
          <div>
            <div className="dd-title">
              Hola, <span>{user?.name?.split(' ')[0] ?? 'Docente'}</span> 👋
            </div>
            <div className="dd-sub">{hoyFmt}</div>
          </div>
          <div className="dd-bell">
            <Bell size={16} color="#0f2744" />
          </div>
        </div>

        {/* Stat cards */}
        <div className="dd-cards">
          {statCards.map((c) => (
            <div key={c.label} className="dd-card" onClick={() => router.push(c.href)}>
              <div className="dd-card-top">
                <div className="dd-card-ico" style={{ background: `${c.accent}18` }}>
                  <c.icon size={18} color={c.accent} strokeWidth={2} />
                </div>
                <div className="dd-card-arr">
                  <ChevronRight size={13} color="#0f2744" />
                </div>
              </div>
              {loading
                ? <Sk w={60} h={30} />
                : <div className="dd-card-val">{c.value}</div>
              }
              <div className="dd-card-label">{c.label}</div>
              <div className="dd-card-sub">{c.sub}</div>
            </div>
          ))}
        </div>

        {/* Grid inferior */}
        <div className="dd-grid">

          {/* Mis cursos activos */}
          <div className="dd-panel">
            <div className="dd-panel-title">
              Mis cursos activos
              <span style={{ fontSize:11, color:'#9ab0c4', fontWeight:500 }}>
                {activeCourses.length} curso{activeCourses.length !== 1 ? 's' : ''}
              </span>
            </div>

            {loading ? (
              <div style={{ display:'flex', flexDirection:'column', gap:10 }}>
                {[1,2,3].map(i => <Sk key={i} w="100%" h={60} />)}
              </div>
            ) : activeCourses.length === 0 ? (
              <div className="dd-empty">
                <BookOpen size={32} color="#c5d5e4" style={{ marginBottom:8 }} />
                <div>No tienes cursos activos este período</div>
              </div>
            ) : (
              activeCourses.map(c => (
                <div
                  key={c.id}
                  className="dd-course-row"
                  onClick={() => router.push('/d-cursos')}
                >
                  <div>
                    <div className="dd-course-name">{c.subject?.name}</div>
                    <div className="dd-course-group">Grupo {c.group?.name}</div>
                  </div>
                  <span className="dd-badge">{c.academic_period?.name}</span>
                </div>
              ))
            )}
          </div>

          {/* Panel derecho */}
          <div style={{ display:'flex', flexDirection:'column', gap:14 }}>

            <div className="dd-panel">
              <div className="dd-panel-title">Acciones rápidas</div>
              <div className="dd-qa-grid">
                {[
                  { label: 'Ver mis cursos',      href: '/d-cursos'         },
                  { label: 'Crear actividad',      href: '/d-actividades'    },
                  { label: 'Registrar nota',       href: '/d-calificaciones' },
                ].map(q => (
                  <button key={q.label} className="dd-qa-btn" onClick={() => router.push(q.href)}>
                    {q.label}
                    <ChevronRight size={12} color="#5a7a9a" />
                  </button>
                ))}
              </div>
            </div>

            <div className="dd-panel">
              <div className="dd-panel-title">Resumen</div>
              {[
                { label: 'Cursos activos',  val: loading ? '...' : activeCourses.length },
                { label: 'Total cursos',    val: loading ? '...' : courses.length        },
              ].map(r => (
                <div key={r.label} className="dd-info-row">
                  <span className="dd-info-label">{r.label}</span>
                  <span className="dd-info-val">{r.val}</span>
                </div>
              ))}
            </div>

          </div>
        </div>
      </div>
    </>
  )
}