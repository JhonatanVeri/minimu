'use client'

import { useEffect, useState } from 'react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { TrendingUp, TrendingDown, AlertCircle, GraduationCap, Award } from 'lucide-react'

interface StudentAvg {
  student_id:          string
  student_name?:       string
  average:             number
  total_courses:       number
  passed_courses:      number
  academic_period_id?: string
}

interface AtRiskStudent {
  id:     string
  user:   { name: string; email: string }
  grade?: { name: string }
  group?: { name: string }
}

interface RawStudent {
  user:        string
  name?:       string
  grade?:      string | null
  group?:      string | null
  grade_name?: string | null
  group_name?: string | null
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

export default function AnalyticsPage() {
  const { institution } = useAuthStore()
  const [avgs,         setAvgs]         = useState<StudentAvg[]>([])
  const [atRisk,       setAtRisk]       = useState<AtRiskStudent[]>([])
  const [loading,      setLoading]      = useState(true)
  const [periods,      setPeriods]      = useState<{ id: string; name: string; is_active: boolean }[]>([])
  const [activePeriod, setActivePeriod] = useState('')

  const primary   = institution?.primary_color   ?? '#1d3528'
  const secondary = institution?.secondary_color ?? '#C9A84C'

  useEffect(() => {
    const load = async () => {
      if (!institution?.id) return
      setLoading(true)
      try {
        const [perRes, studRes] = await Promise.all([
          apiClient.get(`/academic/periods/?institution_id=${institution.id}`).catch(() => ({ data: [] })),
          apiClient.get(`/students/?institution_id=${institution.id}`).catch(() => ({ data: [] })),
        ])

        // Períodos
        const perList = Array.isArray(perRes.data)
          ? perRes.data
          : (perRes.data as { value: typeof periods }).value ?? []
        setPeriods(perList)
        const active = perList.find((p: { is_active: boolean }) => p.is_active)
        const pid = active?.id ?? perList[0]?.id ?? ''
        setActivePeriod(pid)

        // Promedios del período activo
        if (pid) {
          const avgRes = await apiClient.get(
            `/analytics/averages/?institution_id=${institution.id}&period_id=${pid}`
          ).catch(() => ({ data: [] }))
          const avgList = Array.isArray(avgRes.data)
            ? avgRes.data
            : (avgRes.data as { value: StudentAvg[] }).value ?? []
          setAvgs(avgList)
        }

        // Estudiantes sin grado o sin grupo = datos incompletos → "en riesgo"
        const studList: RawStudent[] = Array.isArray(studRes.data)
          ? studRes.data
          : (studRes.data as { value: RawStudent[] }).value ?? []

        const riskList: AtRiskStudent[] = studList
          .filter(s => s.name && (!s.grade || !s.group))
          .map(s => ({
            id:    s.user,
            user:  { name: s.name ?? '—', email: '' },
            grade: s.grade_name ? { name: s.grade_name } : undefined,
            group: s.group_name ? { name: s.group_name } : undefined,
          }))
        setAtRisk(riskList)

      } catch { } finally { setLoading(false) }
    }
    load()
  }, [institution?.id])

  const loadPeriodAvgs = async (pid: string) => {
    if (!institution?.id || !pid) return
    setActivePeriod(pid)
    try {
      const res = await apiClient.get(
        `/analytics/averages/?institution_id=${institution.id}&period_id=${pid}`
      ).catch(() => ({ data: [] }))
      const list = Array.isArray(res.data)
        ? res.data
        : (res.data as { value: StudentAvg[] }).value ?? []
      setAvgs(list)
    } catch { }
  }

  const totalStudents = avgs.length
  const passing       = avgs.filter(a => a.average >= 3.0).length
  const failing       = avgs.filter(a => a.average < 3.0).length
  const globalAvg     = avgs.length > 0
    ? (avgs.reduce((s, a) => s + a.average, 0) / avgs.length).toFixed(2)
    : '—'

  const getColor = (avg: number) => {
    if (avg >= 4.5) return { color: '#22c55e', bg: '#f0fdf4' }
    if (avg >= 3.5) return { color: '#3b82f6', bg: '#eff6ff' }
    if (avg >= 3.0) return { color: '#f59e0b', bg: '#fffbeb' }
    return { color: '#ef4444', bg: '#fef2f2' }
  }

  const sorted  = [...avgs].sort((a, b) => b.average - a.average)
  const top5    = sorted.slice(0, 5)
  const bottom5 = sorted.slice(-5).reverse()

  return (
    <>
      <style>{`
        @keyframes fadeUp  { from{opacity:0;transform:translateY(14px)} to{opacity:1;transform:translateY(0)} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }

        .an { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; }
        .an-header { margin-bottom:24px; }
        .an-title  { font-size:22px; font-weight:800; color:#1d3528; }
        .an-sub    { font-size:12px; color:#6b8070; margin-top:3px; }

        .an-period-bar { display:flex; align-items:center; gap:10px; margin-bottom:20px; flex-wrap:wrap; }
        .an-period-label { font-size:12px; font-weight:700; color:#6b8070; }
        .an-period-btn {
          padding:7px 16px; border-radius:20px; border:1.5px solid rgba(29,53,40,.12);
          background:#fff; font-size:12px; font-weight:600; color:#6b8070;
          cursor:pointer; font-family:'Plus Jakarta Sans',sans-serif; transition:all .15s;
        }
        .an-period-btn.on { color:#fff; border-color:transparent; }
        .an-period-btn:hover:not(.on) { border-color:#1d3528; color:#1d3528; }

        .an-kpis { display:grid; grid-template-columns:repeat(4,1fr); gap:14px; margin-bottom:20px; animation:fadeUp .3s .05s ease both; }
        .an-kpi { background:#fff; border-radius:16px; border:.5px solid rgba(29,53,40,.07); padding:20px; }
        .an-kpi-ico { width:40px; height:40px; border-radius:11px; display:flex; align-items:center; justify-content:center; margin-bottom:14px; }
        .an-kpi-val   { font-size:28px; font-weight:800; color:#1d3528; line-height:1; }
        .an-kpi-label { font-size:11px; font-weight:600; color:#6b8070; margin-top:4px; }

        .an-grid { display:grid; grid-template-columns:1fr 1fr; gap:14px; margin-bottom:20px; animation:fadeUp .3s .1s ease both; }
        .an-panel { background:#fff; border-radius:16px; border:.5px solid rgba(29,53,40,.07); padding:20px 22px; }
        .an-panel-title { font-size:13px; font-weight:800; color:#1d3528; margin-bottom:14px; display:flex; align-items:center; gap:8px; }

        .an-row { display:flex; align-items:center; justify-content:space-between; padding:9px 0; border-bottom:.5px solid rgba(29,53,40,.05); }
        .an-row:last-child { border-bottom:none; }
        .an-row-name { font-size:13px; font-weight:600; color:#1d3528; }
        .an-row-sub  { font-size:10px; color:#9aab9f; margin-top:2px; }
        .an-score { padding:4px 12px; border-radius:20px; font-size:13px; font-weight:800; }

        .an-bar-wrap { background:rgba(29,53,40,.06); border-radius:20px; height:8px; overflow:hidden; margin-top:4px; }
        .an-bar-fill { height:100%; border-radius:20px; transition:width .4s ease; }

        .an-risk-card { display:flex; align-items:center; gap:10px; padding:10px; border-radius:12px; background:#fef2f2; border:.5px solid #fecaca; margin-bottom:8px; }
        .an-risk-av { width:36px; height:36px; border-radius:50%; background:#fee2e2; border:1.5px solid #fecaca; display:flex; align-items:center; justify-content:center; font-size:13px; font-weight:800; color:#ef4444; flex-shrink:0; }
        .an-risk-name  { font-size:13px; font-weight:700; color:#1d3528; }
        .an-risk-grade { font-size:11px; color:#9aab9f; margin-top:2px; }

        .an-empty { padding:24px 0; text-align:center; font-size:12px; color:#9aab9f; display:flex; flex-direction:column; align-items:center; gap:8px; }

        .an-dist { display:grid; grid-template-columns:repeat(4,1fr); gap:10px; margin-bottom:20px; animation:fadeUp .3s .08s ease both; }
        .an-dist-item { background:#fff; border-radius:14px; border:.5px solid rgba(29,53,40,.07); padding:14px 16px; text-align:center; }
        .an-dist-label { font-size:11px; font-weight:700; color:#6b8070; margin-bottom:6px; }
        .an-dist-val   { font-size:20px; font-weight:800; }
        .an-dist-pct   { font-size:10px; color:#9aab9f; margin-top:2px; }
      `}</style>

      <div className="an">
        <div className="an-header">
          <div className="an-title">Analytics</div>
          <div className="an-sub">Rendimiento académico institucional</div>
        </div>

        {periods.length > 0 && (
          <div className="an-period-bar">
            <span className="an-period-label">Período:</span>
            {periods.map(p => (
              <button
                key={p.id}
                className={`an-period-btn${activePeriod === p.id ? ' on' : ''}`}
                style={activePeriod === p.id ? { background: primary } : {}}
                onClick={() => loadPeriodAvgs(p.id)}
              >
                {p.name}
              </button>
            ))}
          </div>
        )}

        <div className="an-kpis">
          {[
            { label: 'Promedio general', val: loading ? '...' : globalAvg,    icon: TrendingUp,    color: secondary  },
            { label: 'Estudiantes',      val: loading ? '...' : totalStudents, icon: GraduationCap, color: '#3b82f6' },
            { label: 'Aprobando',        val: loading ? '...' : passing,       icon: Award,         color: '#22c55e' },
            { label: 'Reprobando',       val: loading ? '...' : failing,       icon: TrendingDown,  color: '#ef4444' },
          ].map(k => (
            <div key={k.label} className="an-kpi">
              <div className="an-kpi-ico" style={{ background: `${k.color}18` }}>
                <k.icon size={18} color={k.color} />
              </div>
              {loading ? <Sk w={60} h={28} /> : (
                <div className="an-kpi-val" style={{ color: k.color }}>{k.val}</div>
              )}
              <div className="an-kpi-label">{k.label}</div>
            </div>
          ))}
        </div>

        {!loading && avgs.length > 0 && (
          <div className="an-dist">
            {[
              { label: 'Excelente (≥4.5)', min: 4.5, max: 10,  color: '#22c55e' },
              { label: 'Bueno (3.5–4.4)',  min: 3.5, max: 4.5, color: '#3b82f6' },
              { label: 'Aceptable (3–3.4)',min: 3.0, max: 3.5, color: '#f59e0b' },
              { label: 'Insuficiente (<3)',min: 0,   max: 3.0, color: '#ef4444' },
            ].map(d => {
              const count = avgs.filter(a =>
                a.average >= d.min && (d.max === 10 ? true : a.average < d.max)
              ).length
              const pct = avgs.length > 0 ? Math.round((count / avgs.length) * 100) : 0
              return (
                <div key={d.label} className="an-dist-item">
                  <div className="an-dist-label">{d.label}</div>
                  <div className="an-dist-val" style={{ color: d.color }}>{count}</div>
                  <div className="an-dist-pct">{pct}%</div>
                  <div className="an-bar-wrap" style={{ marginTop: 8 }}>
                    <div className="an-bar-fill" style={{ width: `${pct}%`, background: d.color }} />
                  </div>
                </div>
              )
            })}
          </div>
        )}

        <div className="an-grid">
          <div className="an-panel">
            <div className="an-panel-title"><Award size={14} color={secondary} />Mejores promedios</div>
            {loading ? (
              <div style={{ display:'flex', flexDirection:'column', gap:8 }}>
                {[1,2,3].map(i => <Sk key={i} w="100%" h={44} />)}
              </div>
            ) : top5.length === 0 ? (
              <div className="an-empty"><GraduationCap size={28} color="#d1d9d4" /><span>Sin datos para este período</span></div>
            ) : top5.map((a, i) => {
              const sc = getColor(a.average)
              return (
                <div key={a.student_id} className="an-row">
                  <div style={{ display:'flex', alignItems:'center', gap:10 }}>
                    <div style={{
                      width:24, height:24, borderRadius:'50%',
                      background: i === 0 ? `${secondary}20` : 'rgba(29,53,40,.06)',
                      display:'flex', alignItems:'center', justifyContent:'center',
                      fontSize:11, fontWeight:800,
                      color: i === 0 ? secondary : '#9aab9f', flexShrink:0,
                    }}>{i + 1}</div>
                    <div>
                      <div className="an-row-name">{a.student_name ?? `Estudiante ${i + 1}`}</div>
                      <div className="an-row-sub">{a.passed_courses}/{a.total_courses} materias aprobadas</div>
                    </div>
                  </div>
                  <span className="an-score" style={{ color: sc.color, background: sc.bg }}>
                    {a.average.toFixed(1)}
                  </span>
                </div>
              )
            })}
          </div>

          <div className="an-panel">
            <div className="an-panel-title"><TrendingDown size={14} color="#ef4444" />Promedios más bajos</div>
            {loading ? (
              <div style={{ display:'flex', flexDirection:'column', gap:8 }}>
                {[1,2,3].map(i => <Sk key={i} w="100%" h={44} />)}
              </div>
            ) : bottom5.length === 0 ? (
              <div className="an-empty"><GraduationCap size={28} color="#d1d9d4" /><span>Sin datos para este período</span></div>
            ) : bottom5.map((a, i) => {
              const sc = getColor(a.average)
              return (
                <div key={a.student_id} className="an-row">
                  <div>
                    <div className="an-row-name">{a.student_name ?? `Estudiante ${i + 1}`}</div>
                    <div className="an-row-sub">{a.passed_courses}/{a.total_courses} materias aprobadas</div>
                  </div>
                  <span className="an-score" style={{ color: sc.color, background: sc.bg }}>
                    {a.average.toFixed(1)}
                  </span>
                </div>
              )
            })}
          </div>
        </div>

        <div className="an-panel" style={{ animation:'fadeUp .3s .15s ease both' }}>
          <div className="an-panel-title">
            <AlertCircle size={14} color="#ef4444" />
            Estudiantes en riesgo académico
            <span style={{
              marginLeft:'auto', padding:'3px 10px', borderRadius:20,
              background:'#fef2f2', color:'#ef4444', fontSize:11, fontWeight:700,
            }}>{atRisk.length}</span>
          </div>

          {loading ? (
            <div style={{ display:'flex', flexDirection:'column', gap:8 }}>
              {[1,2].map(i => <Sk key={i} w="100%" h={52} />)}
            </div>
          ) : atRisk.length === 0 ? (
            <div className="an-empty">
              <Award size={28} color="#d1d9d4" />
              <span>¡Sin estudiantes en riesgo! 🎉</span>
            </div>
          ) : (
            <div style={{ display:'grid', gridTemplateColumns:'repeat(auto-fill,minmax(260px,1fr))', gap:8 }}>
              {atRisk.map(s => (
                <div key={s.id} className="an-risk-card">
                  <div className="an-risk-av">{s.user.name[0]}</div>
                  <div>
                    <div className="an-risk-name">{s.user.name}</div>
                    <div className="an-risk-grade">
                      {s.grade?.name ?? '—'}{s.group ? ` · ${s.group.name}` : ''}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </>
  )
}