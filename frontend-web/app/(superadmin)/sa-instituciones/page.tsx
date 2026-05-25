'use client'

import { useEffect, useState } from 'react'
import { apiClient } from '@/lib/api/client'
import { Building2, CheckCircle, XCircle, Search } from 'lucide-react'

interface Institution {
  id: string
  name: string
  nit: string
  logo_url: string | null
  primary_color: string
  secondary_color: string
  grading_min: string
  grading_max: string
  period_mode: string
  status: 'ACTIVE' | 'SUSPENDED'
  created_at: string
}

export default function InstitucionesPage() {
  const [institutions, setInstitutions] = useState<Institution[]>([])
  const [loading, setLoading]           = useState(true)
  const [search, setSearch]             = useState('')

  useEffect(() => {
    const fetch = async () => {
      try {
        const { data } = await apiClient.get<Institution[]>('/institutions/')
        setInstitutions(data)
      } catch { /* ok */ } finally { setLoading(false) }
    }
    fetch()
  }, [])

  const filtered = institutions.filter((i) =>
    i.name.toLowerCase().includes(search.toLowerCase()) ||
    i.nit.toLowerCase().includes(search.toLowerCase())
  )

  const handleToggle = async (inst: Institution) => {
    const newStatus = inst.status === 'ACTIVE' ? 'SUSPENDED' : 'ACTIVE'
    try {
      await apiClient.patch(`/institutions/${inst.id}/`, { status: newStatus })
      setInstitutions((prev) =>
        prev.map((i) => i.id === inst.id ? { ...i, status: newStatus } : i)
      )
    } catch { /* ok */ }
  }

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap');
        .inst-root { font-family: 'Poppins', sans-serif; }

        .inst-header { display:flex; align-items:center; justify-content:space-between; margin-bottom:24px; }
        .inst-title  { font-size:20px; font-weight:700; color:#1a1a1a; }
        .inst-sub    { font-size:13px; color:#888; margin-top:2px; }

        .inst-search-wrap {
          display: flex; align-items: center; gap: 10px;
          background: white; border: 1.5px solid #e5e7eb;
          border-radius: 10px; padding: 8px 14px;
          width: 260px; transition: border-color 0.2s;
        }
        .inst-search-wrap:focus-within { border-color: #2D5016; }
        .inst-search {
          border: none; outline: none; font-size: 13px;
          font-family: 'Poppins', sans-serif; color: #333;
          background: transparent; width: 100%;
        }
        .inst-search::placeholder { color: #bbb; }

        .inst-table-wrap {
          background: white; border-radius: 16px;
          box-shadow: 0 1px 4px rgba(0,0,0,0.06); overflow: hidden;
        }

        .inst-table { width: 100%; border-collapse: collapse; }
        .inst-table th {
          text-align: left; padding: 14px 20px; font-size: 11px;
          font-weight: 600; color: #999; text-transform: uppercase;
          letter-spacing: 0.5px; border-bottom: 1px solid #f0f0f0;
          background: #fafafa;
        }
        .inst-table td {
          padding: 14px 20px; font-size: 13px; color: #333;
          border-bottom: 1px solid #f9f9f9; vertical-align: middle;
        }
        .inst-table tr:last-child td { border-bottom: none; }
        .inst-table tr:hover td { background: #fafafa; }

        .inst-badge {
          display: inline-flex; align-items: center; gap: 5px;
          padding: 4px 10px; border-radius: 20px; font-size: 11px; font-weight: 600;
        }

        .inst-color-dot {
          width: 16px; height: 16px; border-radius: 50%;
          border: 2px solid #e5e7eb; display: inline-block;
        }

        .inst-toggle {
          display: inline-flex; align-items: center; gap: 6px;
          padding: 6px 12px; border-radius: 8px; font-size: 12px;
          font-weight: 500; border: none; cursor: pointer;
          font-family: 'Poppins', sans-serif; transition: all 0.15s;
        }

        .inst-empty { padding: 60px 20px; text-align: center; color: #aaa; font-size: 14px; }

        .sk { background: #f0f0f0; border-radius: 6px; animation: pulse 1.5s ease-in-out infinite; }
        @keyframes pulse { 0%,100%{opacity:1} 50%{opacity:0.5} }
      `}</style>

      <div className="inst-root">
        {/* Header */}
        <div className="inst-header">
          <div>
            <div className="inst-title">Instituciones</div>
            <div className="inst-sub">
              {loading ? '...' : `${institutions.length} institución${institutions.length !== 1 ? 'es' : ''} registrada${institutions.length !== 1 ? 's' : ''}`}
            </div>
          </div>
          <div className="inst-search-wrap">
            <Search size={15} color="#bbb" />
            <input
              className="inst-search"
              placeholder="Buscar por nombre o NIT..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
            />
          </div>
        </div>

        {/* Table */}
        <div className="inst-table-wrap">
          {loading ? (
            <div style={{ padding: 24, display: 'flex', flexDirection: 'column', gap: 12 }}>
              {[1,2,3].map(i => <div key={i} className="sk" style={{ height: 48 }} />)}
            </div>
          ) : filtered.length === 0 ? (
            <div className="inst-empty">
              <Building2 size={40} color="#ddd" style={{ marginBottom: 12 }} />
              <div>No se encontraron instituciones</div>
            </div>
          ) : (
            <table className="inst-table">
              <thead>
                <tr>
                  <th>Institución</th>
                  <th>NIT</th>
                  <th>Período</th>
                  <th>Notas</th>
                  <th>Colores</th>
                  <th>Estado</th>
                  <th>Creada</th>
                  <th></th>
                </tr>
              </thead>
              <tbody>
                {filtered.map((inst) => (
                  <tr key={inst.id}>
                    <td>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                        <div style={{
                          width: 36, height: 36, borderRadius: 10,
                          background: inst.primary_color,
                          display: 'flex', alignItems: 'center', justifyContent: 'center',
                          color: 'white', fontWeight: 700, fontSize: 14, flexShrink: 0,
                        }}>
                          {inst.name[0]}
                        </div>
                        <div>
                          <div style={{ fontWeight: 600, color: '#1a1a1a' }}>{inst.name}</div>
                          <div style={{ fontSize: 11, color: '#aaa' }}>{inst.id.slice(0, 8)}...</div>
                        </div>
                      </div>
                    </td>
                    <td style={{ color: '#666' }}>{inst.nit}</td>
                    <td style={{ color: '#666' }}>{inst.period_mode}</td>
                    <td style={{ color: '#666' }}>{inst.grading_min} – {inst.grading_max}</td>
                    <td>
                      <div style={{ display: 'flex', gap: 6 }}>
                        <span className="inst-color-dot" style={{ background: inst.primary_color }} title={inst.primary_color} />
                        <span className="inst-color-dot" style={{ background: inst.secondary_color }} title={inst.secondary_color} />
                      </div>
                    </td>
                    <td>
                      <span
                        className="inst-badge"
                        style={
                          inst.status === 'ACTIVE'
                            ? { color: '#22c55e', background: '#f0fdf4' }
                            : { color: '#ef4444', background: '#fef2f2' }
                        }
                      >
                        {inst.status === 'ACTIVE'
                          ? <><CheckCircle size={11} /> Activa</>
                          : <><XCircle size={11} /> Suspendida</>
                        }
                      </span>
                    </td>
                    <td style={{ color: '#999', fontSize: 12 }}>
                      {new Date(inst.created_at).toLocaleDateString('es-CO')}
                    </td>
                    <td>
                      <button
                        className="inst-toggle"
                        style={
                          inst.status === 'ACTIVE'
                            ? { background: '#fef2f2', color: '#ef4444' }
                            : { background: '#f0fdf4', color: '#22c55e' }
                        }
                        onClick={() => handleToggle(inst)}
                      >
                        {inst.status === 'ACTIVE' ? <><XCircle size={12} /> Suspender</> : <><CheckCircle size={12} /> Activar</>}
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
      </div>
    </>
  )
}