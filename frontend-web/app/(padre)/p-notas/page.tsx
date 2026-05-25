'use client'

import { useEffect, useState } from 'react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { usePadre } from '../padre-context'
import { GraduationCap, ChevronDown, Search, AlertCircle } from 'lucide-react'

interface GradeRecord {
  id:              string
  course:          { id: string; subject: { id: string; name: string } }
  academic_period: { id: string; name: string }
  score:           number
  notes?:          string
  created_at:      string
}

interface Period { id: string; name: string; is_active: boolean }

export default function PadreNotas() {
  const { institution } = useAuthStore()
  const { activeChild, loading: childLoading } = usePadre()
  const [grades,       setGrades]       = useState<GradeRecord[]>([])
  const [periods,      setPeriods]      = useState<Period[]>([])
  const [loading,      setLoading]      = useState(false)
  const [search,       setSearch]       = useState('')
  const [filterPeriod, setFilterPeriod] = useState('')

  const secondary = institution?.secondary_color ?? '#C9A84C'

  useEffect(() => {
    if (!activeChild?.id || !institution?.id) return
    setGrades([]); setPeriods([])
    const load = async () => {
      setLoading(true)
      try {
        const [grRes, perRes] = await Promise.all([
          apiClient.get(`/grades/?student_id=${activeChild.id}&institution_id=${institution.id}`).catch(() => ({ data: [] })),
          apiClient.get(`/academic/periods/?institution_id=${institution.id}`).catch(() => ({ data: [] })),
        ])
        const grList = Array.isArray(grRes.data) ? grRes.data : (grRes.data as { value: GradeRecord[] }).value ?? []
        const perList = Array.isArray(perRes.data) ? perRes.data : (perRes.data as { value: Period[] }).value ?? []
        setGrades(grList)
        setPeriods(perList)
        const active = perList.find((p: Period) => p.is_active)
        if (active) setFilterPeriod(active.id)
      } catch { } finally { setLoading(false) }
    }
    load()
  }, [activeChild?.id, institution?.id])

  const filtered = grades.filter(g => {
    const matchSearch = g.course?.subject?.name?.toLowerCase().includes(search.toLowerCase())
    const matchPeriod = !filterPeriod || g.academic_period?.id === filterPeriod
    return matchSearch && matchPeriod
  })

  const avg = filtered.length > 0
    ? (filtered.reduce((a, g) => a + g.score, 0) / filtered.length).toFixed(1)
    : '—'

  const getScoreStyle = (score: number) => {
    if (score >= 4.5) return { color: '#22c55e', bg: '#f0fdf4' }
    if (score >= 3.5) return { color: '#3b82f6', bg: '#eff6ff' }
    if (score >= 3.0) return { color: '#f59e0b', bg: '#fffbeb' }
    return { color: '#ef4444', bg: '#fef2f2' }
  }

  const getLabel = (score: number) => {
    if (score >= 4.5) return 'Excelente'
    if (score >= 3.5) return 'Bueno'
    if (score >= 3.0) return 'Aceptable'
    return 'Insuficiente'
  }

  if (childLoading) return null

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
        <div style={{ fontSize: 13 }}>Contacta al rector para vincular a tus hijos</div>
      </div>
    )
  }

  return (
    <>
      <style>{`
        @keyframes fadeUp  { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }
        .sk { background:rgba(29,53,40,.07); border-radius:8px; animation:skPulse 1.5s ease-in-out infinite; }

        .pn { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; }

        .pn-header { margin-bottom:24px; }
        .pn-title  { font-size:22px; font-weight:800; color:#1d3528; }
        .pn-sub    { font-size:12px; color:#6b8070; margin-top:3px; }

        .pn-child-tag {
          display:inline-flex; align-items:center; gap:7px;
          padding:5px 14px; border-radius:20px; margin-top:8px;
          font-size:12px; font-weight:700; color:#fff;
        }
        .pn-child-tag-dot {
          width:7px; height:7px; border-radius:50%;
          background:rgba(255,255,255,.5);
        }

        .pn-stats {
          display:grid; grid-template-columns:repeat(3,1fr);
          gap:14px; margin-bottom:18px;
          animation:fadeUp .3s .04s ease both;
        }
        .pn-stat {
          background:#fff; border-radius:14px;
          border:.5px solid rgba(29,53,40,.07);
          padding:16px 20px;
        }
        .pn-stat-val   { font-size:26px; font-weight:800; color:#1d3528; line-height:1; }
        .pn-stat-label { font-size:11px; color:#6b8070; margin-top:4px; font-weight:600; }

        .pn-toolbar {
          display:flex; gap:10px; margin-bottom:16px;
          animation:fadeUp .3s .07s ease both; flex-wrap:wrap;
        }
        .pn-search {
          display:flex; align-items:center; gap:8px;
          background:#fff; border:.5px solid rgba(29,53,40,.12);
          border-radius:11px; padding:10px 14px; flex:1; min-width:180px;
        }
        .pn-search:focus-within { border-color:#1d3528; }
        .pn-search input {
          border:none; outline:none; font-size:13px;
          font-family:'Plus Jakarta Sans',sans-serif;
          color:#1d3528; background:transparent; width:100%;
        }
        .pn-search input::placeholder { color:#9aab9f; }

        .pn-sel-wrap { position:relative; }
        .pn-sel-wrap .chev {
          position:absolute; right:10px; top:50%;
          transform:translateY(-50%); pointer-events:none; color:#9aab9f;
        }
        .pn-sel {
          appearance:none; border:.5px solid rgba(29,53,40,.12);
          border-radius:11px; padding:10px 32px 10px 14px;
          font-size:12px; font-weight:600; color:#1d3528;
          background:#fff; cursor:pointer; outline:none;
          font-family:'Plus Jakarta Sans',sans-serif;
        }
        .pn-sel:focus { border-color:#1d3528; }

        .pn-table-wrap {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(29,53,40,.07);
          overflow:hidden; animation:fadeUp .3s .1s ease both;
        }
        .pn-table { width:100%; border-collapse:collapse; }
        .pn-table th {
          text-align:left; padding:13px 20px;
          font-size:10px; font-weight:700; color:#9aab9f;
          text-transform:uppercase; letter-spacing:.8px;
          border-bottom:.5px solid rgba(29,53,40,.07); background:#fafcfa;
        }
        .pn-table td {
          padding:13px 20px; font-size:13px; color:#1d3528;
          border-bottom:.5px solid rgba(29,53,40,.05); vertical-align:middle;
        }
        .pn-table tr:last-child td { border-bottom:none; }
        .pn-table tr:hover td { background:#f7faf7; }

        .pn-score {
          display:inline-flex; align-items:center;
          padding:4px 12px; border-radius:20px;
          font-size:13px; font-weight:800;
        }

        .pn-progress-bar {
          height:6px; border-radius:3px;
          background:rgba(29,53,40,.08); overflow:hidden;
          margin-top:6px;
        }
        .pn-progress-fill { height:100%; border-radius:3px; transition:width .4s ease; }

        .pn-empty {
          padding:60px 20px; text-align:center;
          color:#9aab9f; font-size:13px;
          display:flex; flex-direction:column; align-items:center; gap:10px;
        }
      `}</style>

      <div className="pn">
        <div className="pn-header">
          <div className="pn-title">Calificaciones</div>
          <div className="pn-sub">Historial de notas de {activeChild.name}</div>
          <div className="pn-child-tag" style={{ background: institution?.primary_color ?? '#1d3528' }}>
            <div className="pn-child-tag-dot" />
            {activeChild.name} · {activeChild.grade ?? 'Sin grado'}
          </div>
        </div>

        <div className="pn-stats">
          <div className="pn-stat">
            <div className="pn-stat-val">{loading ? '...' : avg}</div>
            <div className="pn-stat-label">Promedio del período</div>
          </div>
          <div className="pn-stat">
            <div className="pn-stat-val">{loading ? '...' : filtered.length}</div>
            <div className="pn-stat-label">Notas registradas</div>
          </div>
          <div className="pn-stat">
            <div className="pn-stat-val" style={{ color: secondary }}>
              {loading ? '...' : filtered.filter(g => g.score >= 3.0).length}
            </div>
            <div className="pn-stat-label">Materias aprobadas</div>
          </div>
        </div>

        <div className="pn-toolbar">
          <div className="pn-search">
            <Search size={14} color="#9aab9f" />
            <input placeholder="Buscar materia..."
              value={search} onChange={e => setSearch(e.target.value)} />
          </div>
          <div className="pn-sel-wrap">
            <select className="pn-sel" value={filterPeriod}
              onChange={e => setFilterPeriod(e.target.value)}>
              <option value="">Todos los períodos</option>
              {periods.map(p => (
                <option key={p.id} value={p.id}>{p.name}</option>
              ))}
            </select>
            <ChevronDown size={13} className="chev" />
          </div>
        </div>

        <div className="pn-table-wrap">
          {loading ? (
            <div style={{ padding: 24, display: 'flex', flexDirection: 'column', gap: 10 }}>
              {[1,2,3,4].map(i => <div key={i} className="sk" style={{ height: 48 }} />)}
            </div>
          ) : filtered.length === 0 ? (
            <div className="pn-empty">
              <GraduationCap size={40} color="#d1d9d4" />
              <div>{search ? 'Sin resultados para tu búsqueda' : 'No hay calificaciones registradas aún'}</div>
            </div>
          ) : (
            <table className="pn-table">
              <thead>
                <tr>
                  <th>Materia</th>
                  <th>Período</th>
                  <th>Nota</th>
                  <th>Desempeño</th>
                  <th>Progreso</th>
                  <th>Observaciones</th>
                  <th>Fecha</th>
                </tr>
              </thead>
              <tbody>
                {filtered.map(g => {
                  const sc  = getScoreStyle(g.score)
                  const pct = Math.min((g.score / 5) * 100, 100)
                  return (
                    <tr key={g.id}>
                      <td style={{ fontWeight: 700 }}>
                        {g.course?.subject?.name ?? 'Materia'}
                      </td>
                      <td style={{ color: '#6b8070', fontSize: 12 }}>
                        {g.academic_period?.name ?? '—'}
                      </td>
                      <td>
                        <span className="pn-score" style={{ color: sc.color, background: sc.bg }}>
                          {g.score.toFixed(1)}
                        </span>
                      </td>
                      <td style={{ fontSize: 12, fontWeight: 700, color: sc.color }}>
                        {getLabel(g.score)}
                      </td>
                      <td style={{ minWidth: 100 }}>
                        <div style={{ fontSize: 10, color: '#9aab9f', marginBottom: 3 }}>
                          {pct.toFixed(0)}%
                        </div>
                        <div className="pn-progress-bar">
                          <div className="pn-progress-fill"
                            style={{ width: `${pct}%`, background: sc.color }} />
                        </div>
                      </td>
                      <td style={{ color: '#9aab9f', fontSize: 12 }}>
                        {g.notes ?? '—'}
                      </td>
                      <td style={{ color: '#9aab9f', fontSize: 12 }}>
                        {new Date(g.created_at).toLocaleDateString('es-CO')}
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          )}
        </div>
      </div>
    </>
  )
}