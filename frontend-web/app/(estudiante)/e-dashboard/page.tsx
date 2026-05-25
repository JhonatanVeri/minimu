'use client'

import { useEffect, useState } from 'react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { useRouter } from 'next/navigation'
import {
  GraduationCap, BookOpen, ClipboardList,
  Calendar, ChevronRight, TrendingUp, AlertCircle,
} from 'lucide-react'

interface StudentInfo {
  user:            { id: string; name: string; email: string }
  grade_name:      string
  group_name:      string
  document_number: string
  enrolled_at:     string
}

interface GradeRecord {
  id:             string
  course:         { subject: { name: string } }
  academic_period: { name: string }
  score:          number
}

interface Activity {
  id:       string
  title:    string
  due_date: string
  status:   string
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

export default function EstudianteDashboard() {
  const { user, institution } = useAuthStore()
  const router = useRouter()
  const [studentInfo, setStudentInfo] = useState<StudentInfo | null>(null)
  const [grades,      setGrades]      = useState<GradeRecord[]>([])
  const [activities,  setActivities]  = useState<Activity[]>([])
  const [loading,     setLoading]     = useState(true)

  const primary   = institution?.primary_color   ?? '#1d3528'
  const secondary = institution?.secondary_color ?? '#C9A84C'

  useEffect(() => {
    const load = async () => {
      if (!user?.id || !institution?.id) { setLoading(false); return }
      try {
        const [studRes, gradesRes, actRes] = await Promise.all([
          apiClient.get(`/students/${user.id}/`).catch(() => ({ data: null })),
          apiClient.get(`/grades/?student_id=${user.id}&institution_id=${institution.id}`).catch(() => ({ data: [] })),
          apiClient.get(`/lms/submissions/?student_id=${user.id}`).catch(() => ({ data: [] })),
        ])
        setStudentInfo(studRes.data as StudentInfo)
        const grList = Array.isArray(gradesRes.data) ? gradesRes.data : (gradesRes.data as { value: GradeRecord[] }).value ?? []
        setGrades(grList)
        const actList = Array.isArray(actRes.data) ? actRes.data : (actRes.data as { value: Activity[] }).value ?? []
        setActivities(actList)
      } catch { } finally { setLoading(false) }
    }
    load()
  }, [user, institution])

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

  return (
    <>
      <style>{`
        @keyframes fadeUp  { from{opacity:0;transform:translateY(14px)} to{opacity:1;transform:translateY(0)} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }

        .esd { font-family:'Plus Jakarta Sans',sans-serif; color:#1d3528; }

        .esd-header { margin-bottom:28px; animation:fadeUp .3s ease both; }
        .esd-title  { font-size:22px; font-weight:800; color:#1d3528; }
        .esd-title span { color:${secondary}; }
        .esd-sub    { font-size:12px; color:#6b8070; margin-top:3px; }

        .esd-cards {
          display:grid; grid-template-columns:repeat(4,1fr);
          gap:14px; margin-bottom:20px;
          animation:fadeUp .3s .05s ease both;
        }
        .esd-card {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(29,53,40,.07);
          padding:18px 20px;
        }
        .esd-card-ico {
          width:38px; height:38px; border-radius:10px;
          display:flex; align-items:center; justify-content:center;
          margin-bottom:14px;
        }
        .esd-card-val   { font-size:24px; font-weight:800; color:#1d3528; line-height:1; }
        .esd-card-label { font-size:11px; color:#6b8070; margin-top:4px; font-weight:600; }

        .esd-grid {
          display:grid; grid-template-columns:1fr 1fr;
          gap:14px; animation:fadeUp .3s .1s ease both;
        }

        .esd-panel {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(29,53,40,.07);
          padding:20px 22px;
        }
        .esd-panel-title {
          font-size:13px; font-weight:800; color:#1d3528;
          margin-bottom:14px;
          display:flex; align-items:center; justify-content:space-between;
        }
        .esd-panel-link {
          font-size:11px; color:#9aab9f; background:none; border:none;
          cursor:pointer; font-family:'Plus Jakarta Sans',sans-serif;
          display:flex; align-items:center; gap:3px; transition:color .15s;
        }
        .esd-panel-link:hover { color:${secondary}; }

        .esd-grade-row {
          display:flex; align-items:center; justify-content:space-between;
          padding:9px 0; border-bottom:.5px solid rgba(29,53,40,.05);
        }
        .esd-grade-row:last-child { border-bottom:none; }
        .esd-grade-name   { font-size:13px; font-weight:600; color:#1d3528; }
        .esd-grade-period { font-size:10px; color:#9aab9f; margin-top:2px; }
        .esd-score {
          padding:4px 12px; border-radius:20px;
          font-size:13px; font-weight:800;
        }

        .esd-info-row {
          display:flex; align-items:center; justify-content:space-between;
          padding:9px 0; border-bottom:.5px solid rgba(29,53,40,.05);
        }
        .esd-info-row:last-child { border-bottom:none; }
        .esd-info-label { font-size:12px; color:#6b8070; }
        .esd-info-val   { font-size:13px; font-weight:700; color:#1d3528; }

        .esd-empty {
          padding:24px 0; text-align:center;
          font-size:12px; color:#9aab9f;
          display:flex; flex-direction:column; align-items:center; gap:8px;
        }
      `}</style>

      <div className="esd">

        <div className="esd-header">
          <div className="esd-title">
            Hola, <span>{user?.name?.split(' ')[0] ?? 'Estudiante'}</span> 👋
          </div>
          <div className="esd-sub">{hoy.charAt(0).toUpperCase() + hoy.slice(1)}</div>
        </div>

        {/* Cards */}
        <div className="esd-cards">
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
              val: loading ? '...' : (studentInfo?.grade_name ?? '—'),
              icon: BookOpen,
              color: '#22c55e',
            },
            {
              label: 'Grupo',
              val: loading ? '...' : (studentInfo?.group_name ?? '—'),
              icon: ClipboardList,
              color: '#f59e0b',
            },
          ].map(c => (
            <div key={c.label} className="esd-card">
              <div className="esd-card-ico" style={{ background: `${c.color}18` }}>
                <c.icon size={18} color={c.color} />
              </div>
              {loading ? <Sk w={60} h={26} /> : <div className="esd-card-val">{c.val}</div>}
              <div className="esd-card-label">{c.label}</div>
            </div>
          ))}
        </div>

        {/* Grid */}
        <div className="esd-grid">

          {/* Últimas notas */}
          <div className="esd-panel">
            <div className="esd-panel-title">
              Últimas calificaciones
              <button className="esd-panel-link" onClick={() => router.push('/e-notas')}>
                Ver todas <ChevronRight size={12} />
              </button>
            </div>
            {loading ? (
              <div style={{ display:'flex', flexDirection:'column', gap:8 }}>
                {[1,2,3].map(i => <Sk key={i} w="100%" h={44} />)}
              </div>
            ) : grades.length === 0 ? (
              <div className="esd-empty">
                <GraduationCap size={28} color="#d1d9d4" />
                <span>Sin calificaciones aún</span>
              </div>
            ) : grades.slice(0, 5).map(g => {
              const col = getScoreColor(g.score)
              return (
                <div key={g.id} className="esd-grade-row">
                  <div>
                    <div className="esd-grade-name">{g.course?.subject?.name ?? 'Materia'}</div>
                    <div className="esd-grade-period">{g.academic_period?.name ?? '—'}</div>
                  </div>
                  <span className="esd-score" style={{ color: col, background: `${col}18` }}>
                    {g.score.toFixed(1)}
                  </span>
                </div>
              )
            })}
          </div>

          {/* Info del estudiante */}
          <div className="esd-panel">
            <div className="esd-panel-title">Mi información</div>
            {loading ? (
              <div style={{ display:'flex', flexDirection:'column', gap:8 }}>
                {[1,2,3,4].map(i => <Sk key={i} w="100%" h={36} />)}
              </div>
            ) : (
              <>
                {[
                  { label: 'Documento',     val: studentInfo?.document_number ?? '—' },
                  { label: 'Grado',         val: studentInfo?.grade_name ?? '—' },
                  { label: 'Grupo',         val: studentInfo?.group_name ?? '—' },
                  { label: 'Matriculado',   val: studentInfo?.enrolled_at ? new Date(studentInfo.enrolled_at).toLocaleDateString('es-CO') : '—' },
                  { label: 'Institución',   val: institution?.name ?? '—' },
                ].map(r => (
                  <div key={r.label} className="esd-info-row">
                    <span className="esd-info-label">{r.label}</span>
                    <span className="esd-info-val">{r.val}</span>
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
              <button
                onClick={() => router.push('/e-calendario')}
                style={{
                  marginLeft: 'auto', padding: '6px 12px', borderRadius: 8,
                  border: `1px solid ${primary}30`, background: 'transparent',
                  fontSize: 11, fontWeight: 700, color: primary, cursor: 'pointer',
                }}
              >
                Ver
              </button>
            </div>
          </div>

        </div>
      </div>
    </>
  )
}