'use client'

import { useEffect, useState } from 'react'
import { apiClient } from '@/lib/api/client'
import { toast } from 'sonner'
import {
  Search, Plus, X, Loader2, GraduationCap,
  ChevronDown,
} from 'lucide-react'

interface Course {
  id:      string
  subject: { id: string; name: string }
  group:   { id: string; name: string }
  academic_period: { id: string; name: string; is_active: boolean }
}

interface Student {
  id:   string
  user: { id: string; name: string }
}

interface Period {
  id: string; name: string; is_active: boolean
}

interface GradeEntry {
  id:      string
  student: { id: string; user: { name: string } }
  subject: { id: string; name: string }
  period:  { id: string; name: string }
  score:   number
  notes?:  string
  created_at: string
}

export default function CalificacionesDocentePage() {
  const [grades,    setGrades]    = useState<GradeEntry[]>([])
  const [courses,   setCourses]   = useState<Course[]>([])
  const [students,  setStudents]  = useState<Student[]>([])
  const [periods,   setPeriods]   = useState<Period[]>([])
  const [loading,   setLoading]   = useState(true)
  const [search,    setSearch]    = useState('')
  const [showModal, setShowModal] = useState(false)
  const [saving,    setSaving]    = useState(false)
  const [error,     setError]     = useState('')

  const [filterPeriod, setFilterPeriod] = useState('')

  const [form, setForm] = useState({
    student_id: '', subject_id: '', period_id: '',
    score: '', notes: '',
  })
  const set = (k: string, v: string) => setForm(p => ({ ...p, [k]: v }))

  const load = async () => {
    setLoading(true)
    try {
      const [grRes, cRes, stRes, perRes] = await Promise.all([
        apiClient.get('/grades/').catch(() => ({ data: [] })),
        apiClient.get('/academic/courses/').catch(() => ({ data: [] })),
        apiClient.get('/students/').catch(() => ({ data: [] })),
        apiClient.get('/academic/periods/').catch(() => ({ data: [] })),
      ])
      setGrades(grRes.data as GradeEntry[])
      setCourses(cRes.data as Course[])
      setStudents(stRes.data as Student[])
      setPeriods(perRes.data as Period[])
      const active = (perRes.data as Period[]).find(p => p.is_active)
      if (active) setFilterPeriod(active.id)
    } catch { } finally { setLoading(false) }
  }

  useEffect(() => { load() }, [])

  const filtered = grades.filter(g => {
    const matchSearch  = g.student.user.name.toLowerCase().includes(search.toLowerCase()) ||
                         g.subject.name.toLowerCase().includes(search.toLowerCase())
    const matchPeriod  = !filterPeriod || g.period.id === filterPeriod
    return matchSearch && matchPeriod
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
      toast.success('Calificación guardada')
      setShowModal(false)
      setForm({ student_id:'', subject_id:'', period_id:'', score:'', notes:'' })
      load()
    } catch (err: unknown) {
      const e = err as { response?: { data?: { error?: string } } }
      setError(e.response?.data?.error || 'Error al guardar')
    } finally { setSaving(false) }
  }

  const activeCourses = courses.filter(c => c.academic_period?.is_active)

  return (
    <>
      <style>{`
        @keyframes fadeUp  { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }
        @keyframes fadeIn  { from{opacity:0} to{opacity:1} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }
        @keyframes spin    { to{transform:rotate(360deg)} }
        .spin { animation:spin 1s linear infinite; }

        .dcal { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; }

        .dcal-header {
          display:flex; align-items:flex-start; justify-content:space-between;
          margin-bottom:24px;
        }
        .dcal-title { font-size:22px; font-weight:800; color:#0f2744; }
        .dcal-sub   { font-size:12px; color:#5a7a9a; margin-top:3px; }

        .dcal-btn-new {
          display:flex; align-items:center; gap:7px;
          padding:10px 18px; border-radius:11px; border:none;
          background:linear-gradient(135deg,#0f2744,#1e3a5f);
          color:#fff; font-size:13px; font-weight:700;
          font-family:'Plus Jakarta Sans',sans-serif;
          cursor:pointer; transition:opacity .2s;
          box-shadow:0 4px 14px rgba(15,39,68,.25);
        }
        .dcal-btn-new:hover { opacity:.9; }

        .dcal-stats {
          display:grid; grid-template-columns:repeat(3,1fr);
          gap:14px; margin-bottom:18px;
          animation:fadeUp .3s .04s ease both;
        }
        .dcal-stat {
          background:#fff; border-radius:14px;
          border:.5px solid rgba(15,39,68,.07);
          padding:16px 20px;
        }
        .dcal-stat-val   { font-size:26px; font-weight:800; color:#0f2744; line-height:1; }
        .dcal-stat-label { font-size:11px; color:#5a7a9a; margin-top:4px; font-weight:600; }

        .dcal-toolbar {
          display:flex; gap:10px; margin-bottom:16px;
          animation:fadeUp .3s .08s ease both; flex-wrap:wrap;
        }
        .dcal-search {
          display:flex; align-items:center; gap:9px;
          background:#fff; border:.5px solid rgba(15,39,68,.12);
          border-radius:11px; padding:10px 14px; flex:1; min-width:200px;
          transition:border-color .2s;
        }
        .dcal-search:focus-within { border-color:#3b82f6; }
        .dcal-search input {
          border:none; outline:none; font-size:13px;
          font-family:'Plus Jakarta Sans',sans-serif;
          color:#0f2744; background:transparent; width:100%;
        }
        .dcal-search input::placeholder { color:#9ab0c4; }

        .dcal-filter-wrap { position:relative; }
        .dcal-filter-wrap .chev {
          position:absolute; right:10px; top:50%; transform:translateY(-50%);
          pointer-events:none; color:#9ab0c4;
        }
        .dcal-filter {
          appearance:none; border:.5px solid rgba(15,39,68,.12);
          border-radius:11px; padding:10px 32px 10px 14px;
          font-size:12px; font-weight:600; color:#0f2744;
          background:#fff; cursor:pointer; outline:none;
          font-family:'Plus Jakarta Sans',sans-serif;
        }

        .dcal-table-wrap {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(15,39,68,.07);
          overflow:hidden; animation:fadeUp .3s .1s ease both;
        }
        .dcal-table { width:100%; border-collapse:collapse; }
        .dcal-table th {
          text-align:left; padding:13px 20px;
          font-size:10px; font-weight:700; color:#9ab0c4;
          text-transform:uppercase; letter-spacing:.8px;
          border-bottom:.5px solid rgba(15,39,68,.07);
          background:#f8faff;
        }
        .dcal-table td {
          padding:13px 20px; font-size:13px; color:#0f2744;
          border-bottom:.5px solid rgba(15,39,68,.05);
          vertical-align:middle;
        }
        .dcal-table tr:last-child td { border-bottom:none; }
        .dcal-table tr:hover td { background:#f8faff; }

        .dcal-score {
          display:inline-flex; align-items:center;
          padding:4px 12px; border-radius:20px;
          font-size:13px; font-weight:800;
        }
        .dcal-av {
          width:32px; height:32px; border-radius:50%;
          background:rgba(59,130,246,.1); border:1.5px solid rgba(59,130,246,.25);
          display:flex; align-items:center; justify-content:center;
          font-size:12px; font-weight:800; color:#3b82f6; flex-shrink:0;
        }
        .dcal-empty {
          padding:60px 20px; text-align:center;
          color:#9ab0c4; font-size:13px;
        }
        .sk { background:rgba(15,39,68,.07); border-radius:8px; animation:skPulse 1.5s ease-in-out infinite; }

        /* Modal */
        .dcal-overlay {
          position:fixed; inset:0; background:rgba(0,0,0,.45);
          display:flex; align-items:center; justify-content:center;
          z-index:100; padding:20px; animation:fadeIn .2s ease;
        }
        .dcal-modal {
          background:#fff; border-radius:20px;
          width:100%; max-width:460px; max-height:90vh; overflow-y:auto;
          box-shadow:0 20px 60px rgba(0,0,0,.2);
        }
        .dcal-modal-hdr {
          display:flex; align-items:center; justify-content:space-between;
          padding:20px 24px; border-bottom:.5px solid rgba(15,39,68,.08);
        }
        .dcal-modal-title { font-size:16px; font-weight:800; color:#0f2744; }
        .dcal-modal-close {
          width:32px; height:32px; border-radius:50%;
          border:none; background:rgba(15,39,68,.06);
          cursor:pointer; display:flex; align-items:center; justify-content:center;
          color:#5a7a9a; transition:background .15s;
        }
        .dcal-modal-close:hover { background:rgba(15,39,68,.12); }
        .dcal-modal-body { padding:24px; }

        .dcal-field { margin-bottom:16px; }
        .dcal-label {
          font-size:10px; font-weight:700; color:#5a7a9a;
          text-transform:uppercase; letter-spacing:.6px;
          margin-bottom:6px; display:block;
        }
        .dcal-input, .dcal-select, .dcal-textarea {
          width:100%; border:1.5px solid #e5e7eb; border-radius:10px;
          padding:10px 14px; font-size:13px; color:#0f2744;
          font-family:'Plus Jakarta Sans',sans-serif;
          outline:none; background:#fafafa;
          transition:border-color .2s, box-shadow .2s;
          appearance:none;
        }
        .dcal-input:focus, .dcal-select:focus, .dcal-textarea:focus {
          border-color:#3b82f6;
          box-shadow:0 0 0 3px rgba(59,130,246,.08);
          background:#fff;
        }
        .dcal-input::placeholder, .dcal-textarea::placeholder { color:#c5c5c5; }
        .dcal-textarea { resize:vertical; min-height:72px; }
        .dcal-select { cursor:pointer; padding-right:36px; }

        .dcal-select-wrap { position:relative; }
        .dcal-select-wrap .chev {
          position:absolute; right:12px; top:50%; transform:translateY(-50%);
          pointer-events:none; color:#9ab0c4;
        }
        .dcal-grid2 { display:grid; grid-template-columns:1fr 1fr; gap:14px; }

        .dcal-score-preview {
          margin-top:8px; padding:12px 16px; border-radius:10px;
          display:flex; align-items:center; justify-content:space-between;
          transition:all .2s;
        }
        .dcal-score-preview-val { font-size:22px; font-weight:800; }
        .dcal-score-preview-lbl { font-size:12px; font-weight:600; }

        .dcal-error {
          background:#fef2f2; border:1px solid #fecaca;
          color:#ef4444; font-size:12px;
          padding:10px 14px; border-radius:8px; margin-bottom:14px;
        }
        .dcal-modal-actions { display:flex; gap:10px; margin-top:20px; }
        .dcal-btn-cancel {
          flex:1; height:42px; border-radius:10px;
          border:1.5px solid #e5e7eb; background:#fff;
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:600; color:#5a7a9a; cursor:pointer;
        }
        .dcal-btn-save {
          flex:2; height:42px; border-radius:10px; border:none;
          background:linear-gradient(135deg,#0f2744,#1e3a5f);
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:700; color:#fff; cursor:pointer;
          display:flex; align-items:center; justify-content:center; gap:7px;
          box-shadow:0 4px 14px rgba(15,39,68,.25); transition:opacity .2s;
        }
        .dcal-btn-save:hover:not(:disabled) { opacity:.9; }
        .dcal-btn-save:disabled { opacity:.6; cursor:not-allowed; }
      `}</style>

      <div className="dcal">

        {/* Header */}
        <div className="dcal-header">
          <div>
            <div className="dcal-title">Calificaciones</div>
            <div className="dcal-sub">Registro de notas de tus estudiantes</div>
          </div>
          <button className="dcal-btn-new" onClick={() => { setShowModal(true); setError('') }}>
            <Plus size={15} /> Registrar nota
          </button>
        </div>

        {/* Stats */}
        <div className="dcal-stats">
          {[
            { label: 'Total registros',  val: loading ? '...' : filtered.length },
            { label: 'Promedio general', val: loading ? '...' : avgScore        },
            { label: 'Período activo',   val: loading ? '...' : (periods.find(p => p.is_active)?.name ?? '—') },
          ].map(s => (
            <div key={s.label} className="dcal-stat">
              <div className="dcal-stat-val">{s.val}</div>
              <div className="dcal-stat-label">{s.label}</div>
            </div>
          ))}
        </div>

        {/* Toolbar */}
        <div className="dcal-toolbar">
          <div className="dcal-search">
            <Search size={15} color="#9ab0c4" />
            <input
              placeholder="Buscar por estudiante o materia..."
              value={search}
              onChange={e => setSearch(e.target.value)}
            />
          </div>
          <div className="dcal-filter-wrap">
            <select className="dcal-filter" value={filterPeriod}
              onChange={e => setFilterPeriod(e.target.value)}>
              <option value="">Todos los períodos</option>
              {periods.map(p => <option key={p.id} value={p.id}>{p.name}</option>)}
            </select>
            <ChevronDown size={13} className="chev" />
          </div>
        </div>

        {/* Tabla */}
        <div className="dcal-table-wrap">
          {loading ? (
            <div style={{ padding:24, display:'flex', flexDirection:'column', gap:12 }}>
              {[1,2,3,4].map(i => <div key={i} className="sk" style={{ height:48 }} />)}
            </div>
          ) : filtered.length === 0 ? (
            <div className="dcal-empty">
              <GraduationCap size={36} color="#c5d5e4" style={{ marginBottom:10 }} />
              <div>{search ? 'Sin resultados' : 'No hay calificaciones registradas aún'}</div>
            </div>
          ) : (
            <table className="dcal-table">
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
                          <div className="dcal-av">{g.student.user.name[0]}</div>
                          <span style={{ fontWeight:600 }}>{g.student.user.name}</span>
                        </div>
                      </td>
                      <td style={{ color:'#5a7a9a' }}>{g.subject.name}</td>
                      <td style={{ color:'#5a7a9a', fontSize:12 }}>{g.period.name}</td>
                      <td>
                        <span className="dcal-score" style={{ color:sc.color, background:sc.bg }}>
                          {g.score.toFixed(1)}
                        </span>
                      </td>
                      <td style={{ fontSize:12, color:sc.color, fontWeight:600 }}>
                        {getScoreLabel(g.score)}
                      </td>
                      <td style={{ color:'#9ab0c4', fontSize:12 }}>{g.notes ?? '—'}</td>
                      <td style={{ color:'#9ab0c4', fontSize:12 }}>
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
        <div className="dcal-overlay" onClick={e => { if (e.target === e.currentTarget) setShowModal(false) }}>
          <div className="dcal-modal">
            <div className="dcal-modal-hdr">
              <div className="dcal-modal-title">Registrar calificación</div>
              <button className="dcal-modal-close" onClick={() => setShowModal(false)}>
                <X size={15} />
              </button>
            </div>
            <div className="dcal-modal-body">

              {error && <div className="dcal-error">{error}</div>}

              <div className="dcal-field">
                <label className="dcal-label">Estudiante</label>
                <div className="dcal-select-wrap">
                  <select className="dcal-select" value={form.student_id}
                    onChange={e => set('student_id', e.target.value)}>
                    <option value="">Selecciona un estudiante...</option>
                    {students.map(s => (
                      <option key={s.id} value={s.id}>{s.user.name}</option>
                    ))}
                  </select>
                  <ChevronDown size={13} className="chev" />
                </div>
              </div>

              <div className="dcal-grid2">
                <div className="dcal-field">
                  <label className="dcal-label">Materia</label>
                  <div className="dcal-select-wrap">
                    <select className="dcal-select" value={form.subject_id}
                      onChange={e => set('subject_id', e.target.value)}>
                      <option value="">Selecciona...</option>
                      {activeCourses.map(c => (
                        <option key={c.id} value={c.subject.id}>{c.subject.name}</option>
                      ))}
                    </select>
                    <ChevronDown size={13} className="chev" />
                  </div>
                </div>
                <div className="dcal-field">
                  <label className="dcal-label">Período</label>
                  <div className="dcal-select-wrap">
                    <select className="dcal-select" value={form.period_id}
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

              <div className="dcal-field">
                <label className="dcal-label">Nota (0 — 10)</label>
                <input
                  className="dcal-input"
                  type="number" min="0" max="10" step="0.1"
                  placeholder="Ej: 4.5"
                  value={form.score}
                  onChange={e => set('score', e.target.value)}
                />
                {form.score && !isNaN(parseFloat(form.score)) && (() => {
                  const sc = getScoreColor(parseFloat(form.score))
                  return (
                    <div className="dcal-score-preview" style={{ background: sc.bg }}>
                      <span className="dcal-score-preview-lbl" style={{ color: sc.color }}>
                        {getScoreLabel(parseFloat(form.score))}
                      </span>
                      <span className="dcal-score-preview-val" style={{ color: sc.color }}>
                        {parseFloat(form.score).toFixed(1)}
                      </span>
                    </div>
                  )
                })()}
              </div>

              <div className="dcal-field">
                <label className="dcal-label">Observaciones</label>
                <textarea
                  className="dcal-textarea"
                  placeholder="Opcional..."
                  value={form.notes}
                  onChange={e => set('notes', e.target.value)}
                />
              </div>

              <div className="dcal-modal-actions">
                <button className="dcal-btn-cancel" onClick={() => setShowModal(false)}>Cancelar</button>
                <button className="dcal-btn-save" disabled={saving} onClick={handleSave}>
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