'use client'

import { RowEditor } from '@/components/shared/row-editor'
import { useEffect, useState } from 'react'
import { apiClient } from '@/lib/api/client'
import {
  Search, Plus, X, Loader2, BookOpen,
  Users, Calendar, ChevronDown, Layers,
} from 'lucide-react'
import { useAuthStore } from '@/stores/auth.store'

interface Period  { id: string; name: string; year?: number; start_date: string; end_date: string; is_active: boolean }
interface Grade   { id: string; name: string }
interface Group   { id: string; name: string; grade?: { id: string; name: string } }
interface Subject { id: string; name: string; grade?: { name: string } }

interface Course  { id: string; subject_name: string; group_name: string; teacher: string | null; teacher_name: string | null; period_name: string }

type Tab = 'periods' | 'grades' | 'groups' | 'subjects' | 'courses'

const TABS: { key: Tab; label: string; icon: typeof BookOpen }[] = [
  { key: 'periods',  label: 'Períodos', icon: Calendar  },
  { key: 'grades',   label: 'Grados',   icon: Layers    },
  { key: 'groups',   label: 'Grupos',   icon: Users     },
  { key: 'subjects', label: 'Materias', icon: BookOpen  },
  { key: 'courses',  label: 'Cursos',   icon: Users     },
]

