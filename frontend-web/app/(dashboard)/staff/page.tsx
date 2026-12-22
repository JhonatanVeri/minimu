'use client'

import { useEffect, useState, useCallback } from 'react'
import { useAuthStore } from '@/stores/auth.store'
import { institutionsService } from '@/lib/api/institutions.service'
import { apiClient } from '@/lib/api/client'
import { UserPlus, Search, MoreHorizontal, Shield, X, Loader2, Check } from 'lucide-react'

type Role = 'RECTOR' | 'ADMIN' | 'DIRECTOR' | 'TEACHER'

interface StaffMember {
  user: string
  name: string
  email: string
  role: Role
  is_active: boolean
  institution: string
}

interface NewMember {
  name: string
  email: string
  password: string
  role: Role
}

const ROLES: { value: Role; label: string; color: string; bg: string }[] = [
  { value: 'RECTOR',   label: 'Rector',    color: '#2E5E1E', bg: '#f0fdf4' },
  { value: 'ADMIN',    label: 'Admin',     color: '#C9A84C', bg: '#fffbeb' },
  { value: 'DIRECTOR', label: 'Director',  color: '#3b82f6', bg: '#eff6ff' },
  { value: 'TEACHER',  label: 'Docente',   color: '#8b5cf6', bg: '#f5f3ff' },
]

const roleInfo = (role: Role) => ROLES.find(r => r.value === role) ?? ROLES[3]

