'use client'

import { useEffect, useState } from 'react'
import { useAuthStore } from '@/stores/auth.store'
import { institutionsService } from '@/lib/api/institutions.service'
import { academicService } from '@/lib/api/academic.service'
import { studentsService } from '@/lib/api/students.service'
import {
  AreaChart, Area, BarChart, Bar,
  XAxis, YAxis, Tooltip, ResponsiveContainer,
  CartesianGrid, PieChart, Pie, Cell
} from 'recharts'

const areaData = [
  { m: 'Ene', v: 3.4 }, { m: 'Feb', v: 3.6 },
  { m: 'Mar', v: 3.5 }, { m: 'Abr', v: 3.8 },
  { m: 'May', v: 3.7 }, { m: 'Jun', v: 4.0 },
]
const barData = [
  { g: '6°', a: 42, r: 5 }, { g: '7°', a: 38, r: 8 },
  { g: '8°', a: 45, r: 3 }, { g: '9°', a: 36, r: 10 },
  { g: '10°', a: 50, r: 4 }, { g: '11°', a: 44, r: 6 },
]
const pieData = [
  { name: 'Aprobados', value: 74, color: '#2E5E1E' },
  { name: 'En proceso', value: 18, color: '#C9A84C' },
  { name: 'En riesgo',  value:  8, color: '#f87171' },
]

interface TooltipProps { active?: boolean; payload?: { value: number | string }[]; label?: string }

const TT = ({ active, payload, label }: TooltipProps) =>
  active && payload?.length ? (
    <div style={{ background:'#1a2e10', border:'none', borderRadius:10, padding:'10px 14px', fontFamily:'DM Sans,sans-serif', fontSize:12 }}>
      <div style={{ color:'rgba(255,255,255,.5)', marginBottom:3 }}>{label}</div>
      {payload.map((p, i) => (
        <div key={i} style={{ color:'white', fontWeight:700 }}>{p.value}</div>
      ))}
    </div>
  ) : null

