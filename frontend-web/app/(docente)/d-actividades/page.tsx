'use client'

import { useEffect, useState } from 'react'
import { apiClient } from '@/lib/api/client'
import { toast } from 'sonner'
import {
  Search, Plus, X, Loader2, ClipboardList,
  ChevronDown, FileText,
} from 'lucide-react'

interface Course {
  id:      string
  subject: { id: string; name: string }
  group:   { id: string; name: string }
  academic_period: { id: string; name: string; is_active: boolean }
}

interface CourseWeek {
  id:          string
  course_id:   string
  week_number: number
  title:       string
  is_enabled:  boolean
}

interface Activity {
  id:            string
  title:         string
  type:          'FORM' | 'PDF' | 'FORUM'
  is_graded:     boolean
  opens_at:      string
  closes_at:     string
  course_week:   { id: string; week_number: number; course_id: string }
  created_at:    string
}

const TYPE_LABELS = { FORM: 'Formulario', PDF: 'PDF', FORUM: 'Foro' }
const TYPE_COLORS = {
  FORM:  { color: '#3b82f6', bg: 'rgba(59,130,246,.1)'  },
  PDF:   { color: '#ef4444', bg: 'rgba(239,68,68,.1)'   },
  FORUM: { color: '#8b5cf6', bg: 'rgba(139,92,246,.1)'  },
}