export default function AcademicoPage() {
  const [tab,       setTab]       = useState<Tab>('periods')
  const [periods,   setPeriods]   = useState<Period[]>([])
  const [grades,    setGrades]    = useState<Grade[]>([])
  const [groups,    setGroups]    = useState<Group[]>([])
  const [subjects,  setSubjects]  = useState<Subject[]>([])
  const [courses,   setCourses]   = useState<Course[]>([])
  const [teachers,  setTeachers]  = useState<{ value: string; label: string }[]>([])
  const [loading,   setLoading]   = useState(true)
  const [search,    setSearch]    = useState('')
  const [showModal, setShowModal] = useState(false)
  const [saving,    setSaving]    = useState(false)
  const [error,     setError]     = useState('')

  const [formPeriod,  setFormPeriod]  = useState({ name:'', start_date:'', end_date:'', is_active: false, year: new Date().getFullYear(), number: 1 })
  const [formGrade,   setFormGrade]   = useState({ name:'' })
  const [formGroup,   setFormGroup]   = useState({ name:'', grade_id:'' })
  const [formSubject, setFormSubject] = useState({ name:'', grade_id:'' })

  const load = async () => {
    try {
      const instId = useAuthStore.getState().institution?.id
      const [pRes, grdRes, grpRes, sRes] = await Promise.all([
        apiClient.get(`/academic/periods/?institution_id=${instId}`).catch(() => ({ data: [] })),
        apiClient.get(`/academic/grades/?institution_id=${instId}`).catch(() => ({ data: [] })),
        apiClient.get(`/academic/groups/?institution_id=${instId}`).catch(() => ({ data: [] })),
        apiClient.get(`/academic/subjects/?institution_id=${instId}`).catch(() => ({ data: [] })),
      ])
      setPeriods(pRes.data as Period[])
      setGrades(grdRes.data as Grade[])
      setGroups(grpRes.data as Group[])
      setSubjects(sRes.data as Subject[])
      const [cRes, tRes] = await Promise.all([
        apiClient.get(`/academic/courses/?institution_id=${instId}`).catch(() => ({ data: [] })),
        apiClient.get(`/institutions/staff/?institution_id=${instId}`).catch(() => ({ data: [] })),
      ])
      setCourses(cRes.data as Course[])
      setTeachers((tRes.data as { user: string; user_name: string; role: string }[])
        .filter(t => t.role === 'TEACHER').map(t => ({ value: t.user, label: t.user_name })))
    } catch { } finally { setLoading(false) }
  }

  useEffect(() => { load() }, [])

  const handleSave = async () => {
    setSaving(true); setError('')
    try {
      const instId = useAuthStore.getState().institution?.id
      if (tab === 'periods') {
        if (!formPeriod.name || !formPeriod.start_date || !formPeriod.end_date) {
          setError('Nombre y fechas son obligatorios'); setSaving(false); return
        }
        await apiClient.post('/academic/periods/', { ...formPeriod, institution: instId })
        setFormPeriod({ name:'', start_date:'', end_date:'', is_active: false, year: new Date().getFullYear(), number: 1 })
      }
      if (tab === 'grades') {
        if (!formGrade.name) { setError('El nombre es obligatorio'); setSaving(false); return }
        await apiClient.post('/academic/grades/', { ...formGrade, institution: instId })
        setFormGrade({ name:'' })
      }
      if (tab === 'groups') {
        if (!formGroup.name || !formGroup.grade_id) { setError('El nombre y el grado son obligatorios'); setSaving(false); return }
        await apiClient.post('/academic/groups/', {
          name:        formGroup.name,
          grade:       formGroup.grade_id,
          institution: instId,
        })
        setFormGroup({ name:'', grade_id:'' })
      }
      if (tab === 'subjects') {
        if (!formSubject.name || !formSubject.grade_id) { setError('El nombre y el grado son obligatorios'); setSaving(false); return }
        await apiClient.post('/academic/subjects/', {
          name:        formSubject.name,
          grade:       formSubject.grade_id    || null,
          institution: instId,
        })
        setFormSubject({ name:'', grade_id:'' })
      }
      setShowModal(false)
      load()
    } catch (err: unknown) {
      const e = err as { response?: { data?: { error?: string } } }
      setError(e.response?.data?.error || 'Error al guardar')
    } finally { setSaving(false) }
  }

  const getFiltered = () => {
    const q = search.toLowerCase()
    if (tab === 'periods')  return periods.filter(p  => p.name.toLowerCase().includes(q))
    if (tab === 'grades')   return grades.filter(g   => g.name.toLowerCase().includes(q))
    if (tab === 'groups')   return groups.filter(g   => g.name.toLowerCase().includes(q))
    if (tab === 'subjects') return subjects.filter(s => s.name.toLowerCase().includes(q))
    if (tab === 'courses')  return courses.filter(c => `${c.subject_name} ${c.group_name}`.toLowerCase().includes(q))
    return []
  }

  const actions = (path: string, id: string, name: string) => (
    <RowEditor
      label={name}
      fields={[{ key: 'name', label: 'Nombre', value: name }]}
      onSave={async (values) => { await apiClient.patch(`/academic/${path}/${id}/`, values); await load() }}
      onDelete={async () => { await apiClient.delete(`/academic/${path}/${id}/`); await load() }}
    />
  )

  const modalTitle = {
    periods:  'Nuevo período',
    grades:   'Nuevo grado',
    groups:   'Nuevo grupo',
    subjects: 'Nueva materia',
    courses:  'Nuevo curso',
  }[tab]

  return (
    <>
      <style>{`
        @keyframes fadeUp  { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }
        @keyframes fadeIn  { from{opacity:0} to{opacity:1} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }
        @keyframes spin    { to{transform:rotate(360deg)} }
        .spin { animation:spin 1s linear infinite; }
        .ac { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; }
        .ac-header { display:flex; align-items:flex-start; justify-content:space-between; margin-bottom:24px; }
        .ac-title { font-size:22px; font-weight:800; color:#1d3528; }
        .ac-sub   { font-size:12px; color:#6b8070; margin-top:3px; }
        .ac-btn-new { display:flex; align-items:center; gap:7px; padding:10px 18px; border-radius:11px; border:none; background:linear-gradient(135deg,#1d3528,#2a4a36); color:#fff; font-size:13px; font-weight:700; font-family:'Plus Jakarta Sans',sans-serif; cursor:pointer; transition:opacity .2s; box-shadow:0 4px 14px rgba(29,53,40,.25); }
        .ac-btn-new:hover { opacity:.9; }
        .ac-tabs { display:flex; gap:4px; margin-bottom:20px; background:#fff; padding:5px; border-radius:13px; border:.5px solid rgba(29,53,40,.08); animation:fadeUp .3s .05s ease both; width:fit-content; }
        .ac-tab { display:flex; align-items:center; gap:7px; padding:8px 16px; border-radius:10px; cursor:pointer; font-size:12px; font-weight:600; color:#6b8070; border:none; background:none; font-family:'Plus Jakarta Sans',sans-serif; transition:all .18s; }
        .ac-tab.on { background:#1d3528; color:#fff; box-shadow:0 2px 8px rgba(29,53,40,.25); }
        .ac-tab:hover:not(.on) { background:rgba(29,53,40,.06); color:#1d3528; }
        .ac-toolbar { display:flex; gap:12px; margin-bottom:16px; animation:fadeUp .3s .08s ease both; }
        .ac-search { display:flex; align-items:center; gap:9px; background:#fff; border:.5px solid rgba(29,53,40,.12); border-radius:11px; padding:10px 14px; flex:1; transition:border-color .2s; }
        .ac-search:focus-within { border-color:#1d3528; }
        .ac-search input { border:none; outline:none; font-size:13px; font-family:'Plus Jakarta Sans',sans-serif; color:#1d3528; background:transparent; width:100%; }
        .ac-search input::placeholder { color:#9aab9f; }
        .ac-table-wrap { background:#fff; border-radius:16px; border:.5px solid rgba(29,53,40,.07); overflow:hidden; animation:fadeUp .3s .1s ease both; }
        .ac-table { width:100%; border-collapse:collapse; }
        .ac-table th { text-align:left; padding:13px 20px; font-size:10px; font-weight:700; color:#9aab9f; text-transform:uppercase; letter-spacing:.8px; border-bottom:.5px solid rgba(29,53,40,.07); background:#fafcfa; }
        .ac-table td { padding:13px 20px; font-size:13px; color:#1d3528; border-bottom:.5px solid rgba(29,53,40,.05); vertical-align:middle; }
        .ac-table tr:last-child td { border-bottom:none; }
        .ac-table tr:hover td { background:#f7faf7; }
        .ac-badge { display:inline-flex; align-items:center; padding:3px 10px; border-radius:20px; font-size:11px; font-weight:700; }
        .ac-empty { padding:60px 20px; text-align:center; color:#9aab9f; font-size:13px; }
        .sk { background:rgba(29,53,40,.07); border-radius:8px; animation:skPulse 1.5s ease-in-out infinite; }
        .ac-overlay { position:fixed; inset:0; background:rgba(0,0,0,.45); display:flex; align-items:center; justify-content:center; z-index:100; padding:20px; animation:fadeIn .2s ease; }
        .ac-modal { background:#fff; border-radius:20px; width:100%; max-width:460px; max-height:90vh; overflow-y:auto; box-shadow:0 20px 60px rgba(0,0,0,.2); }
        .ac-modal-hdr { display:flex; align-items:center; justify-content:space-between; padding:20px 24px; border-bottom:.5px solid rgba(29,53,40,.08); }
        .ac-modal-title { font-size:16px; font-weight:800; color:#1d3528; }
        .ac-modal-close { width:32px; height:32px; border-radius:50%; border:none; background:rgba(29,53,40,.06); cursor:pointer; display:flex; align-items:center; justify-content:center; color:#6b8070; transition:background .15s; }
        .ac-modal-close:hover { background:rgba(29,53,40,.12); }
        .ac-modal-body { padding:24px; }
        .ac-field { margin-bottom:16px; }
        .ac-label { display:flex; align-items:center; gap:6px; font-size:10px; font-weight:700; color:#6b8070; text-transform:uppercase; letter-spacing:.6px; margin-bottom:6px; }
        .ac-input, .ac-select, .ac-textarea { width:100%; border:1.5px solid #e5e7eb; border-radius:10px; padding:10px 14px; font-size:13px; color:#1d3528; font-family:'Plus Jakarta Sans',sans-serif; outline:none; background:#fafafa; transition:border-color .2s, box-shadow .2s; appearance:none; }
        .ac-input:focus, .ac-select:focus, .ac-textarea:focus { border-color:#1d3528; box-shadow:0 0 0 3px rgba(29,53,40,.08); background:#fff; }
        .ac-input::placeholder, .ac-textarea::placeholder { color:#c5c5c5; }
        .ac-textarea { resize:vertical; min-height:72px; }
        .ac-select { cursor:pointer; padding-right:36px; }
        .ac-select-wrap { position:relative; }
        .ac-select-wrap .chev { position:absolute; right:12px; top:50%; transform:translateY(-50%); pointer-events:none; color:#9aab9f; }
        .ac-grid2 { display:grid; grid-template-columns:1fr 1fr; gap:14px; }
        .ac-check-row { display:flex; align-items:center; gap:10px; padding:10px 14px; border-radius:10px; border:1.5px solid #e5e7eb; cursor:pointer; background:#fafafa; transition:all .15s; }
        .ac-check-row.on { border-color:#1d3528; background:rgba(29,53,40,.05); }
        .ac-check-box { width:18px; height:18px; border-radius:5px; border:2px solid #e5e7eb; display:flex; align-items:center; justify-content:center; transition:all .15s; flex-shrink:0; }
        .ac-check-row.on .ac-check-box { background:#1d3528; border-color:#1d3528; }
        .ac-error { background:#fef2f2; border:1px solid #fecaca; color:#ef4444; font-size:12px; padding:10px 14px; border-radius:8px; margin-bottom:14px; }
        .ac-modal-actions { display:flex; gap:10px; margin-top:20px; }
        .ac-btn-cancel { flex:1; height:42px; border-radius:10px; border:1.5px solid #e5e7eb; background:#fff; font-family:'Plus Jakarta Sans',sans-serif; font-size:13px; font-weight:600; color:#6b8070; cursor:pointer; }
        .ac-btn-save { flex:2; height:42px; border-radius:10px; border:none; background:linear-gradient(135deg,#1d3528,#2a4a36); font-family:'Plus Jakarta Sans',sans-serif; font-size:13px; font-weight:700; color:#fff; cursor:pointer; display:flex; align-items:center; justify-content:center; gap:7px; box-shadow:0 4px 14px rgba(29,53,40,.25); transition:opacity .2s; }
        .ac-btn-save:hover:not(:disabled) { opacity:.9; }
        .ac-btn-save:disabled { opacity:.6; cursor:not-allowed; }
      `}</style>

      <div className="ac">
        <div className="ac-header">
          <div>
            <div className="ac-title">Módulo Académico</div>
            <div className="ac-sub">Gestiona períodos, grados, grupos, materias y cursos</div>
          </div>
          {tab !== 'courses' && (
            <button className="ac-btn-new" onClick={() => { setShowModal(true); setError('') }}>
              <Plus size={15} /> Nuevo
            </button>
          )}
        </div>

        <div className="ac-tabs">
          {TABS.map(t => (
            <button
              key={t.key}
              className={`ac-tab${tab === t.key ? ' on' : ''}`}
              onClick={() => { setTab(t.key); setSearch('') }}
            >
              <t.icon size={14} />
              {t.label}
            </button>
          ))}
        </div>

        <div className="ac-toolbar">
          <div className="ac-search">
            <Search size={15} color="#9aab9f" />
            <input
              placeholder={`Buscar ${TABS.find(t => t.key === tab)?.label.toLowerCase()}...`}
              value={search}
              onChange={e => setSearch(e.target.value)}
            />
          </div>
        </div>

        <div className="ac-table-wrap">
          {loading ? (
            <div style={{ padding:24, display:'flex', flexDirection:'column', gap:12 }}>
              {[1,2,3].map(i => <div key={i} className="sk" style={{ height:48 }} />)}
            </div>
          ) : getFiltered().length === 0 ? (
            <div className="ac-empty">
              <BookOpen size={36} color="#d1d9d4" style={{ marginBottom:10 }} />
              <div>No hay {TABS.find(t => t.key === tab)?.label.toLowerCase()} registrados aún</div>
            </div>
          ) : (
            <table className="ac-table">
              <thead>
                <tr>
                  {tab === 'periods'  && <><th>Nombre</th><th>Año</th><th>Inicio</th><th>Fin</th><th>Estado</th></>}
                  {tab === 'grades'   && <><th>Grado</th></>}
                  {tab === 'groups'   && <><th>Grupo</th><th>Grado</th></>}
                  {tab === 'subjects' && <><th>Materia</th><th>Grado</th></>}
                  {tab === 'courses'  && <><th>Materia</th><th>Grupo</th><th>Período</th><th>Docente</th></>}
                  <th></th>
                </tr>
              </thead>
              <tbody>
                {tab === 'periods' && (periods as Period[]).filter(p => p.name.toLowerCase().includes(search.toLowerCase())).map(p => (
                  <tr key={p.id}>
                    <td style={{ fontWeight:700 }}>{p.name}</td>
                    <td style={{ color:'#6b8070' }}>{p.year ?? '—'}</td>
                    <td style={{ color:'#6b8070' }}>{new Date(p.start_date).toLocaleDateString('es-CO')}</td>
                    <td style={{ color:'#6b8070' }}>{new Date(p.end_date).toLocaleDateString('es-CO')}</td>
                    <td>
                      <span className="ac-badge" style={p.is_active
                        ? { color:'#22c55e', background:'#f0fdf4' }
                        : { color:'#6b7280', background:'#f9fafb' }}>
                        {p.is_active ? 'Activo' : 'Inactivo'}
                      </span>
                    </td>
                    <td>{actions('periods', p.id, p.name)}</td>
                  </tr>
                ))}
                {tab === 'grades' && (grades as Grade[]).filter(g => g.name.toLowerCase().includes(search.toLowerCase())).map(g => (
                  <tr key={g.id}>
                    <td style={{ fontWeight:700 }}>{g.name}</td>
                    <td>{actions('grades', g.id, g.name)}</td>
                  </tr>
                ))}
                {tab === 'groups' && (groups as Group[]).filter(g => g.name.toLowerCase().includes(search.toLowerCase())).map(g => (
                  <tr key={g.id}>
                    <td style={{ fontWeight:700 }}>{g.name}</td>
                    <td style={{ color:'#6b8070' }}>{g.grade?.name ?? '—'}</td>
                    <td>{actions('groups', g.id, g.name)}</td>
                  </tr>
                ))}
                {tab === 'subjects' && (subjects as Subject[]).filter(s => s.name.toLowerCase().includes(search.toLowerCase())).map(s => (
                  <tr key={s.id}>
                    <td style={{ fontWeight:700 }}>{s.name}</td>
                    <td style={{ color:'#6b8070' }}>{s.grade?.name ?? '—'}</td>
                    <td>{actions('subjects', s.id, s.name)}</td>
                  </tr>
                ))}
                {tab === 'courses' && courses.filter(c => `${c.subject_name} ${c.group_name}`.toLowerCase().includes(search.toLowerCase())).map(c => (
                  <tr key={c.id}>
                    <td style={{ fontWeight:700 }}>{c.subject_name}</td>
                    <td style={{ color:'#6b8070' }}>{c.group_name}</td>
                    <td style={{ color:'#6b8070' }}>{c.period_name}</td>
                    <td style={{ color:'#6b8070' }}>{c.teacher_name ?? '—'}</td>
                    <td>
                      <RowEditor
                        label={`${c.subject_name} ${c.group_name}`}
                        fields={[{ key: 'teacher', label: 'Docente', value: '', options: teachers }]}
                        onSave={async (values) => { if (values.teacher) await apiClient.patch(`/academic/courses/${c.id}/`, values); await load() }}
                        onDelete={async () => { await apiClient.delete(`/academic/courses/${c.id}/`); await load() }}
                      />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
      </div>

      {showModal && (
        <div className="ac-overlay" onClick={e => { if (e.target === e.currentTarget) setShowModal(false) }}>
          <div className="ac-modal">
            <div className="ac-modal-hdr">
              <div className="ac-modal-title">{modalTitle}</div>
              <button className="ac-modal-close" onClick={() => setShowModal(false)}>
                <X size={15} />
              </button>
            </div>
            <div className="ac-modal-body">

              {error && <div className="ac-error">{error}</div>}

              {tab === 'periods' && (
                <>
                  <div className="ac-field">
                    <label className="ac-label">Nombre del período</label>
                    <input className="ac-input" placeholder="Ej: Primer semestre 2026"
                      value={formPeriod.name}
                      onChange={e => setFormPeriod(p => ({ ...p, name: e.target.value }))} />
                  </div>
                  <div className="ac-grid2">
                    <div className="ac-field">
                      <label className="ac-label">Año</label>
                      <input className="ac-input" type="number" placeholder="2026"
                        value={formPeriod.year}
                        onChange={e => setFormPeriod(p => ({ ...p, year: parseInt(e.target.value) || new Date().getFullYear() }))} />
                    </div>
                    <div className="ac-field">
                      <label className="ac-label">Número de período</label>
                      <input className="ac-input" type="number" placeholder="1"
                        value={formPeriod.number}
                        onChange={e => setFormPeriod(p => ({ ...p, number: parseInt(e.target.value) || 1 }))} />
                    </div>
                  </div>
                  <div className="ac-grid2">
                    <div className="ac-field">
                      <label className="ac-label">Fecha inicio</label>
                      <input className="ac-input" type="date"
                        value={formPeriod.start_date}
                        onChange={e => setFormPeriod(p => ({ ...p, start_date: e.target.value }))} />
                    </div>
                    <div className="ac-field">
                      <label className="ac-label">Fecha fin</label>
                      <input className="ac-input" type="date"
                        value={formPeriod.end_date}
                        onChange={e => setFormPeriod(p => ({ ...p, end_date: e.target.value }))} />
                    </div>
                  </div>
                  <div
                    className={`ac-check-row${formPeriod.is_active ? ' on' : ''}`}
                    onClick={() => setFormPeriod(p => ({ ...p, is_active: !p.is_active }))}
                  >
                    <div className="ac-check-box">
                      {formPeriod.is_active && <X size={11} color="#fff" strokeWidth={3} />}
                    </div>
                    <span style={{ fontSize:13, fontWeight:600, color:'#1d3528' }}>
                      Marcar como período activo
                    </span>
                  </div>
                </>
              )}

              {tab === 'grades' && (
                <>
                  <div className="ac-field">
                    <label className="ac-label">Nombre del grado</label>
                    <input className="ac-input" placeholder="Ej: Grado 10°"
                      value={formGrade.name}
                      onChange={e => setFormGrade(p => ({ ...p, name: e.target.value }))} />
                  </div>
                </>
              )}

              {tab === 'groups' && (
                <>
                  <div className="ac-field">
                    <label className="ac-label">Nombre del grupo</label>
                    <input className="ac-input" placeholder="Ej: 10A"
                      value={formGroup.name}
                      onChange={e => setFormGroup(p => ({ ...p, name: e.target.value }))} />
                  </div>
                  <div className="ac-field">
                    <label className="ac-label">Grado</label>
                    <div className="ac-select-wrap">
                      <select className="ac-select"
                        value={formGroup.grade_id}
                        onChange={e => setFormGroup(p => ({ ...p, grade_id: e.target.value }))}>
                        <option value="" disabled>Elige un grado</option>
                        {grades.map(g => <option key={g.id} value={g.id}>{g.name}</option>)}
                      </select>
                      <ChevronDown size={13} className="chev" />
                    </div>
                  </div>
                </>
              )}

              {tab === 'subjects' && (
                <>
                  <div className="ac-field">
                    <label className="ac-label">Nombre de la materia</label>
                    <input className="ac-input" placeholder="Ej: Matemáticas"
                      value={formSubject.name}
                      onChange={e => setFormSubject(p => ({ ...p, name: e.target.value }))} />
                  </div>
                  <div className="ac-field">
                    <label className="ac-label">Grado</label>
                    <div className="ac-select-wrap">
                      <select className="ac-select"
                        value={formSubject.grade_id}
                        onChange={e => setFormSubject(p => ({ ...p, grade_id: e.target.value }))}>
                        <option value="" disabled>Elige un grado</option>
                        {grades.map(g => <option key={g.id} value={g.id}>{g.name}</option>)}
                      </select>
                      <ChevronDown size={13} className="chev" />
                    </div>
                  </div>
                </>
              )}

              <div className="ac-modal-actions">
                <button className="ac-btn-cancel" onClick={() => setShowModal(false)}>Cancelar</button>
                <button className="ac-btn-save" disabled={saving} onClick={handleSave}>
                  {saving
                    ? <><Loader2 size={14} className="spin" /> Guardando...</>
                    : <><Plus size={14} /> Crear</>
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