export default function StaffPage() {
  const { institution } = useAuthStore()
  const [staff, setStaff]     = useState<StaffMember[]>([])
  const [loading, setLoading] = useState(true)
  const [search, setSearch]   = useState('')
  const [filterRole, setFilterRole] = useState<Role | 'ALL'>('ALL')
  const [showModal, setShowModal]   = useState(false)
  const [saving, setSaving]         = useState(false)
  const [success, setSuccess]       = useState(false)
  const [err, setErr]               = useState('')
  const [openMenu, setOpenMenu]     = useState<string | null>(null)

  const [form, setForm] = useState<NewMember>({
    name: '', email: '', password: '', role: 'TEACHER'
  })


  const load = useCallback(async () => {
    if (!institution?.id) return
    setLoading(true)
    try {
      const data = await institutionsService.getStaff(institution.id)
      setStaff(data as StaffMember[])
    } catch { /* ok */ }
    finally { setLoading(false) }
  }, [institution?.id])

  useEffect(() => { load() }, [load])
  const filtered = staff.filter(s => {
    const matchSearch = s.name.toLowerCase().includes(search.toLowerCase()) ||
                        s.email.toLowerCase().includes(search.toLowerCase())
    const matchRole   = filterRole === 'ALL' || s.role === filterRole
    return matchSearch && matchRole
  })

  const handleAdd = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!institution?.id) return
    setSaving(true); setErr('')
    try {
      // 1. Crear usuario
      const { data: newUser } = await apiClient.post('/auth/register/', {
        name:     form.name,
        email:    form.email,
        password: form.password,
        role:     form.role,
      })
      // 2. Asignar a institución
      await apiClient.post('/institutions/staff/', {
        user:        newUser.id,
        institution: institution.id,
        role:        form.role,
      })
      setSuccess(true)
      setTimeout(() => {
        setSuccess(false); setShowModal(false)
        setForm({ name:'', email:'', password:'', role:'TEACHER' })
        load()
      }, 1200)
    } catch (e) {
      const data = (e as { response?: { data?: { error?: string; email?: string[] } } }).response?.data
      setErr(data?.error || data?.email?.[0] || 'Error al crear el miembro')
    } finally { setSaving(false) }
  }

  const handleToggle = async (member: StaffMember) => {
    try {
      await apiClient.patch(`/institutions/staff/${member.user}/`, {
        is_active: !member.is_active,
        institution: institution?.id,
      })
      load()
    } catch { /* ok */ }
    setOpenMenu(null)
  }

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Syne:wght@600;700;800&family=Outfit:wght@300;400;500;600;700&display=swap');

        .sp { font-family: 'Outfit', sans-serif; padding: 32px 36px; min-height: 100vh; background: #f4f5f0; }

        /* Header */
        .sp-top { display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:32px; animation:fadeDown .5s ease forwards; }
        .sp-title { font-family:'Syne',sans-serif; font-size:28px; font-weight:700; color:#1a1a1a; }
        .sp-sub   { font-size:13px; color:#9a9a8a; margin-top:3px; font-weight:400; }

        .btn-add {
          display:flex; align-items:center; gap:8px;
          background:linear-gradient(135deg,#2E5E1E,#3d7a25);
          color:white; border:none; border-radius:14px;
          padding:12px 20px; font-size:13px; font-weight:600;
          cursor:pointer; font-family:'Outfit',sans-serif;
          transition:all .2s; box-shadow:0 4px 14px rgba(46,94,30,.3);
        }
        .btn-add:hover { transform:translateY(-1px); box-shadow:0 6px 20px rgba(46,94,30,.4); }

        /* Filters */
        .sp-filters {
          display:flex; gap:12px; margin-bottom:24px;
          animation:fadeUp .5s ease .05s forwards; opacity:0;
        }
        .search-wrap { position:relative; flex:1; max-width:340px; }
        .search-icon { position:absolute; left:14px; top:50%; transform:translateY(-50%); color:#bbb; }
        .search-inp {
          width:100%; padding:11px 14px 11px 40px;
          border:1px solid #eee; border-radius:14px;
          font-size:13px; font-family:'Outfit',sans-serif;
          background:white; outline:none; color:#444;
          transition:border-color .2s; box-shadow:0 2px 8px rgba(0,0,0,.04);
        }
        .search-inp:focus { border-color:#2E5E1E; }
        .search-inp::placeholder { color:#ccc; }

        .filter-pills { display:flex; gap:8px; align-items:center; flex-wrap:wrap; }
        .pill {
          padding:8px 16px; border-radius:30px; font-size:12px; font-weight:600;
          border:1.5px solid #e8e8e8; background:white; cursor:pointer;
          font-family:'Outfit',sans-serif; color:#888; transition:all .15s;
        }
        .pill:hover { border-color:#2E5E1E; color:#2E5E1E; }
        .pill-active { background:#2E5E1E; color:white; border-color:#2E5E1E; }

        /* Stats row */
        .sp-stats {
          display:grid; grid-template-columns:repeat(4,1fr); gap:14px;
          margin-bottom:24px;
          animation:fadeUp .5s ease .08s forwards; opacity:0;
        }
        .stat-mini {
          background:white; border-radius:16px; padding:18px 20px;
          border:1px solid #f0f0f0; box-shadow:0 2px 10px rgba(0,0,0,.04);
          display:flex; align-items:center; gap:14px;
        }
        .stat-mini-ico { width:40px; height:40px; border-radius:11px; display:flex; align-items:center; justify-content:center; flex-shrink:0; }
        .stat-mini-val { font-size:22px; font-weight:800; color:#1a1a1a; line-height:1; font-family:'Syne',sans-serif; }
        .stat-mini-lbl { font-size:11px; color:#aaa; font-weight:500; margin-top:2px; }

        /* Table card */
        .tbl-card {
          background:white; border-radius:22px; padding:24px;
          box-shadow:0 2px 16px rgba(0,0,0,.04);
          animation:fadeUp .5s ease .12s forwards; opacity:0;
        }
        .tbl-card-top { display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; }
        .tbl-card-title { font-size:15px; font-weight:700; color:#1a1a1a; font-family:'Syne',sans-serif; }
        .tbl-count { font-size:12px; color:#aaa; }

        .tbl { width:100%; border-collapse:collapse; }
        .tbl th {
          font-size:10px; color:#c0c0b0; font-weight:700;
          text-transform:uppercase; letter-spacing:.6px;
          text-align:left; padding-bottom:14px;
          border-bottom:1px solid #f5f5ef;
        }
        .tbl td { padding:14px 0; border-bottom:1px solid #f9f9f5; vertical-align:middle; }
        .tbl tr:last-child td { border:none; }
        .tbl tr:hover td { background:#fafaf8; }

        .td-user { display:flex; align-items:center; gap:12px; }
        .td-av {
          width:38px; height:38px; border-radius:12px;
          display:flex; align-items:center; justify-content:center;
          font-size:14px; font-weight:800; color:white; flex-shrink:0;
        }
        .td-name  { font-size:14px; font-weight:600; color:#1a1a1a; }
        .td-email { font-size:11px; color:#aaa; margin-top:1px; }

        .role-chip {
          display:inline-flex; align-items:center; gap:5px;
          padding:4px 12px; border-radius:20px;
          font-size:11px; font-weight:700; letter-spacing:.2px;
        }
        .role-dot { width:6px; height:6px; border-radius:50%; }

        .status-chip {
          display:inline-flex; align-items:center; gap:5px;
          padding:4px 10px; border-radius:20px; font-size:11px; font-weight:600;
        }
        .status-on  { background:#f0fdf4; color:#16a34a; }
        .status-off { background:#f5f5f5; color:#aaa; }
        .status-pulse { width:6px; height:6px; border-radius:50%; }

        /* Menu */
        .menu-wrap { position:relative; }
        .menu-btn {
          background:none; border:none; cursor:pointer; padding:6px;
          border-radius:8px; color:#ccc; transition:all .15s;
          display:flex; align-items:center;
        }
        .menu-btn:hover { background:#f5f5f0; color:#666; }
        .menu-drop {
          position:absolute; right:0; top:34px; z-index:50;
          background:white; border-radius:14px; padding:6px;
          box-shadow:0 8px 30px rgba(0,0,0,.12);
          border:1px solid #f0f0f0; min-width:160px;
          animation:popIn .15s ease forwards;
        }
        .menu-item {
          display:flex; align-items:center; gap:8px;
          padding:9px 12px; border-radius:9px;
          font-size:12px; font-weight:500; color:#444;
          cursor:pointer; transition:background .12s;
          font-family:'Outfit',sans-serif;
        }
        .menu-item:hover { background:#f5f5f0; }
        .menu-item.danger { color:#ef4444; }
        .menu-item.danger:hover { background:#fef2f2; }

        /* Empty */
        .empty {
          text-align:center; padding:60px 20px;
          color:#bbb; font-size:14px;
        }
        .empty-icon { font-size:40px; margin-bottom:12px; }

        /* Skeleton */
        .sk { background:linear-gradient(90deg,#f0efe8 25%,#e8e7e0 50%,#f0efe8 75%); background-size:200% 100%; animation:shimmer 1.5s infinite; border-radius:8px; display:inline-block; }

        /* ── MODAL ── */
        .modal-overlay {
          position:fixed; inset:0; z-index:100;
          background:rgba(0,0,0,.35); backdrop-filter:blur(4px);
          display:flex; align-items:center; justify-content:center;
          animation:fadeIn .2s ease forwards;
        }
        .modal {
          background:white; border-radius:24px; padding:32px;
          width:100%; max-width:460px; position:relative;
          animation:slideUp .3s cubic-bezier(.22,.68,0,1.2) forwards;
          box-shadow:0 20px 60px rgba(0,0,0,.15);
        }
        .modal-title { font-family:'Syne',sans-serif; font-size:20px; font-weight:700; color:#1a1a1a; margin-bottom:4px; }
        .modal-sub   { font-size:13px; color:#aaa; margin-bottom:28px; }
        .modal-close {
          position:absolute; top:20px; right:20px;
          background:#f5f5f0; border:none; border-radius:10px;
          width:32px; height:32px; display:flex; align-items:center; justify-content:center;
          cursor:pointer; color:#888; transition:all .15s;
        }
        .modal-close:hover { background:#eee; color:#444; }

        .field { margin-bottom:18px; }
        .field label { display:block; font-size:12px; font-weight:600; color:#555; margin-bottom:6px; letter-spacing:.3px; }
        .field input, .field select {
          width:100%; padding:11px 14px;
          border:1.5px solid #eee; border-radius:12px;
          font-size:13px; font-family:'Outfit',sans-serif; color:#444;
          background:white; outline:none; transition:border-color .2s;
        }
        .field input:focus, .field select:focus { border-color:#2E5E1E; }
        .field input::placeholder { color:#ccc; }

        .role-grid { display:grid; grid-template-columns:1fr 1fr; gap:8px; }
        .role-opt {
          padding:10px 14px; border-radius:12px; border:1.5px solid #eee;
          cursor:pointer; transition:all .15s; font-family:'Outfit',sans-serif;
          display:flex; align-items:center; gap:8px;
        }
        .role-opt:hover { border-color:#2E5E1E; }
        .role-opt-active { border-color:#2E5E1E; background:#f0fdf4; }
        .role-opt-label { font-size:13px; font-weight:600; color:#1a1a1a; }
        .role-opt-desc  { font-size:10px; color:#aaa; margin-top:1px; }

        .err-box { background:#fef2f2; border:1px solid #fecaca; color:#ef4444; font-size:12px; padding:10px 14px; border-radius:10px; margin-bottom:14px; }

        .btn-submit {
          width:100%; height:50px; border-radius:14px; border:none;
          background:linear-gradient(135deg,#2E5E1E,#3d7a25); color:white;
          font-size:14px; font-weight:700; font-family:'Outfit',sans-serif;
          cursor:pointer; transition:all .2s; display:flex; align-items:center; justify-content:center; gap:8px;
          box-shadow:0 4px 14px rgba(46,94,30,.3);
        }
        .btn-submit:hover:not(:disabled) { transform:translateY(-1px); box-shadow:0 6px 20px rgba(46,94,30,.4); }
        .btn-submit:disabled { opacity:.6; cursor:not-allowed; }
        .btn-submit.success-state { background:linear-gradient(135deg,#16a34a,#22c55e); }

        @keyframes shimmer  { 0%{background-position:200% 0} 100%{background-position:-200% 0} }
        @keyframes fadeDown { from{opacity:0;transform:translateY(-16px)} to{opacity:1;transform:translateY(0)} }
        @keyframes fadeUp   { from{opacity:0;transform:translateY(16px)}  to{opacity:1;transform:translateY(0)} }
        @keyframes fadeIn   { from{opacity:0} to{opacity:1} }
        @keyframes slideUp  { from{opacity:0;transform:translateY(24px)} to{opacity:1;transform:translateY(0)} }
        @keyframes popIn    { from{opacity:0;transform:scale(.95)} to{opacity:1;transform:scale(1)} }
      `}</style>

      <div className="sp">

        {/* Header */}
        <div className="sp-top">
          <div>
            <h1 className="sp-title">Personal</h1>
            <p className="sp-sub">{institution?.name} · Gestión de miembros del equipo</p>
          </div>
          <button className="btn-add" onClick={() => setShowModal(true)}>
            <UserPlus size={16} />
            Agregar miembro
          </button>
        </div>

        {/* Filters */}
        <div className="sp-filters">
          <div className="search-wrap">
            <Search size={15} className="search-icon" />
            <input
              className="search-inp"
              placeholder="Buscar por nombre o correo..."
              value={search}
              onChange={e => setSearch(e.target.value)}
            />
          </div>
          <div className="filter-pills">
            {(['ALL', ...ROLES.map(r => r.value)] as const).map(r => (
              <button
                key={r}
                className={`pill ${filterRole === r ? 'pill-active' : ''}`}
                onClick={() => setFilterRole(r as typeof filterRole)}
              >
                {r === 'ALL' ? 'Todos' : ROLES.find(x => x.value === r)?.label}
              </button>
            ))}
          </div>
        </div>

        {/* Stats */}
        <div className="sp-stats">
          {ROLES.map(r => {
            const count = staff.filter(s => s.role === r.value).length
            return (
              <div className="stat-mini" key={r.value}>
                <div className="stat-mini-ico" style={{ background: r.bg }}>
                  <Shield size={18} color={r.color} />
                </div>
                <div>
                  <div className="stat-mini-val">{count}</div>
                  <div className="stat-mini-lbl">{r.label}</div>
                </div>
              </div>
            )
          })}
        </div>

        {/* Table */}
        <div className="tbl-card">
          <div className="tbl-card-top">
            <div className="tbl-card-title">Equipo institucional</div>
            <div className="tbl-count">{filtered.length} {filtered.length === 1 ? 'miembro' : 'miembros'}</div>
          </div>

          {loading ? (
            <div style={{ display:'flex', flexDirection:'column', gap:14 }}>
              {[...Array(4)].map((_, i) => (
                <div key={i} style={{ display:'flex', alignItems:'center', gap:12 }}>
                  <div className="sk" style={{ width:38, height:38, borderRadius:12 }} />
                  <div>
                    <div className="sk" style={{ width:160, height:14, marginBottom:6 }} />
                    <div className="sk" style={{ width:120, height:11 }} />
                  </div>
                </div>
              ))}
            </div>
          ) : filtered.length === 0 ? (
            <div className="empty">
              <div className="empty-icon">👥</div>
              <div>No hay miembros{search ? ` que coincidan con "${search}"` : ' aún'}</div>
              {!search && <div style={{ fontSize:12, marginTop:6 }}>Agrega el primer miembro del equipo</div>}
            </div>
          ) : (
            <table className="tbl">
              <thead>
                <tr>
                  <th>Miembro</th>
                  <th>Rol</th>
                  <th>Estado</th>
                  <th style={{ textAlign:'right' }}>Acciones</th>
                </tr>
              </thead>
              <tbody>
                {filtered.map(m => {
                  const ri = roleInfo(m.role)
                  const colors = ['#2E5E1E','#C9A84C','#3b82f6','#8b5cf6','#ef4444','#f97316']
                  const av = colors[m.name.charCodeAt(0) % colors.length]
                  return (
                    <tr key={m.user}>
                      <td>
                        <div className="td-user">
                          <div className="td-av" style={{ background: av }}>{m.name[0]}</div>
                          <div>
                            <div className="td-name">{m.name}</div>
                            <div className="td-email">{m.email}</div>
                          </div>
                        </div>
                      </td>
                      <td>
                        <span className="role-chip" style={{ background: ri.bg, color: ri.color }}>
                          <span className="role-dot" style={{ background: ri.color }} />
                          {ri.label}
                        </span>
                      </td>
                      <td>
                        <span className={`status-chip ${m.is_active ? 'status-on' : 'status-off'}`}>
                          <span className="status-pulse" style={{ background: m.is_active ? '#4ade80' : '#ccc' }} />
                          {m.is_active ? 'Activo' : 'Inactivo'}
                        </span>
                      </td>
                      <td style={{ textAlign:'right' }}>
                        <div className="menu-wrap">
                          <button className="menu-btn" onClick={() => setOpenMenu(openMenu === m.user ? null : m.user)}>
                            <MoreHorizontal size={16} />
                          </button>
                          {openMenu === m.user && (
                            <div className="menu-drop">
                              <div className="menu-item" onClick={() => handleToggle(m)}>
                                {m.is_active ? '⏸ Desactivar' : '▶ Activar'}
                              </div>
                            </div>
                          )}
                        </div>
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
        <div className="modal-overlay" onClick={e => { if (e.target === e.currentTarget) setShowModal(false) }}>
          <div className="modal">
            <button className="modal-close" onClick={() => setShowModal(false)}><X size={16} /></button>
            <div className="modal-title">Agregar miembro</div>
            <div className="modal-sub">El usuario recibirá acceso a la plataforma con el rol asignado</div>

            <form onSubmit={handleAdd}>
              <div className="field">
                <label>NOMBRE COMPLETO</label>
                <input placeholder="Ej. María González" value={form.name} onChange={e => setForm(f => ({...f, name: e.target.value}))} required />
              </div>
              <div className="field">
                <label>CORREO ELECTRÓNICO</label>
                <input type="email" placeholder="correo@institucion.edu.co" value={form.email} onChange={e => setForm(f => ({...f, email: e.target.value}))} required />
              </div>
              <div className="field">
                <label>CONTRASEÑA INICIAL</label>
                <input type="password" placeholder="Mínimo 8 caracteres" value={form.password} onChange={e => setForm(f => ({...f, password: e.target.value}))} required minLength={8} />
              </div>
              <div className="field">
                <label>ROL</label>
                <div className="role-grid">
                  {ROLES.map(r => (
                    <div
                      key={r.value}
                      className={`role-opt ${form.role === r.value ? 'role-opt-active' : ''}`}
                      onClick={() => setForm(f => ({...f, role: r.value}))}
                    >
                      <span style={{ fontSize:18 }}>
                        {r.value === 'RECTOR' ? '🏛' : r.value === 'ADMIN' ? '⚙️' : r.value === 'DIRECTOR' ? '📋' : '📚'}
                      </span>
                      <div>
                        <div className="role-opt-label" style={{ color: form.role === r.value ? r.color : '#1a1a1a' }}>{r.label}</div>
                        <div className="role-opt-desc">
                          {r.value === 'RECTOR' ? 'Máxima autoridad' : r.value === 'ADMIN' ? 'Apoyo administrativo' : r.value === 'DIRECTOR' ? 'Coordinador' : 'Docente de curso'}
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              </div>

              {err && <div className="err-box">{err}</div>}

              <button type="submit" disabled={saving} className={`btn-submit ${success ? 'success-state' : ''}`}>
                {saving   ? <><Loader2 size={16} className="animate-spin" /> Creando...</> :
                 success  ? <><Check size={16} /> ¡Agregado!</> :
                 <><UserPlus size={16} /> Agregar miembro</>}
              </button>
            </form>
          </div>
        </div>
      )}
    </>
  )
}