export default function DashboardPage() {
  const { user, institution } = useAuthStore()
  const [stats, setStats] = useState({ students: 0, staff: 0, grades: 0, periods: 0 })
  const [loading, setLoading] = useState(!!institution?.id)

  useEffect(() => {
    if (!institution?.id) return
    Promise.allSettled([
      studentsService.getAll(institution.id),
      institutionsService.getStaff(institution.id),
      academicService.getGrades(institution.id),
      academicService.getPeriods(institution.id),
    ]).then(([s, st, g, p]) => {
      setStats({
        students: s.status  === 'fulfilled' ? s.value.length  : 0,
        staff:    st.status === 'fulfilled' ? st.value.length : 0,
        grades:   g.status  === 'fulfilled' ? g.value.length  : 0,
        periods:  p.status  === 'fulfilled' ? p.value.length  : 0,
      })
    }).finally(() => setLoading(false))
  }, [institution?.id])

  const firstName = user?.name?.split(' ')[0] ?? 'Admin'
  const today = new Date().toLocaleDateString('es-CO', { weekday:'long', day:'numeric', month:'long' })

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Syne:wght@600;700;800&family=Outfit:wght@300;400;500;600;700&display=swap');
        .db {
          font-family: 'Outfit', sans-serif;
          min-height: 100vh;
          background: #f4f5f0;
          padding: 32px 36px;
        }

        /* ───── HEADER ───── */
        .db-top {
          display: flex;
          justify-content: space-between;
          align-items: flex-start;
          margin-bottom: 36px;
          animation: fadeDown .6s ease forwards;
        }
        .db-greeting {
          font-family: 'Syne', sans-serif;
          font-size: 30px;
          color: #1a1a1a;
          line-height: 1.1;
        }
        .db-greeting em { color: #2E5E1E; font-style: normal; }
        .db-date { font-size: 13px; color: #9a9a8a; margin-top: 4px; font-weight: 400; }

        .db-inst-pill {
          display: flex;
          align-items: center;
          gap: 10px;
          background: white;
          border-radius: 40px;
          padding: 10px 18px 10px 10px;
          box-shadow: 0 2px 12px rgba(0,0,0,.06);
        }
        .db-inst-avatar {
          width: 36px; height: 36px;
          border-radius: 50%;
          background: linear-gradient(135deg,#2E5E1E,#3d7a25);
          display: flex; align-items: center; justify-content: center;
          color: white; font-weight: 800; font-size: 14px;
        }
        .db-inst-name { font-size: 13px; font-weight: 600; color: #1a1a1a; }
        .db-inst-role { font-size: 11px; color: #9a9a8a; }
        .db-online { width: 8px; height: 8px; border-radius: 50%; background: #4ade80; margin-left: 4px; box-shadow: 0 0 0 2px #dcfce7; }

        /* ───── HERO ROW ───── */
        .db-hero {
          display: grid;
          grid-template-columns: 1.4fr 1fr 1fr;
          gap: 18px;
          margin-bottom: 20px;
        }

        /* Big hero card */
        .hero-main {
          background: linear-gradient(145deg, #1e3d0f 0%, #2E5E1E 50%, #3d7a25 100%);
          border-radius: 24px;
          padding: 32px;
          position: relative;
          overflow: hidden;
          animation: fadeUp .5s ease .05s forwards;
          opacity: 0;
          min-height: 200px;
          display: flex;
          flex-direction: column;
          justify-content: space-between;
        }
        .hero-main::before {
          content: '';
          position: absolute;
          width: 260px; height: 260px;
          border-radius: 50%;
          background: rgba(255,255,255,.05);
          top: -80px; right: -80px;
        }
        .hero-main::after {
          content: '';
          position: absolute;
          width: 140px; height: 140px;
          border-radius: 50%;
          background: rgba(201,168,76,.12);
          bottom: -40px; left: 40px;
        }
        .hero-tag {
          display: inline-flex;
          align-items: center;
          gap: 6px;
          background: rgba(201,168,76,.2);
          border: 1px solid rgba(201,168,76,.35);
          color: #C9A84C;
          font-size: 11px; font-weight: 700;
          padding: 5px 12px; border-radius: 20px;
          width: fit-content; margin-bottom: 16px;
          letter-spacing: .5px;
        }
        .hero-num {
          font-family: 'Syne', sans-serif;
          font-size: 64px; font-weight: 400;
          color: white; line-height: 1;
          position: relative; z-index: 1;
        }
        .hero-num-label { font-size: 14px; color: rgba(255,255,255,.6); margin-top: 6px; font-weight: 400; }
        .hero-bottom {
          display: flex;
          justify-content: space-between;
          align-items: flex-end;
          position: relative; z-index: 1;
        }
        .hero-sub-val  { font-size: 20px; font-weight: 800; color: white; line-height: 1; }
        .hero-sub-lbl  { font-size: 11px; color: rgba(255,255,255,.5); margin-top: 2px; }
        .hero-icon-wrap {
          width: 56px; height: 56px;
          border-radius: 16px;
          background: rgba(255,255,255,.12);
          display: flex; align-items: center; justify-content: center;
        }

        /* Side metric cards */
        .metric-card {
          border-radius: 24px;
          padding: 26px;
          display: flex;
          flex-direction: column;
          justify-content: space-between;
          position: relative;
          overflow: hidden;
          animation: fadeUp .5s ease forwards;
          opacity: 0;
          min-height: 200px;
        }
        .metric-card.gold {
          background: linear-gradient(145deg, #a87828, #C9A84C, #d4b86a);
          animation-delay: .1s;
        }
        .metric-card.dark {
          background: linear-gradient(145deg, #0f2008, #1a3a0f, #2a5a1a);
          animation-delay: .15s;
        }
        .metric-card::before {
          content: '';
          position: absolute;
          width: 180px; height: 180px;
          border-radius: 50%;
          background: rgba(255,255,255,.06);
          top: -60px; right: -60px;
        }
        .mc-label {
          font-size: 11px; font-weight: 700;
          color: rgba(255,255,255,.6);
          text-transform: uppercase; letter-spacing: .8px;
        }
        .mc-value {
          font-family: 'Syne', sans-serif;
          font-size: 52px; color: white; line-height: 1;
          position: relative; z-index: 1;
        }
        .mc-sub { font-size: 12px; color: rgba(255,255,255,.55); font-weight: 400; }
        .mc-icon {
          width: 48px; height: 48px;
          border-radius: 14px;
          background: rgba(255,255,255,.15);
          display: flex; align-items: center; justify-content: center;
          position: relative; z-index: 1;
        }

        /* ───── CHARTS ROW ───── */
        .db-charts {
          display: grid;
          grid-template-columns: 1.2fr 1fr 0.9fr;
          gap: 18px;
          margin-bottom: 20px;
        }

        .chart-card {
          background: white;
          border-radius: 22px;
          padding: 24px;
          box-shadow: 0 2px 16px rgba(0,0,0,.04);
          animation: fadeUp .5s ease forwards;
          opacity: 0;
        }
        .chart-card:nth-child(1) { animation-delay: .2s; }
        .chart-card:nth-child(2) { animation-delay: .25s; }
        .chart-card:nth-child(3) { animation-delay: .3s; }
        .cc-title { font-size: 15px; font-weight: 700; color: #1a1a1a; margin-bottom: 2px; }
        .cc-sub   { font-size: 11px; color: #bbb; margin-bottom: 20px; }

        /* Donut legend */
        .pie-legend { display: flex; flex-direction: column; gap: 10px; margin-top: 16px; }
        .pie-row { display: flex; align-items: center; justify-content: space-between; }
        .pie-dot-lbl { display: flex; align-items: center; gap: 8px; font-size: 12px; color: #555; }
        .pie-dot { width: 10px; height: 10px; border-radius: 3px; }
        .pie-pct { font-size: 13px; font-weight: 700; color: #1a1a1a; }

        /* ───── BOTTOM ROW ───── */
        .db-bottom {
          display: grid;
          grid-template-columns: 1.5fr 1fr;
          gap: 18px;
        }

        .tbl-card {
          background: white;
          border-radius: 22px;
          padding: 24px;
          box-shadow: 0 2px 16px rgba(0,0,0,.04);
          animation: fadeUp .5s ease .3s forwards;
          opacity: 0;
        }
        .tbl-head { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
        .tbl-see  { font-size: 12px; color: #2E5E1E; font-weight: 600; cursor: pointer; }
        .tbl { width: 100%; border-collapse: collapse; }
        .tbl th { font-size: 10px; color: #c0c0b0; font-weight: 600; text-transform: uppercase; letter-spacing: .5px; text-align: left; padding-bottom: 12px; border-bottom: 1px solid #f5f5ef; }
        .tbl td { padding: 11px 0; border-bottom: 1px solid #f9f9f5; font-size: 13px; color: #444; }
        .tbl tr:last-child td { border: none; }
        .td-user { display: flex; align-items: center; gap: 10px; }
        .td-av { width: 32px; height: 32px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 13px; font-weight: 800; color: white; flex-shrink: 0; }
        .td-name { font-weight: 600; font-size: 13px; color: #1a1a1a; }
        .td-email { font-size: 11px; color: #aaa; }
        .chip { display: inline-flex; align-items: center; padding: 3px 10px; border-radius: 20px; font-size: 11px; font-weight: 600; }
        .chip-g { background: #f0fdf4; color: #16a34a; }
        .chip-y { background: #fffbeb; color: #d97706; }
        .chip-b { background: #eff6ff; color: #3b82f6; }
        .chip-r { background: #fef2f2; color: #ef4444; }

        /* Quick actions */
        .qa-card {
          background: white;
          border-radius: 22px;
          padding: 24px;
          box-shadow: 0 2px 16px rgba(0,0,0,.04);
          animation: fadeUp .5s ease .35s forwards;
          opacity: 0;
        }
        .qa-list { display: flex; flex-direction: column; gap: 10px; margin-top: 16px; }
        .qa-item {
          display: flex; align-items: center; gap: 14px;
          padding: 14px 16px;
          border-radius: 14px;
          background: #f7f8f4;
          cursor: pointer;
          transition: all .2s;
          border: 1px solid transparent;
        }
        .qa-item:hover { background: #f0fdf4; border-color: #bbf7d0; transform: translateX(3px); }
        .qa-ico { width: 40px; height: 40px; border-radius: 12px; display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
        .qa-title { font-size: 13px; font-weight: 600; color: #1a1a1a; }
        .qa-desc  { font-size: 11px; color: #aaa; margin-top: 1px; }
        .qa-arrow { margin-left: auto; color: #ccc; font-size: 18px; }

        /* Skeletons */
        .sk { background: linear-gradient(90deg,#f0efe8 25%,#e8e7e0 50%,#f0efe8 75%); background-size:200% 100%; animation:shimmer 1.5s infinite; border-radius:8px; display:inline-block; }

        /* Keyframes */
        @keyframes shimmer { 0%{background-position:200% 0} 100%{background-position:-200% 0} }
        @keyframes fadeDown { from{opacity:0;transform:translateY(-20px)} to{opacity:1;transform:translateY(0)} }
        @keyframes fadeUp   { from{opacity:0;transform:translateY(20px)}  to{opacity:1;transform:translateY(0)} }
      `}</style>

      <div className="db">

        {/* ── HEADER ── */}
        <div className="db-top">
          <div>
            <div className="db-greeting">
              Hola, <em>{firstName}</em> 👋
            </div>
            <div className="db-date">{today}</div>
          </div>
          <div className="db-inst-pill">
            <div className="db-inst-avatar">
              {institution?.name?.[0] ?? 'M'}
            </div>
            <div>
              <div className="db-inst-name">{institution?.name ?? 'MINIMU'}</div>
              <div className="db-inst-role">{user?.role}</div>
            </div>
            <div className="db-online" />
          </div>
        </div>

        {/* ── HERO ROW ── */}
        <div className="db-hero">
          {/* Main card — Estudiantes */}
          <div className="hero-main">
            <div>
              <div className="hero-tag">
                <svg width="10" height="10" viewBox="0 0 24 24" fill="currentColor"><circle cx="12" cy="12" r="6"/></svg>
                ACTIVO
              </div>
              <div className="hero-num">
                {loading ? <span className="sk" style={{width:80,height:60}}/> : stats.students}
              </div>
              <div className="hero-num-label">estudiantes matriculados</div>
            </div>
            <div className="hero-bottom">
              <div style={{display:'flex',gap:28}}>
                <div>
                  <div className="hero-sub-val">{stats.grades}</div>
                  <div className="hero-sub-lbl">Grados</div>
                </div>
                <div>
                  <div className="hero-sub-val">{stats.periods}</div>
                  <div className="hero-sub-lbl">Períodos</div>
                </div>
              </div>
              <div className="hero-icon-wrap">
                <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth="1.8">
                  <path d="M22 10v6M2 10l10-5 10 5-10 5z"/>
                  <path d="M6 12v5c3 3 9 3 12 0v-5"/>
                </svg>
              </div>
            </div>
          </div>

          {/* Docentes */}
          <div className="metric-card gold">
            <div>
              <div className="mc-label">Docentes y Staff</div>
              <div className="mc-value">
                {loading ? <span className="sk" style={{width:60,height:52,background:'rgba(255,255,255,.2)'}}/> : stats.staff}
              </div>
            </div>
            <div style={{display:'flex',justifyContent:'space-between',alignItems:'flex-end',position:'relative',zIndex:1}}>
              <div className="mc-sub">miembros activos</div>
              <div className="mc-icon">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth="1.8">
                  <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/>
                  <circle cx="9" cy="7" r="4"/>
                  <path d="M23 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/>
                </svg>
              </div>
            </div>
          </div>

          {/* Institución */}
          <div className="metric-card dark">
            <div>
              <div className="mc-label">Estado sistema</div>
              <div style={{fontSize:22,fontWeight:800,color:'white',marginTop:12,lineHeight:1}}>
                {institution?.status ?? 'ACTIVE'}
              </div>
              <div style={{fontSize:12,color:'rgba(255,255,255,.5)',marginTop:4}}>
                {institution?.period_mode ?? 'SEMESTER'}
              </div>
            </div>
            <div style={{display:'flex',justifyContent:'space-between',alignItems:'flex-end',position:'relative',zIndex:1}}>
              <div>
                <div style={{fontSize:18,fontWeight:800,color:'white'}}>{institution?.grading_min ?? 0} – {institution?.grading_max ?? 5}</div>
                <div className="mc-sub">escala de calificación</div>
              </div>
              <div className="mc-icon">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth="1.8">
                  <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
                </svg>
              </div>
            </div>
          </div>
        </div>

        {/* ── CHARTS ── */}
        <div className="db-charts">

          {/* Area */}
          <div className="chart-card">
            <div className="cc-title">Evolución del promedio</div>
            <div className="cc-sub">Tendencia de los últimos 6 meses</div>
            <ResponsiveContainer width="100%" height={180}>
              <AreaChart data={areaData} margin={{top:4,right:4,left:-24,bottom:0}}>
                <defs>
                  <linearGradient id="ag" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%"  stopColor="#2E5E1E" stopOpacity={.25}/>
                    <stop offset="95%" stopColor="#2E5E1E" stopOpacity={0}/>
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" stroke="#f0efe8" />
                <XAxis dataKey="m" tick={{fontSize:11,fill:'#bbb',fontFamily:'DM Sans'}} axisLine={false} tickLine={false}/>
                <YAxis domain={[3,5]} tick={{fontSize:11,fill:'#bbb',fontFamily:'DM Sans'}} axisLine={false} tickLine={false}/>
                <Tooltip content={<TT />} />
                <Area type="monotone" dataKey="v" stroke="#2E5E1E" strokeWidth={2.5} fill="url(#ag)" dot={{fill:'#2E5E1E',r:4,strokeWidth:0}} activeDot={{r:6}}/>
              </AreaChart>
            </ResponsiveContainer>
          </div>

          {/* Bar */}
          <div className="chart-card">
            <div className="cc-title">Aprobados por grado</div>
            <div className="cc-sub">Período actual</div>
            <ResponsiveContainer width="100%" height={180}>
              <BarChart data={barData} margin={{top:4,right:4,left:-28,bottom:0}} barSize={9} barGap={3}>
                <CartesianGrid strokeDasharray="3 3" stroke="#f0efe8" />
                <XAxis dataKey="g" tick={{fontSize:10,fill:'#bbb',fontFamily:'DM Sans'}} axisLine={false} tickLine={false}/>
                <YAxis tick={{fontSize:10,fill:'#bbb',fontFamily:'DM Sans'}} axisLine={false} tickLine={false}/>
                <Tooltip content={<TT />} />
                <Bar dataKey="a" fill="#2E5E1E" radius={[5,5,0,0]}/>
                <Bar dataKey="r" fill="#fca5a5" radius={[5,5,0,0]}/>
              </BarChart>
            </ResponsiveContainer>
          </div>

          {/* Donut */}
          <div className="chart-card">
            <div className="cc-title">Distribución general</div>
            <div className="cc-sub">Estudiantes por estado</div>
            <ResponsiveContainer width="100%" height={130}>
              <PieChart>
                <Pie data={pieData} cx="50%" cy="50%" innerRadius={40} outerRadius={62} paddingAngle={3} dataKey="value" startAngle={90} endAngle={-270}>
                  {pieData.map((e, i) => <Cell key={i} fill={e.color} strokeWidth={0}/>)}
                </Pie>
              </PieChart>
            </ResponsiveContainer>
            <div className="pie-legend">
              {pieData.map(p => (
                <div className="pie-row" key={p.name}>
                  <div className="pie-dot-lbl">
                    <div className="pie-dot" style={{background:p.color}}/>
                    {p.name}
                  </div>
                  <div className="pie-pct">{p.value}%</div>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* ── BOTTOM ── */}
        <div className="db-bottom">

          {/* Activity table */}
          <div className="tbl-card">
            <div className="tbl-head">
              <div className="cc-title">Actividad reciente</div>
              <div className="tbl-see">Ver todo →</div>
            </div>
            <table className="tbl">
              <thead>
                <tr>
                  <th>Usuario</th>
                  <th>Rol</th>
                  <th>Estado</th>
                  <th>Acción</th>
                </tr>
              </thead>
              <tbody>
                {[
                  { name:'Super Admin',  email:'admin@minimu.com',   role:'SUPERADMIN', st:'Activo',    ac:'Login',      c1:'chip-g', c2:'chip-b', av:'#2E5E1E' },
                  { name:'Sin asignar', email:'—',                   role:'RECTOR',     st:'Pendiente', ac:'Configurar', c1:'chip-y', c2:'chip-y', av:'#C9A84C' },
                  { name:'Sin asignar', email:'—',                   role:'DOCENTE',    st:'Pendiente', ac:'Agregar',    c1:'chip-y', c2:'chip-b', av:'#6b7280' },
                ].map((r, i) => (
                  <tr key={i}>
                    <td>
                      <div className="td-user">
                        <div className="td-av" style={{background:r.av}}>{r.name[0]}</div>
                        <div>
                          <div className="td-name">{r.name}</div>
                          <div className="td-email">{r.email}</div>
                        </div>
                      </div>
                    </td>
                    <td style={{fontSize:11,color:'#999',fontWeight:500}}>{r.role}</td>
                    <td><span className={`chip ${r.c1}`}>{r.st}</span></td>
                    <td><span className={`chip ${r.c2}`} style={{cursor:'pointer'}}>{r.ac}</span></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* Quick actions */}
          <div className="qa-card">
            <div className="cc-title">Acciones rápidas</div>
            <div className="cc-sub">Configura tu institución</div>
            <div className="qa-list">
              {[
                { label:'Agregar staff',        desc:'Invitar rector o docente',   color:'#2E5E1E', bg:'#f0fdf4', href:'/staff',                  icon:'M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2M12 7a4 4 0 1 0 0-8 4 4 0 0 0 0 8z' },
                { label:'Crear período',        desc:'Iniciar año/semestre',        color:'#C9A84C', bg:'#fffbeb', href:'/academico/periodos',      icon:'M8 2v4M16 2v4M3 10h18M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2z' },
                { label:'Registrar grados',     desc:'Configurar estructura',       color:'#3b82f6', bg:'#eff6ff', href:'/academico/grados',        icon:'M4 6h16M4 12h16M4 18h7' },
                { label:'Configuración',        desc:'Datos de la institución',     color:'#8b5cf6', bg:'#f5f3ff', href:'/configuracion',           icon:'M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83-2.83l.06-.06A1.65 1.65 0 0 0 4.68 15a1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83l.06.06A1.65 1.65 0 0 0 9 4.68a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 2.83l-.06.06A1.65 1.65 0 0 0 19.4 9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z' },
              ].map(q => (
                <div className="qa-item" key={q.label} onClick={() => window.location.href = q.href}>
                  <div className="qa-ico" style={{background:q.bg}}>
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke={q.color} strokeWidth="2" strokeLinecap="round">
                      <path d={q.icon}/>
                    </svg>
                  </div>
                  <div>
                    <div className="qa-title">{q.label}</div>
                    <div className="qa-desc">{q.desc}</div>
                  </div>
                  <div className="qa-arrow">›</div>
                </div>
              ))}
            </div>
          </div>
        </div>

      </div>
    </>
  )
}