'use client'

import { useEffect, useState } from 'react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { GraduationCap, ChevronDown, Search } from 'lucide-react'

interface GradeRecord {
  id:              string
  course:          { id: string; subject: { id: string; name: string } }
  academic_period: { id: string; name: string }
  score:           number
  notes?:          string
  created_at:      string
}

interface Period { id: string; name: string; is_active: boolean }

export default function EstudianteNotas() {
  const { user, institution } = useAuthStore()
  const [grades,   setGrades]   = useState<GradeRecord[]>([])
  const [periods,  setPeriods]  = useState<Period[]>([])
  const [loading,  setLoading]  = useState(true)
  const [search,   setSearch]   = useState('')
  const [filterPeriod, setFilterPeriod] = useState('')

  const secondary = institution?.secondary_color ?? '#C9A84C'

  useEffect(() => {
    const load = async () => {
      if (!user?.id || !institution?.id) { setLoading(false); return }
      try {
        const [grRes, perRes] = await Promise.all([
          apiClient.get(`/grades/?student_id=${user.id}&institution_id=${institution.id}`).catch(() => ({ data: [] })),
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
  }, [user, institution])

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

  return (
    <>
      <style>{`
        @keyframes fadeUp  { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }
        .sk { background:rgba(29,53,40,.07); border-radius:8px; animation:skPulse 1.5s ease-in-out infinite; }

        .en { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; }

        .en-header { margin-bottom:24px; }
        .en-title  { font-size:22px; font-weight:800; color:#1d3528; }
        .en-sub    { font-size:12px; color:#6b8070; margin-top:3px; }

        .en-stats {
          display:grid; grid-template-columns:repeat(3,1fr);
          gap:14px; margin-bottom:18px;
          animation:fadeUp .3s .04s ease both;
        }
        .en-stat {
          background:#fff; border-radius:14px;
          border:.5px solid rgba(29,53,40,.07);
          padding:16px 20px;
        }
        .en-stat-val   { font-size:26px; font-weight:800; color:#1d3528; line-height:1; }
        .en-stat-label { font-size:11px; color:#6b8070; margin-top:4px; font-weight:600; }

        .en-toolbar {
          display:flex; gap:10px; margin-bottom:16px;
          animation:fadeUp .3s .07s ease both; flex-wrap:wrap;
        }
        .en-search {
          display:flex; align-items:center; gap:8px;
          background:#fff; border:.5px solid rgba(29,53,40,.12);
          border-radius:11px; padding:10px 14px; flex:1; min-width:180px;
        }
        .en-search:focus-within { border-color:#1d3528; }
        .en-search input {
          border:none; outline:none; font-size:13px;
          font-family:'Plus Jakarta Sans',sans-serif;
          color:#1d3528; background:transparent; width:100%;
        }
        .en-search input::placeholder { color:#9aab9f; }

        .en-sel-wrap { position:relative; }
        .en-sel-wrap .chev {
          position:absolute; right:10px; top:50%;
          transform:translateY(-50%); pointer-events:none; color:#9aab9f;
        }
        .en-sel {
          appearance:none; border:.5px solid rgba(29,53,40,.12);
          border-radius:11px; padding:10px 32px 10px 14px;
          font-size:12px; font-weight:600; color:#1d3528;
          background:#fff; cursor:pointer; outline:none;
          font-family:'Plus Jakarta Sans',sans-serif;
        }
        .en-sel:focus { border-color:#1d3528; }

        .en-table-wrap {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(29,53,40,.07);
          overflow:hidden; animation:fadeUp .3s .1s ease both;
        }
        .en-table { width:100%; border-collapse:collapse; }
        .en-table th {
          text-align:left; padding:13px 20px;
          font-size:10px; font-weight:700; color:#9aab9f;
          text-transform:uppercase; letter-spacing:.8px;
          border-bottom:.5px solid rgba(29,53,40,.07); background:#fafcfa;
        }
        .en-table td {
          padding:13px 20px; font-size:13px; color:#1d3528;
          border-bottom:.5px solid rgba(29,53,40,.05); vertical-align:middle;
        }
        .en-table tr:last-child td { border-bottom:none; }
        .en-table tr:hover td { background:#f7faf7; }

        .en-score {
          display:inline-flex; align-items:center;
          padding:4px 12px; border-radius:20px;
          font-size:13px; font-weight:800;
        }

        .en-empty {
          padding:60px 20px; text-align:center;
          color:#9aab9f; font-size:13px;
          display:flex; flex-direction:column; align-items:center; gap:10px;
        }

        .en-progress-bar {
          height:6px; border-radius:3px;
          background:rgba(29,53,40,.08); overflow:hidden;
          margin-top:6px;
        }
        .en-progress-fill {
          height:100%; border-radius:3px;
          transition:width .4s ease;
        }
      `}</style>

      <div className="en">
        <div className="en-header">
          <div className="en-title">Mis Calificaciones</div>
          <div className="en-sub">Historial de notas por materia y período</div>
        </div>

        <div className="en-stats">
          <div className="en-stat">
            <div className="en-stat-val">{loading ? '...' : avg}</div>
            <div className="en-stat-label">Promedio del período</div>
          </div>
          <div className="en-stat">
            <div className="en-stat-val">{loading ? '...' : filtered.length}</div>
            <div className="en-stat-label">Notas registradas</div>
          </div>
          <div className="en-stat">
            <div className="en-stat-val" style={{ color: secondary }}>
              {loading ? '...' : filtered.filter(g => g.score >= 3.0).length}
            </div>
            <div className="en-stat-label">Materias aprobadas</div>
          </div>
        </div>

        <div className="en-toolbar">
          <div className="en-search">
            <Search size={14} color="#9aab9f" />
            <input placeholder="Buscar materia..."
              value={search} onChange={e => setSearch(e.target.value)} />
          </div>
          <div className="en-sel-wrap">
            <select className="en-sel" value={filterPeriod}
              onChange={e => setFilterPeriod(e.target.value)}>
              <option value="">Todos los períodos</option>
              {periods.map(p => (
                <option key={p.id} value={p.id}>{p.name}</option>
              ))}
            </select>
            <ChevronDown size={13} className="chev" />
          </div>
        </div>

        <div className="en-table-wrap">
          {loading ? (
            <div style={{ padding: 24, display: 'flex', flexDirection: 'column', gap: 10 }}>
              {[1,2,3,4].map(i => <div key={i} className="sk" style={{ height: 48 }} />)}
            </div>
          ) : filtered.length === 0 ? (
            <div className="en-empty">
              <GraduationCap size={40} color="#d1d9d4" />
              <div>{search ? 'Sin resultados para tu búsqueda' : 'No hay calificaciones registradas aún'}</div>
            </div>
          ) : (
            <table className="en-table">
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
                  const sc = getScoreStyle(g.score)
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
                        <span className="en-score" style={{ color: sc.color, background: sc.bg }}>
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
                        <div className="en-progress-bar">
                          <div className="en-progress-fill"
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