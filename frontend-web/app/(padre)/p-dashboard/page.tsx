'use client'

import { useEffect, useState } from 'react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { usePadre } from '../padre-context'
import {
  GraduationCap, BookOpen, ClipboardList,
  Calendar, ChevronRight, TrendingUp, AlertCircle,
} from 'lucide-react'

interface GradeRecord {
  id:              string
  course:          { subject: { name: string } }
  academic_period: { name: string }
  score:           number
}

interface StudentInfo {
  user:            { name: string; email: string }
  grade_name:      string
  group_name:      string
  document_number: string
  enrolled_at:     string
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

export default function PadreDashboard() {
  const { institution } = useAuthStore()
  const { activeChild, loading: childLoading } = usePadre()
  const [studentInfo, setStudentInfo] = useState<StudentInfo | null>(null)
  const [grades,      setGrades]      = useState<GradeRecord[]>([])
  const [loading,     setLoading]     = useState(false)

  const primary   = institution?.primary_color   ?? '#1d3528'
  const secondary = institution?.secondary_color ?? '#C9A84C'

  useEffect(() => {
    if (!activeChild?.id || !institution?.id) return
    const load = async () => {
      setLoading(true)
      try {
        const [studRes, gradesRes] = await Promise.all([
          apiClient.get(`/students/${activeChild.id}/`).catch(() => ({ data: null })),
          apiClient.get(`/grades/?student_id=${activeChild.id}&institution_id=${institution.id}`).catch(() => ({ data: [] })),
        ])
        setStudentInfo(studRes.data as StudentInfo)
        const grList = Array.isArray(gradesRes.data)
          ? gradesRes.data
          : (gradesRes.data as { value: GradeRecord[] }).value ?? []
        setGrades(grList)
      } catch { } finally { setLoading(false) }
    }
    load()
  }, [activeChild?.id, institution?.id])

  const avg = grades.length > 0
    ? (grades.reduce((a, g) => a + g.score, 0) / grades.length).toFixed(1)
    : '—'

  const getScoreColor = (score: number) => {
    if (score >= 4.5) return '#22c55e'
    if (score >= 3.5) return '#3b82f6'
    if (score >= 3.0) return '#f59e0b'
    return '#ef4444'
  }

  const hoy = new Intl.DateTimeFormat('es-CO', {
    weekday: 'long', day: 'numeric', month: 'long',
  }).format(new Date())

  if (childLoading) {
    return (
      <div style={{ padding: 40, fontFamily: "'Plus Jakarta Sans', sans-serif" }}>
        <Sk w="100%" h={32} />
      </div>
    )
  }

  if (!activeChild) {
    return (
      <div style={{
        fontFamily: "'Plus Jakarta Sans', sans-serif",
        display: 'flex', flexDirection: 'column',
        alignItems: 'center', justifyContent: 'center',
        minHeight: '60vh', gap: 12, color: '#9aab9f',
      }}>
        <AlertCircle size={48} color="#d1d9d4" />
        <div style={{ fontSize: 16, fontWeight: 700, color: '#1d3528' }}>Sin hijos vinculados</div>
        <div style={{ fontSize: 13 }}>Contacta al rector para que vincule a tus hijos</div>
      </div>
    )
  }

  return (
    <>
      <style>{`
        @keyframes fadeUp  { from{opacity:0;transform:translateY(14px)} to{opacity:1;transform:translateY(0)} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }

        .pd-dash { font-family:'Plus Jakarta Sans',sans-serif; color:#1d3528; }

        .pd-dash-header { margin-bottom:28px; animation:fadeUp .3s ease both; }
        .pd-dash-title  { font-size:22px; font-weight:800; color:#1d3528; }
        .pd-dash-title span { color:${secondary}; }
        .pd-dash-sub    { font-size:12px; color:#6b8070; margin-top:3px; }

        .pd-dash-cards {
          display:grid; grid-template-columns:repeat(4,1fr);
          gap:14px; margin-bottom:20px;
          animation:fadeUp .3s .05s ease both;
        }
        .pd-dash-card {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(29,53,40,.07);
          padding:18px 20px;
        }
        .pd-dash-card-ico {
          width:38px; height:38px; border-radius:10px;
          display:flex; align-items:center; justify-content:center;
          margin-bottom:14px;
        }
        .pd-dash-card-val   { font-size:24px; font-weight:800; color:#1d3528; line-height:1; }
        .pd-dash-card-label { font-size:11px; color:#6b8070; margin-top:4px; font-weight:600; }

        .pd-dash-grid {
          display:grid; grid-template-columns:1fr 1fr;
          gap:14px; animation:fadeUp .3s .1s ease both;
        }

        .pd-dash-panel {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(29,53,40,.07);
          padding:20px 22px;
        }
        .pd-dash-panel-title {
          font-size:13px; font-weight:800; color:#1d3528;
          margin-bottom:14px;
          display:flex; align-items:center; justify-content:space-between;
        }

        .pd-dash-grade-row {
          display:flex; align-items:center; justify-content:space-between;
          padding:9px 0; border-bottom:.5px solid rgba(29,53,40,.05);
        }
        .pd-dash-grade-row:last-child { border-bottom:none; }
        .pd-dash-grade-name   { font-size:13px; font-weight:600; color:#1d3528; }
        .pd-dash-grade-period { font-size:10px; color:#9aab9f; margin-top:2px; }
        .pd-dash-score {
          padding:4px 12px; border-radius:20px;
          font-size:13px; font-weight:800;
        }

        .pd-dash-info-row {
          display:flex; align-items:center; justify-content:space-between;
          padding:9px 0; border-bottom:.5px solid rgba(29,53,40,.05);
        }
        .pd-dash-info-row:last-child { border-bottom:none; }
        .pd-dash-info-label { font-size:12px; color:#6b8070; }
        .pd-dash-info-val   { font-size:13px; font-weight:700; color:#1d3528; }

        .pd-dash-empty {
          padding:24px 0; text-align:center;
          font-size:12px; color:#9aab9f;
          display:flex; flex-direction:column; align-items:center; gap:8px;
        }

        .pd-dash-child-banner {
          background:linear-gradient(135deg,${primary},${primary}dd);
          border-radius:16px; padding:18px 24px;
          display:flex; align-items:center; gap:16px;
          margin-bottom:20px;
          animation:fadeUp .3s .02s ease both;
        }
        .pd-dash-child-av {
          width:52px; height:52px; border-radius:50%;
          background:rgba(255,255,255,.15);
          border:2px solid rgba(255,255,255,.3);
          display:flex; align-items:center; justify-content:center;
          font-size:20px; font-weight:800; color:#fff; flex-shrink:0;
        }
        .pd-dash-child-name   { font-size:18px; font-weight:800; color:#fff; }
        .pd-dash-child-detail { font-size:12px; color:rgba(255,255,255,.6); margin-top:3px; }
      `}</style>

      <div className="pd-dash">
        <div className="pd-dash-header">
          <div className="pd-dash-title">
            Hola 👋 — información de <span>{activeChild.name.split(' ')[0]}</span>
          </div>
          <div className="pd-dash-sub">{hoy.charAt(0).toUpperCase() + hoy.slice(1)}</div>
        </div>

        {/* Banner del hijo activo */}
        <div className="pd-dash-child-banner">
          <div className="pd-dash-child-av">{activeChild.name[0]}</div>
          <div>
            <div className="pd-dash-child-name">{activeChild.name}</div>
            <div className="pd-dash-child-detail">
              {activeChild.grade ?? 'Sin grado'}
              {activeChild.group ? ` · Grupo ${activeChild.group}` : ''}
            </div>
          </div>
        </div>

        {/* Cards */}
        <div className="pd-dash-cards">
          {[
            {
              label: 'Promedio general',
              val: loading ? '...' : avg,
              icon: TrendingUp,
              color: secondary,
            },
            {
              label: 'Notas registradas',
              val: loading ? '...' : grades.length,
              icon: GraduationCap,
              color: '#3b82f6',
            },
            {
              label: 'Grado',
              val: loading ? '...' : (studentInfo?.grade_name ?? activeChild.grade ?? '—'),
              icon: BookOpen,
              color: '#22c55e',
            },
            {
              label: 'Grupo',
              val: loading ? '...' : (studentInfo?.group_name ?? activeChild.group ?? '—'),
              icon: ClipboardList,
              color: '#f59e0b',
            },
          ].map(c => (
            <div key={c.label} className="pd-dash-card">
              <div className="pd-dash-card-ico" style={{ background: `${c.color}18` }}>
                <c.icon size={18} color={c.color} />
              </div>
              {loading ? <Sk w={60} h={26} /> : <div className="pd-dash-card-val">{c.val}</div>}
              <div className="pd-dash-card-label">{c.label}</div>
            </div>
          ))}
        </div>

        {/* Grid */}
        <div className="pd-dash-grid">

          {/* Últimas notas */}
          <div className="pd-dash-panel">
            <div className="pd-dash-panel-title">
              Últimas calificaciones
            </div>
            {loading ? (
              <div style={{ display:'flex', flexDirection:'column', gap:8 }}>
                {[1,2,3].map(i => <Sk key={i} w="100%" h={44} />)}
              </div>
            ) : grades.length === 0 ? (
              <div className="pd-dash-empty">
                <GraduationCap size={28} color="#d1d9d4" />
                <span>Sin calificaciones aún</span>
              </div>
            ) : grades.slice(0, 5).map(g => {
              const col = getScoreColor(g.score)
              return (
                <div key={g.id} className="pd-dash-grade-row">
                  <div>
                    <div className="pd-dash-grade-name">{g.course?.subject?.name ?? 'Materia'}</div>
                    <div className="pd-dash-grade-period">{g.academic_period?.name ?? '—'}</div>
                  </div>
                  <span className="pd-dash-score" style={{ color: col, background: `${col}18` }}>
                    {g.score.toFixed(1)}
                  </span>
                </div>
              )
            })}
          </div>

          {/* Info del estudiante */}
          <div className="pd-dash-panel">
            <div className="pd-dash-panel-title">Información del estudiante</div>
            {loading ? (
              <div style={{ display:'flex', flexDirection:'column', gap:8 }}>
                {[1,2,3,4].map(i => <Sk key={i} w="100%" h={36} />)}
              </div>
            ) : (
              <>
                {[
                  { label: 'Documento',   val: studentInfo?.document_number ?? '—' },
                  { label: 'Grado',       val: studentInfo?.grade_name ?? activeChild.grade ?? '—' },
                  { label: 'Grupo',       val: studentInfo?.group_name ?? activeChild.group ?? '—' },
                  { label: 'Matriculado', val: studentInfo?.enrolled_at ? new Date(studentInfo.enrolled_at).toLocaleDateString('es-CO') : '—' },
                  { label: 'Institución', val: institution?.name ?? '—' },
                ].map(r => (
                  <div key={r.label} className="pd-dash-info-row">
                    <span className="pd-dash-info-label">{r.label}</span>
                    <span className="pd-dash-info-val">{r.val}</span>
                  </div>
                ))}
              </>
            )}

            <div style={{
              marginTop: 16, padding: '12px 14px', borderRadius: 10,
              background: `${primary}08`, border: `1px solid ${primary}15`,
              display: 'flex', alignItems: 'center', gap: 10,
            }}>
              <div style={{
                width: 36, height: 36, borderRadius: 10,
                background: `${primary}15`,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                flexShrink: 0,
              }}>
                <Calendar size={16} color={primary} />
              </div>
              <div>
                <div style={{ fontSize: 12, fontWeight: 700, color: '#1d3528' }}>
                  Calendario académico
                </div>
                <div style={{ fontSize: 11, color: '#9aab9f', marginTop: 2 }}>
                  Consulta eventos y fechas importantes
                </div>
              </div>
            </div>
          </div>

        </div>
      </div>
    </>
  )
}