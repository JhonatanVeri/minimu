'use client'

import { useEffect, useState } from 'react'
import { useRouter } from 'next/navigation'
import { apiClient } from '@/lib/api/client'
import {
  BookOpen, Users, Calendar, ChevronRight, Search,
} from 'lucide-react'

interface Course {
  id:              string
  subject:         { id: string; name: string }
  group:           { id: string; name: string }
  academic_period: { id: string; name: string; is_active: boolean }
  institution:     { id: string; name: string }
}

export default function CursosPage() {
  const router = useRouter()
  const [courses, setCourses] = useState<Course[]>([])
  const [loading, setLoading] = useState(true)
  const [search,  setSearch]  = useState('')
  const [tab,     setTab]     = useState<'active' | 'all'>('active')

  useEffect(() => {
    const load = async () => {
      setLoading(true)
      try {
        const res = await apiClient.get('/academic/courses/').catch(() => ({ data: [] }))
        setCourses(res.data as Course[])
      } catch { } finally { setLoading(false) }
    }
    load()
  }, [])

  const filtered = courses
    .filter(c => tab === 'active' ? c.academic_period?.is_active : true)
    .filter(c =>
      c.subject?.name.toLowerCase().includes(search.toLowerCase()) ||
      c.group?.name.toLowerCase().includes(search.toLowerCase()) ||
      c.academic_period?.name.toLowerCase().includes(search.toLowerCase())
    )

  return (
    <>
      <style>{`
        @keyframes fadeUp  { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }

        .dc { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; }

        .dc-header {
          display:flex; align-items:flex-start; justify-content:space-between;
          margin-bottom:24px;
        }
        .dc-title { font-size:22px; font-weight:800; color:#0f2744; }
        .dc-sub   { font-size:12px; color:#5a7a9a; margin-top:3px; }

        .dc-tabs {
          display:flex; gap:4px; margin-bottom:20px;
          background:#fff; padding:5px; border-radius:13px;
          border:.5px solid rgba(15,39,68,.08); width:fit-content;
          animation:fadeUp .3s .04s ease both;
        }
        .dc-tab {
          padding:8px 20px; border-radius:10px; cursor:pointer;
          font-size:12px; font-weight:600; color:#5a7a9a;
          border:none; background:none;
          font-family:'Plus Jakarta Sans',sans-serif;
          transition:all .18s;
        }
        .dc-tab.on { background:#0f2744; color:#fff; box-shadow:0 2px 8px rgba(15,39,68,.25); }
        .dc-tab:hover:not(.on) { background:rgba(15,39,68,.06); color:#0f2744; }

        .dc-toolbar {
          display:flex; gap:12px; margin-bottom:16px;
          animation:fadeUp .3s .06s ease both;
        }
        .dc-search {
          display:flex; align-items:center; gap:9px;
          background:#fff; border:.5px solid rgba(15,39,68,.12);
          border-radius:11px; padding:10px 14px; flex:1;
          transition:border-color .2s;
        }
        .dc-search:focus-within { border-color:#3b82f6; }
        .dc-search input {
          border:none; outline:none; font-size:13px;
          font-family:'Plus Jakarta Sans',sans-serif;
          color:#0f2744; background:transparent; width:100%;
        }
        .dc-search input::placeholder { color:#9ab0c4; }

        .dc-grid {
          display:grid; grid-template-columns:repeat(auto-fill,minmax(300px,1fr));
          gap:14px; animation:fadeUp .3s .08s ease both;
        }

        .dc-card {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(15,39,68,.07);
          padding:22px; cursor:pointer;
          transition:transform .2s, box-shadow .2s;
          display:flex; flex-direction:column; gap:14px;
        }
        .dc-card:hover { transform:translateY(-2px); box-shadow:0 8px 24px rgba(15,39,68,.1); }

        .dc-card-top { display:flex; align-items:flex-start; justify-content:space-between; }

        .dc-card-ico {
          width:46px; height:46px; border-radius:13px;
          background:rgba(59,130,246,.1);
          display:flex; align-items:center; justify-content:center;
          flex-shrink:0;
        }

        .dc-card-name  { font-size:15px; font-weight:800; color:#0f2744; line-height:1.3; }
        .dc-card-period{ font-size:11px; color:#5a7a9a; margin-top:3px; }

        .dc-badge-active {
          font-size:10px; font-weight:700; padding:3px 10px; border-radius:20px;
          background:rgba(16,185,129,.1); color:#059669;
        }
        .dc-badge-inactive {
          font-size:10px; font-weight:700; padding:3px 10px; border-radius:20px;
          background:rgba(107,114,128,.1); color:#6b7280;
        }

        .dc-card-info {
          display:flex; flex-direction:column; gap:7px;
          padding-top:14px; border-top:.5px solid rgba(15,39,68,.06);
        }
        .dc-card-info-row {
          display:flex; align-items:center; gap:8px;
          font-size:12px; color:#5a7a9a;
        }

        .dc-card-footer {
          display:flex; align-items:center; justify-content:space-between;
          padding-top:12px; border-top:.5px solid rgba(15,39,68,.06);
        }
        .dc-card-action {
          display:flex; align-items:center; gap:5px;
          font-size:12px; font-weight:700; color:#3b82f6;
        }

        .dc-empty {
          grid-column:1/-1; padding:60px 20px; text-align:center;
          color:#9ab0c4; font-size:13px;
          background:#fff; border-radius:16px;
          border:.5px solid rgba(15,39,68,.07);
        }

        .sk { background:rgba(15,39,68,.07); border-radius:12px; animation:skPulse 1.5s ease-in-out infinite; }
      `}</style>

      <div className="dc">

        {/* Header */}
        <div className="dc-header">
          <div>
            <div className="dc-title">Mis Cursos</div>
            <div className="dc-sub">
              {loading ? '...' : `${filtered.length} curso${filtered.length !== 1 ? 's' : ''}`}
            </div>
          </div>
        </div>

        {/* Tabs */}
        <div className="dc-tabs">
          <button className={`dc-tab${tab === 'active' ? ' on' : ''}`} onClick={() => setTab('active')}>
            Activos
          </button>
          <button className={`dc-tab${tab === 'all' ? ' on' : ''}`} onClick={() => setTab('all')}>
            Todos
          </button>
        </div>

        {/* Toolbar */}
        <div className="dc-toolbar">
          <div className="dc-search">
            <Search size={15} color="#9ab0c4" />
            <input
              placeholder="Buscar por materia, grupo o período..."
              value={search}
              onChange={e => setSearch(e.target.value)}
            />
          </div>
        </div>

        {/* Cards */}
        <div className="dc-grid">
          {loading ? (
            [1,2,3].map(i => <div key={i} className="sk" style={{ height: 200 }} />)
          ) : filtered.length === 0 ? (
            <div className="dc-empty">
              <BookOpen size={36} color="#c5d5e4" style={{ marginBottom:10 }} />
              <div>{search ? 'Sin resultados para tu búsqueda' : 'No tienes cursos asignados aún'}</div>
            </div>
          ) : (
            filtered.map(c => (
              <div key={c.id} className="dc-card" onClick={() => router.push(`/d-actividades`)}>
                <div className="dc-card-top">
                  <div className="dc-card-ico">
                    <BookOpen size={20} color="#3b82f6" strokeWidth={2} />
                  </div>
                  <span className={c.academic_period?.is_active ? 'dc-badge-active' : 'dc-badge-inactive'}>
                    {c.academic_period?.is_active ? 'Activo' : 'Inactivo'}
                  </span>
                </div>

                <div>
                  <div className="dc-card-name">{c.subject?.name}</div>
                  <div className="dc-card-period">{c.academic_period?.name}</div>
                </div>

                <div className="dc-card-info">
                  <div className="dc-card-info-row">
                    <Users size={13} color="#9ab0c4" />
                    Grupo {c.group?.name}
                  </div>
                  <div className="dc-card-info-row">
                    <Calendar size={13} color="#9ab0c4" />
                    {c.academic_period?.name}
                  </div>
                </div>

                <div className="dc-card-footer">
                  <div className="dc-card-action">
                    Ver actividades
                    <ChevronRight size={13} />
                  </div>
                </div>
              </div>
            ))
          )}
        </div>
      </div>
    </>
  )
}