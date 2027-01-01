'use client'

import { VerMas, PAGE } from '@/components/shared/ver-mas'
import { useEffect, useState } from 'react'
import { apiClient } from '@/lib/api/client'
import { Search, RefreshCw, ShieldOff, Shield, Loader2 } from 'lucide-react'

interface UserItem {
  id: string
  name: string
  email: string
  role: string
  is_active: boolean
  requires_2fa: boolean
  failed_attempts: number
  locked_until: string | null
  last_login: string | null
  created_at: string
}

const ROLE_COLORS: Record<string, { color: string; bg: string }> = {
  SUPERADMIN: { color: '#7c3aed', bg: '#f5f3ff' },
  RECTOR:     { color: '#2D5016', bg: '#f0f7eb' },
  ADMIN:      { color: '#0369a1', bg: '#f0f9ff' },
  DIRECTOR:   { color: '#c2410c', bg: '#fff7ed' },
  TEACHER:    { color: '#0f766e', bg: '#f0fdfa' },
  STUDENT:    { color: '#64748b', bg: '#f8fafc' },
  PARENT:     { color: '#92400e', bg: '#fffbeb' },
}

export default function UsuariosPage() {
  const [users, setUsers]       = useState<UserItem[]>([])
  const [loading, setLoading]   = useState(true)
  const [search, setSearch]     = useState('')
  const [roleFilter, setRoleFilter] = useState('ALL')
  const [acting, setActing]     = useState<string | null>(null)
  const [limit, setLimit]       = useState(PAGE)
  const [total, setTotal]       = useState(0)

  const fetchUsers = async () => {
    try {
      // El servidor filtra: la búsqueda alcanza también a quien no está en la primera página
      const { data, headers } = await apiClient.get('/auth/users/', {
        params: { page_size: limit, search: search || undefined, role: roleFilter === 'ALL' ? undefined : roleFilter },
      })
      setUsers(data)
      setTotal(Number(headers['x-total-count'] ?? data.length))
    } catch { /* ok */ } finally { setLoading(false) }
  }

  // eslint-disable-next-line react-hooks/exhaustive-deps
  useEffect(() => { fetchUsers() }, [search, roleFilter, limit])

  const filtered = users

  const handleResetPassword = async (userId: string) => {
    setActing(userId)
    try {
      await apiClient.post(`/auth/users/${userId}/reset-password/`)
      alert('Enlace enviado. El usuario elegirá su contraseña.')
    } catch { alert('Error al restablecer contraseña') }
    finally { setActing(null) }
  }

  const handleToggleActive = async (user: UserItem) => {
    setActing(user.id)
    try {
      await apiClient.patch(`/auth/users/${user.id}/`, { is_active: !user.is_active })
      setUsers((prev) => prev.map((u) => u.id === user.id ? { ...u, is_active: !u.is_active } : u))
    } catch { alert('No se pudo actualizar el usuario') } finally { setActing(null) }
  }

  const handleUnlock = async (userId: string) => {
    setActing(userId)
    try {
      await apiClient.patch(`/auth/users/${userId}/`, { locked_until: null, failed_attempts: 0 })
      setUsers((prev) => prev.map((u) => u.id === userId ? { ...u, locked_until: null, failed_attempts: 0 } : u))
    } catch { alert('No se pudo actualizar el usuario') } finally { setActing(null) }
  }

  const roles = ['ALL', 'SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER', 'STUDENT', 'PARENT']

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap');
        .usr-root { font-family: 'Poppins', sans-serif; }

        .usr-header { display:flex; align-items:flex-start; justify-content:space-between; margin-bottom:24px; gap:16px; flex-wrap:wrap; }
        .usr-title  { font-size:20px; font-weight:700; color:#1a1a1a; }
        .usr-sub    { font-size:13px; color:#888; margin-top:2px; }

        .usr-controls { display:flex; gap:10px; align-items:center; flex-wrap:wrap; }

        .usr-search-wrap {
          display: flex; align-items: center; gap: 10px;
          background: white; border: 1.5px solid #e5e7eb;
          border-radius: 10px; padding: 8px 14px;
          width: 240px; transition: border-color 0.2s;
        }
        .usr-search-wrap:focus-within { border-color: #2D5016; }
        .usr-search {
          border: none; outline: none; font-size: 13px;
          font-family: 'Poppins', sans-serif; color: #333;
          background: transparent; width: 100%;
        }
        .usr-search::placeholder { color: #bbb; }

        .usr-role-select {
          border: 1.5px solid #e5e7eb; border-radius: 10px;
          padding: 8px 14px; font-size: 13px; font-family: 'Poppins', sans-serif;
          color: #333; background: white; outline: none; cursor: pointer;
        }

        .usr-table-wrap {
          background: white; border-radius: 16px;
          box-shadow: 0 1px 4px rgba(0,0,0,0.06); overflow: hidden;
        }

        .usr-table { width: 100%; border-collapse: collapse; }
        .usr-table th {
          text-align: left; padding: 14px 20px; font-size: 11px;
          font-weight: 600; color: #999; text-transform: uppercase;
          letter-spacing: 0.5px; border-bottom: 1px solid #f0f0f0;
          background: #fafafa;
        }
        .usr-table td {
          padding: 12px 20px; font-size: 13px; color: #333;
          border-bottom: 1px solid #f9f9f9; vertical-align: middle;
        }
        .usr-table tr:last-child td { border-bottom: none; }
        .usr-table tr:hover td { background: #fafafa; }

        .usr-badge {
          display: inline-flex; align-items: center; gap: 4px;
          padding: 3px 9px; border-radius: 20px; font-size: 11px; font-weight: 600;
        }

        .usr-locked {
          display: inline-flex; align-items: center; gap: 4px;
          padding: 3px 9px; border-radius: 20px; font-size: 11px; font-weight: 600;
          color: #ef4444; background: #fef2f2;
        }

        .usr-actions { display: flex; gap: 6px; }

        .usr-btn {
          display: inline-flex; align-items: center; gap: 5px;
          padding: 5px 10px; border-radius: 7px; font-size: 11px;
          font-weight: 500; border: none; cursor: pointer;
          font-family: 'Poppins', sans-serif; transition: all 0.15s;
          white-space: nowrap;
        }

        .usr-empty { padding: 60px 20px; text-align: center; color: #aaa; font-size: 14px; }

        .sk { background: #f0f0f0; border-radius: 6px; animation: pulse 1.5s ease-in-out infinite; }
        @keyframes pulse { 0%,100%{opacity:1} 50%{opacity:0.5} }
        @keyframes spin { to { transform: rotate(360deg); } }
        .spin { animation: spin 1s linear infinite; }
      `}</style>

      <div className="usr-root">
        {/* Header */}
        <div className="usr-header">
          <div>
            <div className="usr-title">Usuarios</div>
            <div className="usr-sub">
              {loading ? '...' : `${users.length} de ${total} usuarios`}
            </div>
          </div>
          <div className="usr-controls">
            <div className="usr-search-wrap">
              <Search size={15} color="#bbb" />
              <input
                className="usr-search"
                placeholder="Buscar por nombre o email..."
                value={search}
                onChange={(e) => setSearch(e.target.value)}
              />
            </div>
            <select
              className="usr-role-select"
              value={roleFilter}
              onChange={(e) => setRoleFilter(e.target.value)}
            >
              {roles.map((r) => (
                <option key={r} value={r}>{r === 'ALL' ? 'Todos los roles' : r}</option>
              ))}
            </select>
          </div>
        </div>

        {/* Table */}
        <div className="usr-table-wrap">
          {loading ? (
            <div style={{ padding: 24, display: 'flex', flexDirection: 'column', gap: 12 }}>
              {[1,2,3,4].map(i => <div key={i} className="sk" style={{ height: 48 }} />)}
            </div>
          ) : filtered.length === 0 ? (
            <div className="usr-empty">No se encontraron usuarios</div>
          ) : (
            <table className="usr-table">
              <thead>
                <tr>
                  <th>Usuario</th>
                  <th>Rol</th>
                  <th>Estado</th>
                  <th>2FA</th>
                  <th>Último acceso</th>
                  <th>Acciones</th>
                </tr>
              </thead>
              <tbody>
                {filtered.map((u) => {
                  const roleStyle = ROLE_COLORS[u.role] ?? { color: '#666', bg: '#f4f4f4' }
                  const isLocked  = u.locked_until && new Date(u.locked_until) > new Date()
                  const isActing  = acting === u.id

                  return (
                    <tr key={u.id}>
                      <td>
                        <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                          <div style={{
                            width: 34, height: 34, borderRadius: '50%',
                            background: roleStyle.bg, border: `2px solid ${roleStyle.color}20`,
                            display: 'flex', alignItems: 'center', justifyContent: 'center',
                            color: roleStyle.color, fontWeight: 700, fontSize: 13, flexShrink: 0,
                          }}>
                            {u.name[0]}
                          </div>
                          <div>
                            <div style={{ fontWeight: 600, color: '#1a1a1a' }}>{u.name}</div>
                            <div style={{ fontSize: 11, color: '#aaa' }}>{u.email}</div>
                          </div>
                        </div>
                      </td>
                      <td>
                        <span className="usr-badge" style={{ color: roleStyle.color, background: roleStyle.bg }}>
                          {u.role}
                        </span>
                      </td>
                      <td>
                        {isLocked ? (
                          <span className="usr-locked">🔒 Bloqueado</span>
                        ) : (
                          <span className="usr-badge" style={
                            u.is_active
                              ? { color: '#22c55e', background: '#f0fdf4' }
                              : { color: '#ef4444', background: '#fef2f2' }
                          }>
                            {u.is_active ? 'Activo' : 'Inactivo'}
                          </span>
                        )}
                      </td>
                      <td>
                        <span className="usr-badge" style={
                          u.requires_2fa
                            ? { color: '#2D5016', background: '#f0f7eb' }
                            : { color: '#aaa', background: '#f4f4f4' }
                        }>
                          {u.requires_2fa ? '✓ Activo' : 'No'}
                        </span>
                      </td>
                      <td style={{ color: '#999', fontSize: 12 }}>
                        {u.last_login
                          ? new Date(u.last_login).toLocaleDateString('es-CO')
                          : 'Nunca'}
                      </td>
                      <td>
                        <div className="usr-actions">
                          {isLocked && (
                            <button
                              className="usr-btn"
                              style={{ background: '#fef2f2', color: '#ef4444' }}
                              onClick={() => handleUnlock(u.id)}
                              disabled={isActing}
                            >
                              {isActing ? <Loader2 size={11} className="spin" /> : <Shield size={11} />}
                              Desbloquear
                            </button>
                          )}
                          <button
                            className="usr-btn"
                            style={{ background: '#f0f7eb', color: '#2D5016' }}
                            onClick={() => handleResetPassword(u.id)}
                            disabled={isActing}
                          >
                            {isActing ? <Loader2 size={11} className="spin" /> : <RefreshCw size={11} />}
                            Reset pass
                          </button>
                          <button
                            className="usr-btn"
                            style={
                              u.is_active
                                ? { background: '#fef2f2', color: '#ef4444' }
                                : { background: '#f0fdf4', color: '#22c55e' }
                            }
                            onClick={() => handleToggleActive(u)}
                            disabled={isActing}
                          >
                            {isActing
                              ? <Loader2 size={11} className="spin" />
                              : u.is_active ? <ShieldOff size={11} /> : <Shield size={11} />
                            }
                            {u.is_active ? 'Desactivar' : 'Activar'}
                          </button>
                        </div>
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          )}
          <VerMas count={users.length} limit={limit} onMore={() => setLimit(limit + PAGE)} />
        </div>
      </div>
    </>
  )
}