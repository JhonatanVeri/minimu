'use client'

import { useEffect, useState } from 'react'
import { apiClient } from '@/lib/api/client'
import {
  Search, Plus, X, Loader2, ClipboardList,
  ChevronDown, Filter,
} from 'lucide-react'

interface Grade    { id: string; name: string }
interface Group    { id: string; name: string }
interface Subject  { id: string; name: string }
interface Student  { id: string; user: { id: string; name: string } }
interface Period   { id: string; name: string; is_active: boolean }

interface GradeEntry {
  id:          string
  student:     { id: string; user: { name: string } }
  subject:     { id: string; name: string }
  period:      { id: string; name: string }
  score:       number
  notes?:      string
  created_at:  string
}

export default function NotasPage() {
  const [grades,    setGrades]    = useState<GradeEntry[]>([])
  const [students,  setStudents]  = useState<Student[]>([])
  const [subjects,  setSubjects]  = useState<Subject[]>([])
  const [periods,   setPeriods]   = useState<Period[]>([])
  const [loading,   setLoading]   = useState(true)
  const [search,    setSearch]    = useState('')
  const [showModal, setShowModal] = useState(false)
  const [saving,    setSaving]    = useState(false)
  const [error,     setError]     = useState('')

  // Filtros
  const [filterSubject, setFilterSubject] = useState('')
  const [filterPeriod,  setFilterPeriod]  = useState('')

  const [form, setForm] = useState({
    student_id: '', subject_id: '', period_id: '',
    score: '', notes: '',
  })
  const set = (k: string, v: string) => setForm(p => ({ ...p, [k]: v }))

  const load = async () => {
    setLoading(true)
    try {
      const [grRes, stRes, subRes, perRes] = await Promise.all([
        apiClient.get('/grades/').catch(() => ({ data: [] })),
        apiClient.get('/students/').catch(() => ({ data: [] })),
        apiClient.get('/academic/subjects/').catch(() => ({ data: [] })),
        apiClient.get('/academic/periods/').catch(() => ({ data: [] })),
      ])
      setGrades(grRes.data as GradeEntry[])
      setStudents(stRes.data as Student[])
      setSubjects(subRes.data as Subject[])
      setPeriods(perRes.data as Period[])

      // Preseleccionar período activo
      const active = (perRes.data as Period[]).find(p => p.is_active)
      if (active) setFilterPeriod(active.id)
    } catch { } finally { setLoading(false) }
  }

  useEffect(() => { load() }, [])

  const filtered = grades.filter(g => {
    const matchSearch  = g.student.user.name.toLowerCase().includes(search.toLowerCase()) ||
                         g.subject.name.toLowerCase().includes(search.toLowerCase())
    const matchSubject = !filterSubject || g.subject.id === filterSubject
    const matchPeriod  = !filterPeriod  || g.period.id  === filterPeriod
    return matchSearch && matchSubject && matchPeriod
  })

  const getScoreColor = (score: number) => {
    if (score >= 4.5) return { color: '#22c55e', bg: '#f0fdf4' }
    if (score >= 3.5) return { color: '#3b82f6', bg: '#eff6ff' }
    if (score >= 3.0) return { color: '#f59e0b', bg: '#fffbeb' }
    return { color: '#ef4444', bg: '#fef2f2' }
  }

  const getScoreLabel = (score: number) => {
    if (score >= 4.5) return 'Excelente'
    if (score >= 3.5) return 'Bueno'
    if (score >= 3.0) return 'Aceptable'
    return 'Insuficiente'
  }

  const avgScore = filtered.length > 0
    ? (filtered.reduce((a, g) => a + g.score, 0) / filtered.length).toFixed(1)
    : '—'

  const handleSave = async () => {
    if (!form.student_id || !form.subject_id || !form.period_id || !form.score) {
      setError('Todos los campos son obligatorios'); return
    }
    const score = parseFloat(form.score)
    if (isNaN(score) || score < 0 || score > 10) {
      setError('La nota debe estar entre 0 y 10'); return
    }
    setSaving(true); setError('')
    try {
      await apiClient.post('/grades/', {
        student_id: form.student_id,
        subject_id: form.subject_id,
        period_id:  form.period_id,
        score,
        notes: form.notes || null,
      })
      setShowModal(false)
      setForm({ student_id:'', subject_id:'', period_id:'', score:'', notes:'' })
      load()
    } catch (err: unknown) {
      const e = err as { response?: { data?: { error?: string } } }
      setError(e.response?.data?.error || 'Error al guardar')
    } finally { setSaving(false) }
  }

  return (
    <>
      <style>{`
        @keyframes fadeUp  { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }
        @keyframes fadeIn  { from{opacity:0} to{opacity:1} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }
        @keyframes spin    { to{transform:rotate(360deg)} }
        .spin { animation:spin 1s linear infinite; }

        .nt { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; }

        .nt-header {
          display:flex; align-items:flex-start; justify-content:space-between;
          margin-bottom:24px;
        }
        .nt-title { font-size:22px; font-weight:800; color:#1d3528; }
        .nt-sub   { font-size:12px; color:#6b8070; margin-top:3px; }

        .nt-btn-new {
          display:flex; align-items:center; gap:7px;
          padding:10px 18px; border-radius:11px; border:none;
          background:linear-gradient(135deg,#1d3528,#2a4a36);
          color:#fff; font-size:13px; font-weight:700;
          font-family:'Plus Jakarta Sans',sans-serif;
          cursor:pointer; transition:opacity .2s;
          box-shadow:0 4px 14px rgba(29,53,40,.25);
        }
        .nt-btn-new:hover { opacity:.9; }

        /* Stats top */
        .nt-stats {
          display:grid; grid-template-columns:repeat(3,1fr);
          gap:14px; margin-bottom:18px;
          animation:fadeUp .3s .04s ease both;
        }
        .nt-stat {
          background:#fff; border-radius:14px;
          border:.5px solid rgba(29,53,40,.07);
          padding:16px 20px;
        }
        .nt-stat-val   { font-size:26px; font-weight:800; color:#1d3528; line-height:1; }
        .nt-stat-label { font-size:11px; color:#6b8070; margin-top:4px; font-weight:600; }

        /* Toolbar */
        .nt-toolbar {
          display:flex; gap:10px; margin-bottom:16px;
          animation:fadeUp .3s .08s ease both; flex-wrap:wrap;
        }
        .nt-search {
          display:flex; align-items:center; gap:9px;
          background:#fff; border:.5px solid rgba(29,53,40,.12);
          border-radius:11px; padding:10px 14px; flex:1; min-width:200px;
          transition:border-color .2s;
        }
        .nt-search:focus-within { border-color:#1d3528; }
        .nt-search input {
          border:none; outline:none; font-size:13px;
          font-family:'Plus Jakarta Sans',sans-serif;
          color:#1d3528; background:transparent; width:100%;
        }
        .nt-search input::placeholder { color:#9aab9f; }

        .nt-filter-wrap { position:relative; }
        .nt-filter-wrap .chev {
          position:absolute; right:10px; top:50%; transform:translateY(-50%);
          pointer-events:none; color:#9aab9f;
        }
        .nt-filter {
          appearance:none; border:.5px solid rgba(29,53,40,.12);
          border-radius:11px; padding:10px 32px 10px 14px;
          font-size:12px; font-weight:600; color:#1d3528;
          background:#fff; cursor:pointer; outline:none;
          font-family:'Plus Jakarta Sans',sans-serif;
          transition:border-color .2s;
        }
        .nt-filter:focus { border-color:#1d3528; }

        /* Table */
        .nt-table-wrap {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(29,53,40,.07);
          overflow:hidden; animation:fadeUp .3s .1s ease both;
        }
        .nt-table { width:100%; border-collapse:collapse; }
        .nt-table th {
          text-align:left; padding:13px 20px;
          font-size:10px; font-weight:700; color:#9aab9f;
          text-transform:uppercase; letter-spacing:.8px;
          border-bottom:.5px solid rgba(29,53,40,.07);
          background:#fafcfa;
        }
        .nt-table td {
          padding:13px 20px; font-size:13px; color:#1d3528;
          border-bottom:.5px solid rgba(29,53,40,.05);
          vertical-align:middle;
        }
        .nt-table tr:last-child td { border-bottom:none; }
        .nt-table tr:hover td { background:#f7faf7; }

        .nt-score {
          display:inline-flex; align-items:center; gap:6px;
          padding:4px 12px; border-radius:20px;
          font-size:13px; font-weight:800;
        }

        .nt-av {
          width:32px; height:32px; border-radius:50%;
          background:rgba(201,168,76,.15); border:1.5px solid rgba(201,168,76,.3);
          display:flex; align-items:center; justify-content:center;
          font-size:12px; font-weight:800; color:#C9A84C; flex-shrink:0;
        }

        .nt-empty {
          padding:60px 20px; text-align:center;
          color:#9aab9f; font-size:13px;
        }
        .sk { background:rgba(29,53,40,.07); border-radius:8px; animation:skPulse 1.5s ease-in-out infinite; }

        /* Modal */
        .nt-overlay {
          position:fixed; inset:0; background:rgba(0,0,0,.45);
          display:flex; align-items:center; justify-content:center;
          z-index:100; padding:20px; animation:fadeIn .2s ease;
        }
        .nt-modal {
          background:#fff; border-radius:20px;
          width:100%; max-width:460px; max-height:90vh; overflow-y:auto;
          box-shadow:0 20px 60px rgba(0,0,0,.2);
        }
        .nt-modal-hdr {
          display:flex; align-items:center; justify-content:space-between;
          padding:20px 24px; border-bottom:.5px solid rgba(29,53,40,.08);
        }
        .nt-modal-title { font-size:16px; font-weight:800; color:#1d3528; }
        .nt-modal-close {
          width:32px; height:32px; border-radius:50%;
          border:none; background:rgba(29,53,40,.06);
          cursor:pointer; display:flex; align-items:center; justify-content:center;
          color:#6b8070; transition:background .15s;
        }
        .nt-modal-close:hover { background:rgba(29,53,40,.12); }
        .nt-modal-body { padding:24px; }

        .nt-field { margin-bottom:16px; }
        .nt-label {
          font-size:10px; font-weight:700; color:#6b8070;
          text-transform:uppercase; letter-spacing:.6px;
          margin-bottom:6px; display:block;
        }
        .nt-input, .nt-select, .nt-textarea {
          width:100%; border:1.5px solid #e5e7eb; border-radius:10px;
          padding:10px 14px; font-size:13px; color:#1d3528;
          font-family:'Plus Jakarta Sans',sans-serif;
          outline:none; background:#fafafa;
          transition:border-color .2s, box-shadow .2s;
          appearance:none;
        }
        .nt-input:focus, .nt-select:focus, .nt-textarea:focus {
          border-color:#1d3528;
          box-shadow:0 0 0 3px rgba(29,53,40,.08);
          background:#fff;
        }
        .nt-input::placeholder, .nt-textarea::placeholder { color:#c5c5c5; }
        .nt-textarea { resize:vertical; min-height:72px; }
        .nt-select { cursor:pointer; padding-right:36px; }

        .nt-select-wrap { position:relative; }
        .nt-select-wrap .chev {
          position:absolute; right:12px; top:50%; transform:translateY(-50%);
          pointer-events:none; color:#9aab9f;
        }

        .nt-grid2 { display:grid; grid-template-columns:1fr 1fr; gap:14px; }

        /* Score preview */
        .nt-score-preview {
          margin-top:8px; padding:12px 16px; border-radius:10px;
          display:flex; align-items:center; justify-content:space-between;
          transition:all .2s;
        }
        .nt-score-preview-val { font-size:22px; font-weight:800; }
        .nt-score-preview-lbl { font-size:12px; font-weight:600; }

        .nt-error {
          background:#fef2f2; border:1px solid #fecaca;
          color:#ef4444; font-size:12px;
          padding:10px 14px; border-radius:8px; margin-bottom:14px;
        }

        .nt-modal-actions { display:flex; gap:10px; margin-top:20px; }
        .nt-btn-cancel {
          flex:1; height:42px; border-radius:10px;
          border:1.5px solid #e5e7eb; background:#fff;
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:600; color:#6b8070; cursor:pointer;
        }
        .nt-btn-save {
          flex:2; height:42px; border-radius:10px; border:none;
          background:linear-gradient(135deg,#1d3528,#2a4a36);
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:700; color:#fff; cursor:pointer;
          display:flex; align-items:center; justify-content:center; gap:7px;
          box-shadow:0 4px 14px rgba(29,53,40,.25); transition:opacity .2s;
        }
        .nt-btn-save:hover:not(:disabled) { opacity:.9; }
        .nt-btn-save:disabled { opacity:.6; cursor:not-allowed; }
      `}</style>

      <div className="nt">

        {/* Header */}
        <div className="nt-header">
          <div>
            <div className="nt-title">Calificaciones</div>
            <div className="nt-sub">Registro y seguimiento de notas</div>
          </div>
          <button className="nt-btn-new" onClick={() => { setShowModal(true); setError('') }}>
            <Plus size={15} /> Registrar nota
          </button>
        </div>

        {/* Stats */}
        <div className="nt-stats">
          {[
            { label: 'Total registros',  val: loading ? '...' : filtered.length },
            { label: 'Promedio general', val: loading ? '...' : avgScore },
            { label: 'Período activo',   val: loading ? '...' : (periods.find(p => p.is_active)?.name ?? '—') },
          ].map(s => (
            <div key={s.label} className="nt-stat">
              <div className="nt-stat-val">{s.val}</div>
              <div className="nt-stat-label">{s.label}</div>
            </div>
          ))}
        </div>

        {/* Toolbar */}
        <div className="nt-toolbar">
          <div className="nt-search">
            <Search size={15} color="#9aab9f" />
            <input
              placeholder="Buscar por estudiante o materia..."
              value={search}
              onChange={e => setSearch(e.target.value)}
            />
          </div>

          <div className="nt-filter-wrap">
            <select className="nt-filter" value={filterPeriod}
              onChange={e => setFilterPeriod(e.target.value)}>
              <option value="">Todos los períodos</option>
              {periods.map(p => <option key={p.id} value={p.id}>{p.name}</option>)}
            </select>
            <ChevronDown size={13} className="chev" />
          </div>

          <div className="nt-filter-wrap">
            <select className="nt-filter" value={filterSubject}
              onChange={e => setFilterSubject(e.target.value)}>
              <option value="">Todas las materias</option>
              {subjects.map(s => <option key={s.id} value={s.id}>{s.name}</option>)}
            </select>
            <ChevronDown size={13} className="chev" />
          </div>
        </div>

        {/* Tabla */}
        <div className="nt-table-wrap">
          {loading ? (
            <div style={{ padding:24, display:'flex', flexDirection:'column', gap:12 }}>
              {[1,2,3,4].map(i => <div key={i} className="sk" style={{ height:48 }} />)}
            </div>
          ) : filtered.length === 0 ? (
            <div className="nt-empty">
              <ClipboardList size={36} color="#d1d9d4" style={{ marginBottom:10 }} />
              <div>{search ? 'Sin resultados' : 'No hay calificaciones registradas aún'}</div>
            </div>
          ) : (
            <table className="nt-table">
              <thead>
                <tr>
                  <th>Estudiante</th>
                  <th>Materia</th>
                  <th>Período</th>
                  <th>Nota</th>
                  <th>Desempeño</th>
                  <th>Observaciones</th>
                  <th>Fecha</th>
                </tr>
              </thead>
              <tbody>
                {filtered.map(g => {
                  const sc = getScoreColor(g.score)
                  return (
                    <tr key={g.id}>
                      <td>
                        <div style={{ display:'flex', alignItems:'center', gap:9 }}>
                          <div className="nt-av">{g.student.user.name[0]}</div>
                          <span style={{ fontWeight:600 }}>{g.student.user.name}</span>
                        </div>
                      </td>
                      <td style={{ color:'#6b8070' }}>{g.subject.name}</td>
                      <td style={{ color:'#6b8070', fontSize:12 }}>{g.period.name}</td>
                      <td>
                        <span className="nt-score" style={{ color:sc.color, background:sc.bg }}>
                          {g.score.toFixed(1)}
                        </span>
                      </td>
                      <td style={{ fontSize:12, color:sc.color, fontWeight:600 }}>
                        {getScoreLabel(g.score)}
                      </td>
                      <td style={{ color:'#9aab9f', fontSize:12 }}>{g.notes ?? '—'}</td>
                      <td style={{ color:'#9aab9f', fontSize:12 }}>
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

      {/* Modal */}
      {showModal && (
        <div className="nt-overlay" onClick={e => { if (e.target === e.currentTarget) setShowModal(false) }}>
          <div className="nt-modal">
            <div className="nt-modal-hdr">
              <div className="nt-modal-title">Registrar calificación</div>
              <button className="nt-modal-close" onClick={() => setShowModal(false)}>
                <X size={15} />
              </button>
            </div>
            <div className="nt-modal-body">

              {error && <div className="nt-error">{error}</div>}

              <div className="nt-field">
                <label className="nt-label">Estudiante</label>
                <div className="nt-select-wrap">
                  <select className="nt-select" value={form.student_id}
                    onChange={e => set('student_id', e.target.value)}>
                    <option value="">Selecciona un estudiante...</option>
                    {students.map(s => (
                      <option key={s.id} value={s.id}>{s.user.name}</option>
                    ))}
                  </select>
                  <ChevronDown size={13} className="chev" />
                </div>
              </div>

              <div className="nt-grid2">
                <div className="nt-field">
                  <label className="nt-label">Materia</label>
                  <div className="nt-select-wrap">
                    <select className="nt-select" value={form.subject_id}
                      onChange={e => set('subject_id', e.target.value)}>
                      <option value="">Selecciona...</option>
                      {subjects.map(s => (
                        <option key={s.id} value={s.id}>{s.name}</option>
                      ))}
                    </select>
                    <ChevronDown size={13} className="chev" />
                  </div>
                </div>
                <div className="nt-field">
                  <label className="nt-label">Período</label>
                  <div className="nt-select-wrap">
                    <select className="nt-select" value={form.period_id}
                      onChange={e => set('period_id', e.target.value)}>
                      <option value="">Selecciona...</option>
                      {periods.map(p => (
                        <option key={p.id} value={p.id}>{p.name}</option>
                      ))}
                    </select>
                    <ChevronDown size={13} className="chev" />
                  </div>
                </div>
              </div>

              <div className="nt-field">
                <label className="nt-label">Nota (0 — 10)</label>
                <input
                  className="nt-input"
                  type="number" min="0" max="10" step="0.1"
                  placeholder="Ej: 4.5"
                  value={form.score}
                  onChange={e => set('score', e.target.value)}
                />
                {form.score && !isNaN(parseFloat(form.score)) && (() => {
                  const sc = getScoreColor(parseFloat(form.score))
                  return (
                    <div className="nt-score-preview" style={{ background: sc.bg }}>
                      <span className="nt-score-preview-lbl" style={{ color: sc.color }}>
                        {getScoreLabel(parseFloat(form.score))}
                      </span>
                      <span className="nt-score-preview-val" style={{ color: sc.color }}>
                        {parseFloat(form.score).toFixed(1)}
                      </span>
                    </div>
                  )
                })()}
              </div>

              <div className="nt-field">
                <label className="nt-label">Observaciones</label>
                <textarea
                  className="nt-textarea"
                  placeholder="Opcional — comentarios sobre el desempeño..."
                  value={form.notes}
                  onChange={e => set('notes', e.target.value)}
                />
              </div>

              <div className="nt-modal-actions">
                <button className="nt-btn-cancel" onClick={() => setShowModal(false)}>Cancelar</button>
                <button className="nt-btn-save" disabled={saving} onClick={handleSave}>
                  {saving
                    ? <><Loader2 size={14} className="spin" /> Guardando...</>
                    : <><Plus size={14} /> Registrar nota</>
                  }
                </button>
              </div>

            </div>
          </div>
        </div>
      )}
    </>
  )
}