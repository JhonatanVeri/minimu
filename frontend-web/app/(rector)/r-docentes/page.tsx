'use client'

import { useEffect, useState } from 'react'
import { apiClient } from '@/lib/api/client'
import { useAuthStore } from '@/stores/auth.store'
import {
  Search, Plus, X, Loader2, Users,
  Mail, Phone, User, BookOpen, 
} from 'lucide-react'

interface Teacher {
  id:         string
  name:       string
  email:      string
  phone?:     string
  role:       string
  is_active:  boolean
  created_at: string
  subjects?:  { id: string; name: string }[]
}

interface Subject { id: string; name: string }

export default function DocentesPage() {
  const [teachers,  setTeachers]  = useState<Teacher[]>([])
  const [subjects,  setSubjects]  = useState<Subject[]>([])
  const [loading,   setLoading]   = useState(true)
  const [search,    setSearch]    = useState('')
  const [showModal, setShowModal] = useState(false)
  const [saving,    setSaving]    = useState(false)
  const [error,     setError]     = useState('')

  const [form, setForm] = useState({
    name: '', email: '', phone: '', subject_ids: [] as string[],
  })
  const set = (k: string, v: string) => setForm(p => ({ ...p, [k]: v }))

  const toggleSubject = (id: string) => {
    setForm(p => ({
      ...p,
      subject_ids: p.subject_ids.includes(id)
        ? p.subject_ids.filter(s => s !== id)
        : [...p.subject_ids, id],
    }))
  }

  const load = async () => {
    setLoading(true)
    try {
      const instId = useAuthStore.getState().institution?.id
      const [tRes, sRes] = await Promise.allSettled([
        apiClient.get(`/institutions/staff/?institution_id=${instId}`),
        apiClient.get(`/academic/subjects/?institution_id=${instId}`),
      ])
      // Mapear el formato del endpoint staff
      // Si fallan las materias, la lista de docentes se muestra igual
      if (sRes.status === 'fulfilled') setSubjects(sRes.value.data as Subject[])
      if (tRes.status !== 'fulfilled') return
      const staffList = (tRes.value.data as {
        user: string; user_name: string; user_email: string;
        role: string; is_active: boolean; created_at: string
      }[]).filter(s => s.role === 'TEACHER').map(s => ({
        id:         s.user,
        name:       s.user_name,
        email:      s.user_email,
        role:       s.role,
        is_active:  s.is_active,
        created_at: s.created_at,
      }))
      setTeachers(staffList)
    } catch { } finally { setLoading(false) }
  }

  useEffect(() => { load() }, [])

  const filtered = teachers.filter(t =>
    t.name.toLowerCase().includes(search.toLowerCase()) ||
    t.email.toLowerCase().includes(search.toLowerCase())
  )


  const handleSave = async () => {
    if (!form.name || !form.email) { setError('Nombre y email son obligatorios'); return }
    setSaving(true); setError('')
    try {
      const instId = useAuthStore.getState().institution?.id
      await apiClient.post('/institutions/teachers/', {
        name:           form.name,
        email:          form.email,
        phone:          form.phone || null,
        institution_id: instId,
      })
      setShowModal(false)
      setForm({ name:'', email:'', phone:'', subject_ids:[] })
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

        .doc { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; }

        .doc-header {
          display:flex; align-items:flex-start; justify-content:space-between;
          margin-bottom:24px;
        }
        .doc-title { font-size:22px; font-weight:800; color:#1d3528; }
        .doc-sub   { font-size:12px; color:#6b8070; margin-top:3px; }

        .doc-btn-new {
          display:flex; align-items:center; gap:7px;
          padding:10px 18px; border-radius:11px; border:none;
          background:linear-gradient(135deg,#1d3528,#2a4a36);
          color:#fff; font-size:13px; font-weight:700;
          font-family:'Plus Jakarta Sans',sans-serif;
          cursor:pointer; transition:opacity .2s;
          box-shadow:0 4px 14px rgba(29,53,40,.25);
        }
        .doc-btn-new:hover { opacity:.9; }

        .doc-toolbar {
          display:flex; gap:12px; margin-bottom:16px;
          animation:fadeUp .3s .05s ease both;
        }
        .doc-search {
          display:flex; align-items:center; gap:9px;
          background:#fff; border:.5px solid rgba(29,53,40,.12);
          border-radius:11px; padding:10px 14px; flex:1;
          transition:border-color .2s;
        }
        .doc-search:focus-within { border-color:#1d3528; }
        .doc-search input {
          border:none; outline:none; font-size:13px;
          font-family:'Plus Jakarta Sans',sans-serif;
          color:#1d3528; background:transparent; width:100%;
        }
        .doc-search input::placeholder { color:#9aab9f; }

        /* Cards grid */
        .doc-grid {
          display:grid; grid-template-columns:repeat(auto-fill,minmax(280px,1fr));
          gap:14px; animation:fadeUp .3s .1s ease both;
        }

        .doc-card {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(29,53,40,.07);
          padding:20px; transition:transform .2s, box-shadow .2s;
        }
        .doc-card:hover { transform:translateY(-2px); box-shadow:0 8px 24px rgba(29,53,40,.1); }

        .doc-card-top {
          display:flex; align-items:center; gap:12px; margin-bottom:14px;
        }
        .doc-av {
          width:46px; height:46px; border-radius:50%;
          background:rgba(110,231,183,.15); border:2px solid rgba(110,231,183,.3);
          display:flex; align-items:center; justify-content:center;
          font-size:17px; font-weight:800; color:#059669; flex-shrink:0;
        }
        .doc-card-name  { font-size:14px; font-weight:700; color:#1d3528; }
        .doc-card-email { font-size:11px; color:#9aab9f; margin-top:2px; }

        .doc-badge-active {
          display:inline-flex; align-items:center;
          padding:2px 9px; border-radius:20px; font-size:10px; font-weight:700;
          color:#22c55e; background:#f0fdf4; margin-left:auto;
        }
        .doc-badge-inactive {
          display:inline-flex; align-items:center;
          padding:2px 9px; border-radius:20px; font-size:10px; font-weight:700;
          color:#6b7280; background:#f9fafb; margin-left:auto;
        }

        .doc-info-row {
          display:flex; align-items:center; gap:7px;
          font-size:12px; color:#6b8070; margin-bottom:6px;
        }
        .doc-info-row:last-child { margin-bottom:0; }

        .doc-subjects {
          display:flex; flex-wrap:wrap; gap:5px; margin-top:12px;
          padding-top:12px; border-top:.5px solid rgba(29,53,40,.07);
        }
        .doc-subj-tag {
          padding:3px 9px; border-radius:20px; font-size:10px; font-weight:600;
          background:rgba(147,197,253,.15); color:#0369a1;
          border:.5px solid rgba(147,197,253,.3);
        }

        .doc-empty {
          padding:60px 20px; text-align:center;
          color:#9aab9f; font-size:13px;
          background:#fff; border-radius:16px;
          border:.5px solid rgba(29,53,40,.07);
        }

        .sk { background:rgba(29,53,40,.07); border-radius:8px; animation:skPulse 1.5s ease-in-out infinite; }

        /* Modal */
        .doc-overlay {
          position:fixed; inset:0; background:rgba(0,0,0,.45);
          display:flex; align-items:center; justify-content:center;
          z-index:100; padding:20px; animation:fadeIn .2s ease;
        }
        .doc-modal {
          background:#fff; border-radius:20px;
          width:100%; max-width:500px; max-height:90vh; overflow-y:auto;
          box-shadow:0 20px 60px rgba(0,0,0,.2);
        }
        .doc-modal-hdr {
          display:flex; align-items:center; justify-content:space-between;
          padding:20px 24px; border-bottom:.5px solid rgba(29,53,40,.08);
        }
        .doc-modal-title { font-size:16px; font-weight:800; color:#1d3528; }
        .doc-modal-close {
          width:32px; height:32px; border-radius:50%;
          border:none; background:rgba(29,53,40,.06);
          cursor:pointer; display:flex; align-items:center; justify-content:center;
          color:#6b8070; transition:background .15s;
        }
        .doc-modal-close:hover { background:rgba(29,53,40,.12); }
        .doc-modal-body { padding:24px; }

        .doc-field { margin-bottom:16px; }
        .doc-label {
          display:flex; align-items:center; gap:6px;
          font-size:10px; font-weight:700; color:#6b8070;
          text-transform:uppercase; letter-spacing:.6px; margin-bottom:6px;
        }
        .doc-input {
          width:100%; border:1.5px solid #e5e7eb; border-radius:10px;
          padding:10px 14px; font-size:13px; color:#1d3528;
          font-family:'Plus Jakarta Sans',sans-serif;
          outline:none; background:#fafafa;
          transition:border-color .2s, box-shadow .2s;
        }
        .doc-input:focus {
          border-color:#1d3528;
          box-shadow:0 0 0 3px rgba(29,53,40,.08);
          background:#fff;
        }
        .doc-input::placeholder { color:#c5c5c5; }

        .doc-grid2 { display:grid; grid-template-columns:1fr 1fr; gap:14px; }

        /* Subjects checkboxes */
        .doc-subj-grid {
          display:grid; grid-template-columns:1fr 1fr; gap:8px; margin-top:4px;
        }
        .doc-subj-check {
          display:flex; align-items:center; gap:8px;
          padding:8px 12px; border-radius:9px; cursor:pointer;
          border:1.5px solid #e5e7eb; transition:all .15s;
          font-size:12px; font-weight:500; color:#6b8070;
          background:#fafafa;
        }
        .doc-subj-check.sel {
          border-color:#1d3528; background:rgba(29,53,40,.06); color:#1d3528; font-weight:700;
        }
        .doc-subj-check input { display:none; }

        .doc-error {
          background:#fef2f2; border:1px solid #fecaca;
          color:#ef4444; font-size:12px;
          padding:10px 14px; border-radius:8px; margin-bottom:14px;
        }

        .doc-modal-actions { display:flex; gap:10px; margin-top:20px; }
        .doc-btn-cancel {
          flex:1; height:42px; border-radius:10px;
          border:1.5px solid #e5e7eb; background:#fff;
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:600; color:#6b8070; cursor:pointer;
        }
        .doc-btn-save {
          flex:2; height:42px; border-radius:10px; border:none;
          background:linear-gradient(135deg,#1d3528,#2a4a36);
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:700; color:#fff; cursor:pointer;
          display:flex; align-items:center; justify-content:center; gap:7px;
          box-shadow:0 4px 14px rgba(29,53,40,.25); transition:opacity .2s;
        }
        .doc-btn-save:hover:not(:disabled) { opacity:.9; }
        .doc-btn-save:disabled { opacity:.6; cursor:not-allowed; }
      `}</style>

      <div className="doc">

        {/* Header */}
        <div className="doc-header">
          <div>
            <div className="doc-title">Docentes</div>
            <div className="doc-sub">
              {loading ? '...' : `${teachers.length} docente${teachers.length !== 1 ? 's' : ''} registrado${teachers.length !== 1 ? 's' : ''}`}
            </div>
          </div>
          <button className="doc-btn-new" onClick={() => { setShowModal(true); setError('') }}>
            <Plus size={15} /> Registrar docente
          </button>
        </div>

        {/* Toolbar */}
        <div className="doc-toolbar">
          <div className="doc-search">
            <Search size={15} color="#9aab9f" />
            <input
              placeholder="Buscar por nombre o email..."
              value={search}
              onChange={e => setSearch(e.target.value)}
            />
          </div>
        </div>

        {/* Cards */}
        {loading ? (
          <div className="doc-grid">
            {[1,2,3].map(i => <div key={i} className="sk" style={{ height: 160 }} />)}
          </div>
        ) : filtered.length === 0 ? (
          <div className="doc-empty">
            <Users size={40} color="#d1d9d4" style={{ marginBottom: 10 }} />
            <div>{search ? 'Sin resultados' : 'No hay docentes registrados aún'}</div>
          </div>
        ) : (
          <div className="doc-grid">
            {filtered.map(t => (
              <div key={t.id} className="doc-card">
                <div className="doc-card-top">
                  <div className="doc-av">{t.name[0]}</div>
                  <div style={{ flex:1, minWidth:0 }}>
                    <div className="doc-card-name" style={{ overflow:'hidden', textOverflow:'ellipsis', whiteSpace:'nowrap' }}>
                      {t.name}
                    </div>
                    <div className="doc-card-email">{t.email}</div>
                  </div>
                  <span className={t.is_active ? 'doc-badge-active' : 'doc-badge-inactive'}>
                    {t.is_active ? 'Activo' : 'Inactivo'}
                  </span>
                </div>

                {t.phone && (
                  <div className="doc-info-row">
                    <Phone size={12} color="#9aab9f" />
                    {t.phone}
                  </div>
                )}

                {t.subjects && t.subjects.length > 0 && (
                  <div className="doc-subjects">
                    {t.subjects.map(s => (
                      <span key={s.id} className="doc-subj-tag">{s.name}</span>
                    ))}
                  </div>
                )}
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Modal */}
      {showModal && (
        <div className="doc-overlay" onClick={e => { if (e.target === e.currentTarget) setShowModal(false) }}>
          <div className="doc-modal">
            <div className="doc-modal-hdr">
              <div className="doc-modal-title">Registrar docente</div>
              <button className="doc-modal-close" onClick={() => setShowModal(false)}>
                <X size={15} />
              </button>
            </div>
            <div className="doc-modal-body">

              {error && <div className="doc-error">{error}</div>}

              <div className="doc-field">
                <label className="doc-label"><User size={11} /> Nombre completo</label>
                <input className="doc-input" placeholder="Ej: Carlos Andrés Ruiz"
                  value={form.name} onChange={e => set('name', e.target.value)} />
              </div>

              <div className="doc-grid2">
                <div className="doc-field">
                  <label className="doc-label"><Mail size={11} /> Correo</label>
                  <input className="doc-input" type="email" placeholder="docente@correo.com"
                    value={form.email} onChange={e => set('email', e.target.value)} />
                </div>
                <div className="doc-field">
                  <label className="doc-label"><Phone size={11} /> Teléfono</label>
                  <input className="doc-input" placeholder="3001234567"
                    value={form.phone} onChange={e => set('phone', e.target.value)} />
                </div>
              </div>

              {subjects.length > 0 && (
                <div className="doc-field">
                  <label className="doc-label"><BookOpen size={11} /> Materias que dicta</label>
                  <div className="doc-subj-grid">
                    {subjects.map(s => (
                      <label
                        key={s.id}
                        className={`doc-subj-check${form.subject_ids.includes(s.id) ? ' sel' : ''}`}
                        onClick={() => toggleSubject(s.id)}
                      >
                        <input type="checkbox" readOnly checked={form.subject_ids.includes(s.id)} />
                        {s.name}
                      </label>
                    ))}
                  </div>
                </div>
              )}

              <div className="doc-modal-actions">
                <button className="doc-btn-cancel" onClick={() => setShowModal(false)}>Cancelar</button>
                <button className="doc-btn-save" disabled={saving} onClick={handleSave}>
                  {saving
                    ? <><Loader2 size={14} className="spin" /> Guardando...</>
                    : <><Plus size={14} /> Registrar</>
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