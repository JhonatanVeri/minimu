'use client'

import { VerMas, PAGE } from '@/components/shared/ver-mas'
import { RowEditor } from '@/components/shared/row-editor'
import { useEffect, useState } from 'react'
import { apiClient } from '@/lib/api/client'
import {
  Search, Plus, X, Loader2, GraduationCap,
  Mail, Phone, User, BookOpen, ChevronDown, Users,
} from 'lucide-react'
import { useAuthStore } from '@/stores/auth.store'

interface Student {
  user:            string
  name:            string
  email:           string
  parent:          string | null
  parent_name:     string | null
  group:           string | null
  group_name:      string | null
  grade:           string | null
  grade_name:      string | null
  institution:     string
  document_number: string
  enrolled_at:     string
  created_at:      string
}

interface Grade { id: string; name: string }
interface Group { id: string; name: string }

export default function EstudiantesPage() {
  const [students, setStudents] = useState<Student[]>([])
  const [grades, setGrades] = useState<Grade[]>([])
  const [groups, setGroups] = useState<Group[]>([])
  const [loading, setLoading] = useState(true)
  const [search, setSearch] = useState('')
  const [limit, setLimit] = useState(PAGE)
  const [total, setTotal] = useState(0)

  const [showModal, setShowModal] = useState(false)
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState('')
  const [form, setForm] = useState({
    name: '',
    email: '',
    phone: '',
    grade_id: '',
    group_id: '',
    document_number: '',
  })
  const set = (k: string, v: string) => setForm(p => ({ ...p, [k]: v }))

  const [showParentModal, setShowParentModal] = useState(false)
  const [selectedStudent, setSelectedStudent] = useState<Student | null>(null)
  const [savingParent, setSavingParent] = useState(false)
  const [errorParent, setErrorParent] = useState('')
  const [parentForm, setParentForm] = useState({
    parent_name: '',
    parent_email: '',
    parent_phone: '',
  })
  const setP = (k: string, v: string) => setParentForm(p => ({ ...p, [k]: v }))

  const load = async () => {
    try {
      const instId = useAuthStore.getState().institution?.id
      const [sRes, gRes, grRes] = await Promise.all([
        apiClient.get(`/students/?institution_id=${instId}`, { params: { page_size: limit, search: search || undefined } }),
        apiClient.get(`/academic/grades/?institution_id=${instId}`),
        apiClient.get(`/academic/groups/?institution_id=${instId}`),
      ])
      setStudents(Array.isArray(sRes.data) ? sRes.data : [])
      setTotal(Number(sRes.headers?.['x-total-count'] ?? sRes.data.length))
      setGrades(Array.isArray(gRes.data) ? gRes.data : [])
      setGroups(Array.isArray(grRes.data) ? grRes.data : [])
    } catch {
    } finally {
      setLoading(false)
    }
  }

  // load lee search y limit de este mismo render
  // eslint-disable-next-line react-hooks/exhaustive-deps
  useEffect(() => { load() }, [search, limit])

  const filtered = students

  const handleSave = async () => {
    if (!form.name || !form.email) {
      setError('Nombre y email son obligatorios')
      return
    }

    setSaving(true)
    setError('')

    try {
      const instId = useAuthStore.getState().institution?.id
      await apiClient.post('/students/', {
        name: form.name,
        email: form.email,
        phone: form.phone,
        grade_id: form.grade_id || null,
        group_id: form.group_id || null,
        document_number: form.document_number || null,
        institution_id: instId,
      })

      setShowModal(false)
      setForm({
        name: '',
        email: '',
        phone: '',
        grade_id: '',
        group_id: '',
        document_number: '',
      })
      load()
    } catch (err: unknown) {
      const e = err as { response?: { data?: { error?: string } } }
      setError(e.response?.data?.error || 'Error al guardar')
    } finally {
      setSaving(false)
    }
  }

  const openParentModal = (student: Student) => {
    setSelectedStudent(student)
    setParentForm({
      parent_name: student.parent_name ?? '',
      parent_email: '',
      parent_phone: '',
    })
    setErrorParent('')
    setShowParentModal(true)
  }

  const handleSaveParent = async () => {
    if (!parentForm.parent_name || !parentForm.parent_email) {
      setErrorParent('Nombre y email del padre son obligatorios')
      return
    }

    setSavingParent(true)
    setErrorParent('')

    try {
      await apiClient.post(`/students/${selectedStudent!.user}/parent/`, parentForm)
      setShowParentModal(false)
      load()
    } catch (err: unknown) {
      const e = err as { response?: { data?: { error?: string } } }
      setErrorParent(e.response?.data?.error || 'Error al vincular')
    } finally {
      setSavingParent(false)
    }
  }

  return (
    <>
      <style>{`
        @keyframes fadeUp  { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }
        @keyframes fadeIn  { from{opacity:0} to{opacity:1} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }
        @keyframes spin    { to{transform:rotate(360deg)} }
        .spin { animation: spin 1s linear infinite; }

        .est { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; }
        .est-header { display:flex; align-items:flex-start; justify-content:space-between; margin-bottom:24px; }
        .est-title  { font-size:22px; font-weight:800; color:#1d3528; }
        .est-sub    { font-size:12px; color:#6b8070; margin-top:3px; }

        .est-btn-new {
          display:flex; align-items:center; gap:7px;
          padding:10px 18px; border-radius:11px; border:none;
          background:linear-gradient(135deg,#1d3528,#2a4a36);
          color:#fff; font-size:13px; font-weight:700;
          font-family:'Plus Jakarta Sans',sans-serif;
          cursor:pointer; transition:opacity .2s;
          box-shadow:0 4px 14px rgba(29,53,40,.25);
        }
        .est-btn-new:hover { opacity:.9; }

        .est-toolbar { display:flex; gap:12px; margin-bottom:16px; animation:fadeUp .3s .05s ease both; }
        .est-search {
          display:flex; align-items:center; gap:9px;
          background:#fff; border:.5px solid rgba(29,53,40,.12);
          border-radius:11px; padding:10px 14px; flex:1; transition:border-color .2s;
        }
        .est-search:focus-within { border-color:#1d3528; }
        .est-search input {
          border:none; outline:none; font-size:13px;
          font-family:'Plus Jakarta Sans',sans-serif;
          color:#1d3528; background:transparent; width:100%;
        }
        .est-search input::placeholder { color:#9aab9f; }

        .est-table-wrap {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(29,53,40,.07);
          overflow:hidden; animation:fadeUp .3s .1s ease both;
        }
        .est-table { width:100%; border-collapse:collapse; }
        .est-table th {
          text-align:left; padding:13px 20px;
          font-size:10px; font-weight:700; color:#9aab9f;
          text-transform:uppercase; letter-spacing:.8px;
          border-bottom:.5px solid rgba(29,53,40,.07); background:#fafcfa;
        }
        .est-table td {
          padding:13px 20px; font-size:13px; color:#1d3528;
          border-bottom:.5px solid rgba(29,53,40,.05); vertical-align:middle;
        }
        .est-table tr:last-child td { border-bottom:none; }
        .est-table tr:hover td { background:#f7faf7; }

        .est-av {
          width:34px; height:34px; border-radius:50%;
          background:rgba(201,168,76,.15); border:1.5px solid rgba(201,168,76,.3);
          display:flex; align-items:center; justify-content:center;
          font-size:13px; font-weight:800; color:#C9A84C; flex-shrink:0;
        }

        .est-parent-btn {
          display:inline-flex; align-items:center; gap:5px;
          padding:4px 10px; border-radius:8px; border:none;
          font-size:11px; font-weight:600; cursor:pointer;
          font-family:'Plus Jakarta Sans',sans-serif; transition:all .15s;
        }
        .est-parent-btn.linked   { background:rgba(59,130,246,.1); color:#1d4ed8; }
        .est-parent-btn.unlinked { background:rgba(29,53,40,.07); color:#6b8070; }
        .est-parent-btn:hover { opacity:.8; }

        .est-empty { padding:60px 20px; text-align:center; color:#9aab9f; font-size:13px; }
        .sk { background:rgba(29,53,40,.07); border-radius:8px; animation:skPulse 1.5s ease-in-out infinite; }

        .est-overlay {
          position:fixed; inset:0; background:rgba(0,0,0,.45);
          display:flex; align-items:center; justify-content:center;
          z-index:100; padding:20px; animation:fadeIn .2s ease;
        }
        .est-modal {
          background:#fff; border-radius:20px;
          width:100%; max-width:520px; max-height:90vh; overflow-y:auto;
          box-shadow:0 20px 60px rgba(0,0,0,.2);
        }
        .est-modal-hdr {
          display:flex; align-items:center; justify-content:space-between;
          padding:20px 24px; border-bottom:.5px solid rgba(29,53,40,.08);
        }
        .est-modal-title { font-size:16px; font-weight:800; color:#1d3528; }
        .est-modal-close {
          width:32px; height:32px; border-radius:50%;
          border:none; background:rgba(29,53,40,.06);
          cursor:pointer; display:flex; align-items:center; justify-content:center;
          color:#6b8070; transition:background .15s;
        }
        .est-modal-close:hover { background:rgba(29,53,40,.12); }
        .est-modal-body { padding:24px; }

        .est-field { margin-bottom:16px; }
        .est-label {
          display:flex; align-items:center; gap:6px;
          font-size:10px; font-weight:700; color:#6b8070;
          text-transform:uppercase; letter-spacing:.6px; margin-bottom:6px;
        }
        .est-input, .est-select {
          width:100%; border:1.5px solid #e5e7eb; border-radius:10px;
          padding:10px 14px; font-size:13px; color:#1d3528;
          font-family:'Plus Jakarta Sans',sans-serif;
          outline:none; background:#fafafa; transition:border-color .2s,box-shadow .2s;
          appearance:none;
        }
        .est-input:focus, .est-select:focus {
          border-color:#1d3528; box-shadow:0 0 0 3px rgba(29,53,40,.08); background:#fff;
        }
        .est-input::placeholder { color:#c5c5c5; }
        .est-grid2 { display:grid; grid-template-columns:1fr 1fr; gap:14px; }
        .est-select-wrap { position:relative; }
        .est-select-wrap .chev {
          position:absolute; right:12px; top:50%; transform:translateY(-50%);
          pointer-events:none; color:#9aab9f;
        }
        .est-select { padding-right:36px; cursor:pointer; }

        .est-error {
          background:#fef2f2; border:1px solid #fecaca;
          color:#ef4444; font-size:12px;
          padding:10px 14px; border-radius:8px; margin-bottom:14px;
        }
        .est-modal-actions { display:flex; gap:10px; margin-top:20px; }
        .est-btn-cancel {
          flex:1; height:42px; border-radius:10px;
          border:1.5px solid #e5e7eb; background:#fff;
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:600; color:#6b8070; cursor:pointer;
        }
        .est-btn-save {
          flex:2; height:42px; border-radius:10px; border:none;
          background:linear-gradient(135deg,#1d3528,#2a4a36);
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:700; color:#fff; cursor:pointer;
          display:flex; align-items:center; justify-content:center; gap:7px;
          box-shadow:0 4px 14px rgba(29,53,40,.25); transition:opacity .2s;
        }
        .est-btn-save:hover:not(:disabled) { opacity:.9; }
        .est-btn-save:disabled { opacity:.6; cursor:not-allowed; }

        .est-parent-info {
          background:rgba(59,130,246,.06); border:1px solid rgba(59,130,246,.2);
          border-radius:10px; padding:12px 14px; margin-bottom:16px;
          font-size:12px; color:#1d4ed8;
        }
      `}</style>

      <div className="est">
        <div className="est-header">
          <div>
            <div className="est-title">Estudiantes</div>
            <div className="est-sub">
              {loading ? '...' : `${total} estudiante${total !== 1 ? 's' : ''} registrado${total !== 1 ? 's' : ''}`}
            </div>
          </div>
          <button className="est-btn-new" onClick={() => { setShowModal(true); setError('') }}>
            <Plus size={15} /> Matricular estudiante
          </button>
        </div>

        <div className="est-toolbar">
          <div className="est-search">
            <Search size={15} color="#9aab9f" />
            <input
              placeholder="Buscar por nombre, email o documento..."
              value={search}
              onChange={e => setSearch(e.target.value)}
            />
          </div>
        </div>

        <div className="est-table-wrap">
          {loading ? (
            <div style={{ padding:24, display:'flex', flexDirection:'column', gap:12 }}>
              {[1, 2, 3, 4].map(i => <div key={i} className="sk" style={{ height:48 }} />)}
            </div>
          ) : filtered.length === 0 ? (
            <div className="est-empty">
              <GraduationCap size={40} color="#d1d9d4" style={{ marginBottom:10 }} />
              <div>{search ? 'Sin resultados para tu búsqueda' : 'No hay estudiantes registrados aún'}</div>
            </div>
          ) : (
            <table className="est-table">
              <thead>
                <tr>
                  <th>Estudiante</th>
                  <th>Documento</th>
                  <th>Grado</th>
                  <th>Grupo</th>
                  <th>Padre / Acudiente</th>
                  <th>Matrícula</th>
                  <th><span style={{ position:'absolute', left:-9999 }}>Acciones</span></th>
                </tr>
              </thead>
              <tbody>
                {filtered.map(s => (
                  <tr key={s.user}>
                    <td>
                      <div style={{ display:'flex', alignItems:'center', gap:10 }}>
                        <div className="est-av">{s.name?.[0] ?? '?'}</div>
                        <div>
                          <div style={{ fontWeight:700 }}>{s.name ?? '—'}</div>
                          <div style={{ fontSize:11, color:'#9aab9f' }}>{s.email ?? '—'}</div>
                        </div>
                      </div>
                    </td>
                    <td style={{ color:'#6b8070', fontFamily:'monospace', fontSize:12 }}>
                      {s.document_number ?? '—'}
                    </td>
                    <td style={{ color:'#6b8070' }}>{s.grade_name ?? '—'}</td>
                    <td style={{ color:'#6b8070' }}>{s.group_name ?? '—'}</td>
                    <td>
                      <button
                        className={`est-parent-btn ${s.parent_name ? 'linked' : 'unlinked'}`}
                        onClick={() => openParentModal(s)}
                      >
                        <Users size={11} />
                        {s.parent_name ?? 'Vincular padre'}
                      </button>
                    </td>
                    <td style={{ color:'#9aab9f', fontSize:12 }}>
                      {s.enrolled_at ? new Date(s.enrolled_at).toLocaleDateString('es-CO') : '—'}
                    </td>
                    <td>
                      <RowEditor
                        label={s.name}
                        fields={[
                          { key: 'name', label: 'Nombre', value: s.name },
                          { key: 'document_number', label: 'Documento', value: s.document_number ?? '' },
                          { key: 'group_id', label: 'Grupo', value: '', options: groups.map(g => ({ value: g.id, label: g.name })) },
                        ]}
                        onSave={async (values) => {
                          const group = groups.find(g => g.id === values.group_id) as { grade?: string } | undefined
                          await apiClient.patch(`/students/${s.user}/`, { ...values, group_id: values.group_id || undefined, grade_id: group?.grade })
                          await load()
                        }}
                      />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
          <VerMas count={students.length} limit={limit} onMore={() => setLimit(limit + PAGE)} />
        </div>
      </div>

      {showModal && (
        <div className="est-overlay" onClick={e => { if (e.target === e.currentTarget) setShowModal(false) }}>
          <div className="est-modal">
            <div className="est-modal-hdr">
              <div className="est-modal-title">Matricular estudiante</div>
              <button className="est-modal-close" onClick={() => setShowModal(false)}>
                <X size={15} />
              </button>
            </div>
            <div className="est-modal-body">
              {error && <div className="est-error">{error}</div>}

              <div className="est-field">
                <label className="est-label"><User size={11} /> Nombre completo</label>
                <input
                  className="est-input"
                  placeholder="Ej: María Fernanda López"
                  value={form.name}
                  onChange={e => set('name', e.target.value)}
                />
              </div>

              <div className="est-grid2">
                <div className="est-field">
                  <label className="est-label"><Mail size={11} /> Correo</label>
                  <input
                    className="est-input"
                    type="email"
                    placeholder="estudiante@correo.com"
                    value={form.email}
                    onChange={e => set('email', e.target.value)}
                  />
                </div>
                <div className="est-field">
                  <label className="est-label"><Phone size={11} /> Teléfono</label>
                  <input
                    className="est-input"
                    placeholder="3001234567"
                    value={form.phone}
                    onChange={e => set('phone', e.target.value)}
                  />
                </div>
              </div>

              <div className="est-field">
                <label className="est-label"><BookOpen size={11} /> Número de documento</label>
                <input
                  className="est-input"
                  placeholder="Ej: 1234567890"
                  value={form.document_number}
                  onChange={e => set('document_number', e.target.value)}
                />
              </div>

              <div className="est-grid2">
                <div className="est-field">
                  <label className="est-label">Grado</label>
                  <div className="est-select-wrap">
                    <select
                      className="est-select"
                      value={form.grade_id}
                      onChange={e => set('grade_id', e.target.value)}
                    >
                      <option value="">Sin asignar</option>
                      {grades.map(g => <option key={g.id} value={g.id}>{g.name}</option>)}
                    </select>
                    <ChevronDown size={13} className="chev" />
                  </div>
                </div>
                <div className="est-field">
                  <label className="est-label">Grupo</label>
                  <div className="est-select-wrap">
                    <select
                      className="est-select"
                      value={form.group_id}
                      onChange={e => set('group_id', e.target.value)}
                    >
                      <option value="">Sin asignar</option>
                      {groups.map(g => <option key={g.id} value={g.id}>{g.name}</option>)}
                    </select>
                    <ChevronDown size={13} className="chev" />
                  </div>
                </div>
              </div>

              <div className="est-modal-actions">
                <button className="est-btn-cancel" onClick={() => setShowModal(false)}>Cancelar</button>
                <button className="est-btn-save" disabled={saving} onClick={handleSave}>
                  {saving
                    ? <><Loader2 size={14} className="spin" /> Guardando...</>
                    : <><Plus size={14} /> Matricular</>
                  }
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {showParentModal && selectedStudent && (
        <div className="est-overlay" onClick={e => { if (e.target === e.currentTarget) setShowParentModal(false) }}>
          <div className="est-modal">
            <div className="est-modal-hdr">
              <div className="est-modal-title">Padre / Acudiente</div>
              <button className="est-modal-close" onClick={() => setShowParentModal(false)}>
                <X size={15} />
              </button>
            </div>
            <div className="est-modal-body">
              <div className="est-parent-info">
                Estudiante: <strong>{selectedStudent.name ?? '—'}</strong>
                {selectedStudent.parent_name && (
                  <div style={{ marginTop:4, opacity:.8 }}>
                    Padre actual: {selectedStudent.parent_name}
                  </div>
                )}
              </div>

              {errorParent && <div className="est-error">{errorParent}</div>}

              <div className="est-field">
                <label className="est-label"><User size={11} /> Nombre del padre / acudiente</label>
                <input
                  className="est-input"
                  placeholder="Ej: Pedro García"
                  value={parentForm.parent_name}
                  onChange={e => setP('parent_name', e.target.value)}
                />
              </div>

              <div className="est-grid2">
                <div className="est-field">
                  <label className="est-label"><Mail size={11} /> Correo</label>
                  <input
                    className="est-input"
                    type="email"
                    placeholder="padre@correo.com"
                    value={parentForm.parent_email}
                    onChange={e => setP('parent_email', e.target.value)}
                  />
                </div>
                <div className="est-field">
                  <label className="est-label"><Phone size={11} /> Teléfono</label>
                  <input
                    className="est-input"
                    placeholder="3001234567"
                    value={parentForm.parent_phone}
                    onChange={e => setP('parent_phone', e.target.value)}
                  />
                </div>
              </div>

              <div style={{ fontSize:11, color:'#9aab9f', marginBottom:16, lineHeight:1.6 }}>
                Si el correo no existe en el sistema, se creará automáticamente una cuenta de padre. Si ya existe, se vinculará al estudiante.
              </div>

              <div className="est-modal-actions">
                <button className="est-btn-cancel" onClick={() => setShowParentModal(false)}>Cancelar</button>
                <button className="est-btn-save" disabled={savingParent} onClick={handleSaveParent}>
                  {savingParent
                    ? <><Loader2 size={14} className="spin" /> Vinculando...</>
                    : <><Users size={14} /> Vincular padre</>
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