export default function ActividadesPage() {
  const [courses,    setCourses]    = useState<Course[]>([])
  const [weeks,      setWeeks]      = useState<CourseWeek[]>([])
  const [activities, setActivities] = useState<Activity[]>([])
  const [loading,    setLoading]    = useState(true)
  const [search,     setSearch]     = useState('')
  const [showModal,  setShowModal]  = useState(false)
  const [saving,     setSaving]     = useState(false)
  const [error,      setError]      = useState('')

  const [filterCourse, setFilterCourse] = useState('')

  const [form, setForm] = useState({
    title:        '',
    type:         'PDF' as 'FORM' | 'PDF' | 'FORUM',
    is_graded:    true,
    opens_at:     '',
    closes_at:    '',
    course_id:    '',
    week_number:  '1',
    instructions: '',
  })
  const set = (k: string, v: string | boolean) => setForm(p => ({ ...p, [k]: v }))

  const load = async () => {
    setLoading(true)
    try {
      const [cRes, aRes] = await Promise.all([
        apiClient.get('/academic/courses/').catch(() => ({ data: [] })),
        apiClient.get('/lms/activities/').catch(() => ({ data: [] })),
      ])
      setCourses(cRes.data as Course[])
      setActivities(aRes.data as Activity[])
    } catch { } finally { setLoading(false) }
  }

  useEffect(() => { load() }, [])

  // Cargar semanas cuando se selecciona un curso en el modal
  useEffect(() => {
    if (!form.course_id) { setWeeks([]); return }
    apiClient.get(`/lms/weeks/?course_id=${form.course_id}`)
      .then(r => setWeeks(r.data as CourseWeek[]))
      .catch(() => setWeeks([]))
  }, [form.course_id])

  const filtered = activities.filter(a => {
    const matchSearch = a.title.toLowerCase().includes(search.toLowerCase())
    const matchCourse = !filterCourse || a.course_week?.course_id === filterCourse
    return matchSearch && matchCourse
  })

  const handleSave = async () => {
    if (!form.title || !form.course_id || !form.opens_at || !form.closes_at) {
      setError('Título, curso y fechas son obligatorios'); return
    }
    setSaving(true); setError('')
    try {
      // Primero obtener o crear la semana
      let weekId = ''
      const existingWeek = weeks.find(w => w.week_number === parseInt(form.week_number))
      if (existingWeek) {
        weekId = existingWeek.id
      } else {
        const wRes = await apiClient.post('/lms/weeks/', {
          course_id:   form.course_id,
          week_number: parseInt(form.week_number),
          title:       `Semana ${form.week_number}`,
          is_enabled:  true,
        })
        weekId = (wRes.data as { id: string }).id
      }

      await apiClient.post('/lms/activities/', {
        title:         form.title,
        type:          form.type,
        is_graded:     form.is_graded,
        opens_at:      new Date(form.opens_at).toISOString(),
        closes_at:     new Date(form.closes_at).toISOString(),
        course_week_id: weekId,
        instructions:  form.instructions || null,
      })

      toast.success('Actividad creada')
      setShowModal(false)
      setForm({
        title:'', type:'PDF', is_graded:true,
        opens_at:'', closes_at:'', course_id:'',
        week_number:'1', instructions:'',
      })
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

        .act { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; }

        .act-header {
          display:flex; align-items:flex-start; justify-content:space-between;
          margin-bottom:24px;
        }
        .act-title { font-size:22px; font-weight:800; color:#0f2744; }
        .act-sub   { font-size:12px; color:#5a7a9a; margin-top:3px; }

        .act-btn-new {
          display:flex; align-items:center; gap:7px;
          padding:10px 18px; border-radius:11px; border:none;
          background:linear-gradient(135deg,#0f2744,#1e3a5f);
          color:#fff; font-size:13px; font-weight:700;
          font-family:'Plus Jakarta Sans',sans-serif;
          cursor:pointer; transition:opacity .2s;
          box-shadow:0 4px 14px rgba(15,39,68,.25);
        }
        .act-btn-new:hover { opacity:.9; }

        .act-toolbar {
          display:flex; gap:10px; margin-bottom:16px;
          animation:fadeUp .3s .05s ease both; flex-wrap:wrap;
        }
        .act-search {
          display:flex; align-items:center; gap:9px;
          background:#fff; border:.5px solid rgba(15,39,68,.12);
          border-radius:11px; padding:10px 14px; flex:1; min-width:200px;
          transition:border-color .2s;
        }
        .act-search:focus-within { border-color:#3b82f6; }
        .act-search input {
          border:none; outline:none; font-size:13px;
          font-family:'Plus Jakarta Sans',sans-serif;
          color:#0f2744; background:transparent; width:100%;
        }
        .act-search input::placeholder { color:#9ab0c4; }

        .act-filter-wrap { position:relative; }
        .act-filter-wrap .chev {
          position:absolute; right:10px; top:50%; transform:translateY(-50%);
          pointer-events:none; color:#9ab0c4;
        }
        .act-filter {
          appearance:none; border:.5px solid rgba(15,39,68,.12);
          border-radius:11px; padding:10px 32px 10px 14px;
          font-size:12px; font-weight:600; color:#0f2744;
          background:#fff; cursor:pointer; outline:none;
          font-family:'Plus Jakarta Sans',sans-serif;
        }

        .act-table-wrap {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(15,39,68,.07);
          overflow:hidden; animation:fadeUp .3s .1s ease both;
        }
        .act-table { width:100%; border-collapse:collapse; }
        .act-table th {
          text-align:left; padding:13px 20px;
          font-size:10px; font-weight:700; color:#9ab0c4;
          text-transform:uppercase; letter-spacing:.8px;
          border-bottom:.5px solid rgba(15,39,68,.07);
          background:#f8faff;
        }
        .act-table td {
          padding:13px 20px; font-size:13px; color:#0f2744;
          border-bottom:.5px solid rgba(15,39,68,.05);
          vertical-align:middle;
        }
        .act-table tr:last-child td { border-bottom:none; }
        .act-table tr:hover td { background:#f8faff; }

        .act-badge {
          display:inline-flex; align-items:center;
          padding:3px 10px; border-radius:20px;
          font-size:11px; font-weight:700;
        }

        .act-empty {
          padding:60px 20px; text-align:center;
          color:#9ab0c4; font-size:13px;
        }
        .sk { background:rgba(15,39,68,.07); border-radius:8px; animation:skPulse 1.5s ease-in-out infinite; }

        /* Modal */
        .act-overlay {
          position:fixed; inset:0; background:rgba(0,0,0,.45);
          display:flex; align-items:center; justify-content:center;
          z-index:100; padding:20px; animation:fadeIn .2s ease;
        }
        .act-modal {
          background:#fff; border-radius:20px;
          width:100%; max-width:520px; max-height:90vh; overflow-y:auto;
          box-shadow:0 20px 60px rgba(0,0,0,.2);
        }
        .act-modal-hdr {
          display:flex; align-items:center; justify-content:space-between;
          padding:20px 24px; border-bottom:.5px solid rgba(15,39,68,.08);
        }
        .act-modal-title { font-size:16px; font-weight:800; color:#0f2744; }
        .act-modal-close {
          width:32px; height:32px; border-radius:50%;
          border:none; background:rgba(15,39,68,.06);
          cursor:pointer; display:flex; align-items:center; justify-content:center;
          color:#5a7a9a; transition:background .15s;
        }
        .act-modal-close:hover { background:rgba(15,39,68,.12); }
        .act-modal-body { padding:24px; }

        .act-field { margin-bottom:16px; }
        .act-label {
          font-size:10px; font-weight:700; color:#5a7a9a;
          text-transform:uppercase; letter-spacing:.6px;
          margin-bottom:6px; display:block;
        }
        .act-input, .act-select, .act-textarea {
          width:100%; border:1.5px solid #e5e7eb; border-radius:10px;
          padding:10px 14px; font-size:13px; color:#0f2744;
          font-family:'Plus Jakarta Sans',sans-serif;
          outline:none; background:#fafafa;
          transition:border-color .2s, box-shadow .2s;
          appearance:none;
        }
        .act-input:focus, .act-select:focus, .act-textarea:focus {
          border-color:#3b82f6;
          box-shadow:0 0 0 3px rgba(59,130,246,.08);
          background:#fff;
        }
        .act-input::placeholder, .act-textarea::placeholder { color:#c5c5c5; }
        .act-textarea { resize:vertical; min-height:72px; }
        .act-select { cursor:pointer; padding-right:36px; }

        .act-select-wrap { position:relative; }
        .act-select-wrap .chev {
          position:absolute; right:12px; top:50%; transform:translateY(-50%);
          pointer-events:none; color:#9ab0c4;
        }

        .act-grid2 { display:grid; grid-template-columns:1fr 1fr; gap:14px; }

        /* Tipo selector */
        .act-type-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:8px; }
        .act-type-btn {
          display:flex; flex-direction:column; align-items:center; gap:6px;
          padding:12px 8px; border-radius:11px; cursor:pointer;
          border:1.5px solid #e5e7eb; background:#fafafa;
          font-size:11px; font-weight:600; color:#5a7a9a;
          transition:all .15s;
        }
        .act-type-btn.sel { border-color:#3b82f6; background:rgba(59,130,246,.07); color:#3b82f6; }

        /* Graded toggle */
        .act-toggle-row {
          display:flex; align-items:center; justify-content:space-between;
          padding:10px 14px; border-radius:10px;
          border:1.5px solid #e5e7eb; background:#fafafa;
          cursor:pointer; transition:all .15s;
        }
        .act-toggle-row.on { border-color:#3b82f6; background:rgba(59,130,246,.05); }
        .act-toggle-label { font-size:13px; font-weight:600; color:#0f2744; }
        .act-toggle {
          width:36px; height:20px; border-radius:20px;
          background:#e5e7eb; position:relative; transition:background .2s;
        }
        .act-toggle.on { background:#3b82f6; }
        .act-toggle::after {
          content:''; position:absolute; top:3px; left:3px;
          width:14px; height:14px; border-radius:50%;
          background:#fff; transition:transform .2s;
        }
        .act-toggle.on::after { transform:translateX(16px); }
        .act-toggle::after { transition:transform .3s cubic-bezier(.34,1.4,.64,1), width .15s; }
        .act-toggle-row:active .act-toggle::after { width:17px; }
        .act-toggle-row.on:active .act-toggle.on::after { transform:translateX(13px); }

        .act-error {
          background:#fef2f2; border:1px solid #fecaca;
          color:#ef4444; font-size:12px;
          padding:10px 14px; border-radius:8px; margin-bottom:14px;
        }

        .act-modal-actions { display:flex; gap:10px; margin-top:20px; }
        .act-btn-cancel {
          flex:1; height:42px; border-radius:10px;
          border:1.5px solid #e5e7eb; background:#fff;
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:600; color:#5a7a9a; cursor:pointer;
        }
        .act-btn-save {
          flex:2; height:42px; border-radius:10px; border:none;
          background:linear-gradient(135deg,#0f2744,#1e3a5f);
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:700; color:#fff; cursor:pointer;
          display:flex; align-items:center; justify-content:center; gap:7px;
          box-shadow:0 4px 14px rgba(15,39,68,.25); transition:opacity .2s;
        }
        .act-btn-save:hover:not(:disabled) { opacity:.9; }
        .act-btn-save:disabled { opacity:.6; cursor:not-allowed; }
      `}</style>

      <div className="act">

        {/* Header */}
        <div className="act-header">
          <div>
            <div className="act-title">Actividades</div>
            <div className="act-sub">
              {loading ? '...' : `${filtered.length} actividad${filtered.length !== 1 ? 'es' : ''}`}
            </div>
          </div>
          <button className="act-btn-new" onClick={() => { setShowModal(true); setError('') }}>
            <Plus size={15} /> Nueva actividad
          </button>
        </div>

        {/* Toolbar */}
        <div className="act-toolbar">
          <div className="act-search">
            <Search size={15} color="#9ab0c4" />
            <input
              placeholder="Buscar actividades..."
              value={search}
              onChange={e => setSearch(e.target.value)}
            />
          </div>
          <div className="act-filter-wrap">
            <select className="act-filter" value={filterCourse}
              onChange={e => setFilterCourse(e.target.value)}>
              <option value="">Todos los cursos</option>
              {courses.map(c => (
                <option key={c.id} value={c.id}>{c.subject?.name} — {c.group?.name}</option>
              ))}
            </select>
            <ChevronDown size={13} className="chev" />
          </div>
        </div>

        {/* Tabla */}
        <div className="act-table-wrap">
          {loading ? (
            <div style={{ padding:24, display:'flex', flexDirection:'column', gap:12 }}>
              {[1,2,3].map(i => <div key={i} className="sk" style={{ height:48 }} />)}
            </div>
          ) : filtered.length === 0 ? (
            <div className="act-empty">
              <ClipboardList size={36} color="#c5d5e4" style={{ marginBottom:10 }} />
              <div>{search ? 'Sin resultados' : 'No hay actividades creadas aún'}</div>
            </div>
          ) : (
            <table className="act-table">
              <thead>
                <tr>
                  <th>Título</th>
                  <th>Tipo</th>
                  <th>Semana</th>
                  <th>Apertura</th>
                  <th>Cierre</th>
                  <th>Calificada</th>
                </tr>
              </thead>
              <tbody>
                {filtered.map(a => {
                  const tc = TYPE_COLORS[a.type] ?? TYPE_COLORS.PDF
                  return (
                    <tr key={a.id}>
                      <td style={{ fontWeight:700 }}>{a.title}</td>
                      <td>
                        <span className="act-badge" style={{ color:tc.color, background:tc.bg }}>
                          {TYPE_LABELS[a.type]}
                        </span>
                      </td>
                      <td style={{ color:'#5a7a9a' }}>
                        Semana {a.course_week?.week_number ?? '—'}
                      </td>
                      <td style={{ color:'#5a7a9a', fontSize:12 }}>
                        {new Date(a.opens_at).toLocaleDateString('es-CO')}
                      </td>
                      <td style={{ color:'#5a7a9a', fontSize:12 }}>
                        {new Date(a.closes_at).toLocaleDateString('es-CO')}
                      </td>
                      <td>
                        <span className="act-badge" style={
                          a.is_graded
                            ? { color:'#059669', background:'rgba(16,185,129,.1)' }
                            : { color:'#6b7280', background:'rgba(107,114,128,.1)' }
                        }>
                          {a.is_graded ? 'Sí' : 'No'}
                        </span>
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
        <div className="act-overlay" onClick={e => { if (e.target === e.currentTarget) setShowModal(false) }}>
          <div className="act-modal">
            <div className="act-modal-hdr">
              <div className="act-modal-title">Nueva actividad</div>
              <button className="act-modal-close" onClick={() => setShowModal(false)}>
                <X size={15} />
              </button>
            </div>
            <div className="act-modal-body">

              {error && <div className="act-error">{error}</div>}

              <div className="act-field">
                <label className="act-label">Título</label>
                <input className="act-input" placeholder="Ej: Taller de Álgebra"
                  value={form.title} onChange={e => set('title', e.target.value)} />
              </div>

              <div className="act-field">
                <label className="act-label">Curso</label>
                <div className="act-select-wrap">
                  <select className="act-select" value={form.course_id}
                    onChange={e => set('course_id', e.target.value)}>
                    <option value="">Selecciona un curso...</option>
                    {activeCourses.map(c => (
                      <option key={c.id} value={c.id}>
                        {c.subject?.name} — Grupo {c.group?.name}
                      </option>
                    ))}
                  </select>
                  <ChevronDown size={13} className="chev" />
                </div>
              </div>

              <div className="act-field">
                <label className="act-label">Tipo de actividad</label>
                <div className="act-type-grid">
                  {(['PDF', 'FORM', 'FORUM'] as const).map(t => (
                    <button
                      key={t}
                      className={`act-type-btn${form.type === t ? ' sel' : ''}`}
                      onClick={() => set('type', t)}
                    >
                      <FileText size={16} />
                      {TYPE_LABELS[t]}
                    </button>
                  ))}
                </div>
              </div>

              <div className="act-field">
                <label className="act-label">Semana</label>
                <div className="act-select-wrap">
                  <select className="act-select" value={form.week_number}
                    onChange={e => set('week_number', e.target.value)}>
                    {Array.from({ length: 16 }, (_, i) => i + 1).map(n => (
                      <option key={n} value={n}>Semana {n}</option>
                    ))}
                  </select>
                  <ChevronDown size={13} className="chev" />
                </div>
              </div>

              <div className="act-grid2">
                <div className="act-field">
                  <label className="act-label">Fecha apertura</label>
                  <input className="act-input" type="datetime-local"
                    value={form.opens_at} onChange={e => set('opens_at', e.target.value)} />
                </div>
                <div className="act-field">
                  <label className="act-label">Fecha cierre</label>
                  <input className="act-input" type="datetime-local"
                    value={form.closes_at} onChange={e => set('closes_at', e.target.value)} />
                </div>
              </div>

              <div className="act-field">
                <label className="act-label">Instrucciones</label>
                <textarea className="act-textarea" placeholder="Opcional..."
                  value={form.instructions}
                  onChange={e => set('instructions', e.target.value)} />
              </div>

              <div className="act-field">
                <div
                  className={`act-toggle-row${form.is_graded ? ' on' : ''}`}
                  onClick={() => set('is_graded', !form.is_graded)}
                >
                  <span className="act-toggle-label">Actividad calificada</span>
                  <div className={`act-toggle${form.is_graded ? ' on' : ''}`} />
                </div>
              </div>

              <div className="act-modal-actions">
                <button className="act-btn-cancel" onClick={() => setShowModal(false)}>Cancelar</button>
                <button className="act-btn-save" disabled={saving} onClick={handleSave}>
                  {saving
                    ? <><Loader2 size={14} className="spin" /> Guardando...</>
                    : <><Plus size={14} /> Crear actividad</>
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