'use client'

import { useEffect, useState } from 'react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { ChevronLeft, ChevronRight, Calendar } from 'lucide-react'

interface CalendarEvent {
  id: string
  title: string
  description?: string
  start_date: string
  end_date?: string
  event_type?: string
}

const EVENT_TYPES = [
  { val: 'ACADEMIC',       label: 'Académico',       color: '#3b82f6' },
  { val: 'ADMINISTRATIVE', label: 'Administrativo',  color: '#8b5cf6' },
  { val: 'CULTURAL',       label: 'Cultural',        color: '#f59e0b' },
  { val: 'SPORTS',         label: 'Deportivo',       color: '#22c55e' },
  { val: 'HOLIDAY',        label: 'Festivo',         color: '#ef4444' },
  { val: 'OTHER',          label: 'Otro',            color: '#6b7280' },
]

const DAYS   = ['Dom', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb']
const MONTHS = ['Enero','Febrero','Marzo','Abril','Mayo','Junio','Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre']

export default function DocenteCalendarioPage() {
  const { institution } = useAuthStore()
  const [events, setEvents]     = useState<CalendarEvent[]>([])
  const [loading, setLoading]   = useState(true)
  const [selectedDay, setSelectedDay] = useState<number | null>(null)

  const today = new Date()
  const [viewYear,  setViewYear]  = useState(today.getFullYear())
  const [viewMonth, setViewMonth] = useState(today.getMonth())

  const primary   = institution?.primary_color   ?? '#0f2744'
  const secondary = institution?.secondary_color ?? '#3b82f6'

  useEffect(() => { loadEvents() }, [])

  const loadEvents = async () => {
    setLoading(true)
    try {
      const res = await apiClient.get('/calendar/')
      const list = Array.isArray(res.data) ? res.data : (res.data as { value: CalendarEvent[] }).value ?? []
      setEvents(list)
    } catch { setEvents([]) } finally { setLoading(false) }
  }

  const prevMonth = () => { if (viewMonth === 0) { setViewMonth(11); setViewYear(y => y - 1) } else setViewMonth(m => m - 1) }
  const nextMonth = () => { if (viewMonth === 11) { setViewMonth(0); setViewYear(y => y + 1) } else setViewMonth(m => m + 1) }

  const firstDay    = new Date(viewYear, viewMonth, 1).getDay()
  const daysInMonth = new Date(viewYear, viewMonth + 1, 0).getDate()

  const getEventsForDay = (day: number) =>
    events.filter(e => {
      const d = new Date(e.start_date)
      return d.getFullYear() === viewYear && d.getMonth() === viewMonth && d.getDate() === day
    })

  const getColor = (type?: string) => EVENT_TYPES.find(t => t.val === type)?.color ?? '#6b7280'

  const upcomingEvents = events
    .filter(e => new Date(e.start_date) >= today)
    .sort((a, b) => new Date(a.start_date).getTime() - new Date(b.start_date).getTime())
    .slice(0, 6)

  const selectedDayEvents = selectedDay ? getEventsForDay(selectedDay) : []

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');
        @keyframes fadeUp { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }

        .cal { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; }
        .cal-header { margin-bottom:24px; }
        .cal-title { font-size:22px; font-weight:800; color:#0f2744; }
        .cal-sub   { font-size:12px; color:#6b8070; margin-top:3px; }

        .cal-grid { display:grid; grid-template-columns:1fr 300px; gap:16px; }

        .cal-card {
          background:#fff; border-radius:18px;
          border:.5px solid rgba(15,39,68,.07); overflow:hidden;
        }
        .cal-nav {
          display:flex; align-items:center; justify-content:space-between;
          padding:16px 20px; border-bottom:.5px solid rgba(15,39,68,.06);
        }
        .cal-nav-btn {
          width:32px; height:32px; border-radius:8px;
          border:none; background:rgba(15,39,68,.06); cursor:pointer;
          display:flex; align-items:center; justify-content:center; transition:background .15s;
        }
        .cal-nav-btn:hover { background:rgba(15,39,68,.12); }
        .cal-nav-title { font-size:15px; font-weight:800; color:#0f2744; }

        .cal-days-hdr {
          display:grid; grid-template-columns:repeat(7,1fr);
          padding:10px 12px 6px;
        }
        .cal-day-hdr {
          text-align:center; font-size:10px; font-weight:700;
          color:#9aab9f; text-transform:uppercase; letter-spacing:.5px;
        }
        .cal-days {
          display:grid; grid-template-columns:repeat(7,1fr);
          gap:2px; padding:0 12px 16px;
        }
        .cal-day {
          aspect-ratio:1; border-radius:9px; padding:4px;
          cursor:pointer; transition:background .15s;
          display:flex; flex-direction:column; align-items:center;
          min-height:44px;
        }
        .cal-day:hover { background:rgba(15,39,68,.05); }
        .cal-day.selected { background:rgba(15,39,68,.08); }
        .cal-day.empty { cursor:default; pointer-events:none; }
        .cal-day-num {
          font-size:12px; font-weight:600; color:#0f2744;
          width:24px; height:24px; display:flex;
          align-items:center; justify-content:center; border-radius:50%;
        }
        .cal-day.today .cal-day-num { color:#fff; font-weight:800; }
        .cal-day-dots { display:flex; gap:2px; flex-wrap:wrap; justify-content:center; margin-top:2px; }
        .cal-dot { width:5px; height:5px; border-radius:50%; }

        .cal-side { display:flex; flex-direction:column; gap:14px; }
        .cal-panel {
          background:#fff; border-radius:18px;
          border:.5px solid rgba(15,39,68,.07); padding:18px 20px;
        }
        .cal-panel-title {
          font-size:13px; font-weight:800; color:#0f2744;
          margin-bottom:14px; display:flex; align-items:center; gap:8px;
        }

        .cal-day-events { margin-top:8px; display:flex; flex-direction:column; gap:6px; }
        .cal-event-item {
          display:flex; align-items:center; gap:8px;
          padding:8px 10px; border-radius:10px; background:#f4f7fb;
        }
        .cal-event-dot { width:8px; height:8px; border-radius:50%; flex-shrink:0; }
        .cal-event-title { font-size:12px; font-weight:700; color:#0f2744; }
        .cal-event-desc  { font-size:10px; color:#9aab9f; margin-top:1px; }

        .cal-upcoming-item {
          display:flex; align-items:center; gap:10px;
          padding:8px 0; border-bottom:.5px solid rgba(15,39,68,.05);
        }
        .cal-upcoming-item:last-child { border-bottom:none; }
        .cal-upcoming-date {
          width:36px; height:36px; border-radius:10px;
          display:flex; flex-direction:column; align-items:center;
          justify-content:center; flex-shrink:0;
        }
        .cal-upcoming-day   { font-size:14px; font-weight:800; color:#fff; line-height:1; }
        .cal-upcoming-month { font-size:9px; font-weight:700; color:rgba(255,255,255,.7); text-transform:uppercase; }
        .cal-upcoming-title { font-size:12px; font-weight:700; color:#0f2744; }
        .cal-upcoming-type  { font-size:10px; color:#9aab9f; margin-top:1px; }

        .cal-legend { display:flex; flex-wrap:wrap; gap:8px; }
        .cal-legend-item { display:flex; align-items:center; gap:5px; font-size:10px; color:#6b8070; font-weight:600; }
        .cal-legend-dot  { width:8px; height:8px; border-radius:50%; }

        .cal-empty { font-size:12px; color:#9aab9f; text-align:center; padding:12px 0; }
      `}</style>

      <div className="cal">
        <div className="cal-header">
          <div className="cal-title">Calendario</div>
          <div className="cal-sub">Eventos y actividades de tu institución</div>
        </div>

        <div className="cal-grid">
          <div className="cal-card">
            <div className="cal-nav">
              <button className="cal-nav-btn" onClick={prevMonth}><ChevronLeft size={15} color="#0f2744" /></button>
              <div className="cal-nav-title">{MONTHS[viewMonth]} {viewYear}</div>
              <button className="cal-nav-btn" onClick={nextMonth}><ChevronRight size={15} color="#0f2744" /></button>
            </div>

            <div className="cal-days-hdr">
              {DAYS.map(d => <div key={d} className="cal-day-hdr">{d}</div>)}
            </div>

            <div className="cal-days">
              {Array.from({ length: firstDay }).map((_, i) => (
                <div key={`e${i}`} className="cal-day empty" />
              ))}
              {Array.from({ length: daysInMonth }).map((_, i) => {
                const day = i + 1
                const isToday = day === today.getDate() && viewMonth === today.getMonth() && viewYear === today.getFullYear()
                const dayEvents = getEventsForDay(day)
                return (
                  <div key={day}
                    className={`cal-day${isToday ? ' today' : ''}${selectedDay === day ? ' selected' : ''}`}
                    onClick={() => setSelectedDay(selectedDay === day ? null : day)}
                  >
                    <div className="cal-day-num" style={isToday ? { background: primary } : {}}>
                      {day}
                    </div>
                    {dayEvents.length > 0 && (
                      <div className="cal-day-dots">
                        {dayEvents.slice(0, 3).map(e => (
                          <div key={e.id} className="cal-dot" style={{ background: getColor(e.event_type) }} />
                        ))}
                      </div>
                    )}
                  </div>
                )
              })}
            </div>

            <div style={{ padding: '0 20px 16px' }}>
              <div className="cal-legend">
                {EVENT_TYPES.map(t => (
                  <div key={t.val} className="cal-legend-item">
                    <div className="cal-legend-dot" style={{ background: t.color }} />
                    {t.label}
                  </div>
                ))}
              </div>
            </div>

            {selectedDay && (
              <div style={{ padding: '0 20px 20px' }}>
                <div style={{ borderTop: '.5px solid rgba(15,39,68,.06)', paddingTop: 14 }}>
                  <div style={{ fontSize: 12, fontWeight: 700, color: '#6b8070', marginBottom: 8 }}>
                    {selectedDay} de {MONTHS[viewMonth]}
                  </div>
                  {selectedDayEvents.length === 0 ? (
                    <div className="cal-empty">Sin eventos este día</div>
                  ) : (
                    <div className="cal-day-events">
                      {selectedDayEvents.map(e => (
                        <div key={e.id} className="cal-event-item">
                          <div className="cal-event-dot" style={{ background: getColor(e.event_type) }} />
                          <div>
                            <div className="cal-event-title">{e.title}</div>
                            {e.description && <div className="cal-event-desc">{e.description}</div>}
                          </div>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              </div>
            )}
          </div>

          <div className="cal-side">
            <div className="cal-panel">
              <div className="cal-panel-title">
                <Calendar size={14} color={primary} />
                Próximos eventos
              </div>
              {loading ? (
                <div className="cal-empty">Cargando...</div>
              ) : upcomingEvents.length === 0 ? (
                <div className="cal-empty">Sin eventos próximos</div>
              ) : upcomingEvents.map(e => {
                const d = new Date(e.start_date)
                const color = getColor(e.event_type)
                const typeLabel = EVENT_TYPES.find(t => t.val === e.event_type)?.label ?? 'Otro'
                return (
                  <div key={e.id} className="cal-upcoming-item">
                    <div className="cal-upcoming-date" style={{ background: color }}>
                      <div className="cal-upcoming-day">{d.getDate()}</div>
                      <div className="cal-upcoming-month">{MONTHS[d.getMonth()].slice(0, 3)}</div>
                    </div>
                    <div>
                      <div className="cal-upcoming-title">{e.title}</div>
                      <div className="cal-upcoming-type">{typeLabel}</div>
                    </div>
                  </div>
                )
              })}
            </div>

            <div className="cal-panel">
              <div className="cal-panel-title">Este mes</div>
              {EVENT_TYPES.map(t => {
                const count = events.filter(e => {
                  const d = new Date(e.start_date)
                  return e.event_type === t.val && d.getMonth() === viewMonth && d.getFullYear() === viewYear
                }).length
                if (count === 0) return null
                return (
                  <div key={t.val} style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '6px 0', borderBottom: '.5px solid rgba(15,39,68,.05)' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: 7 }}>
                      <div style={{ width: 8, height: 8, borderRadius: '50%', background: t.color }} />
                      <span style={{ fontSize: 12, color: '#6b8070' }}>{t.label}</span>
                    </div>
                    <span style={{ fontSize: 12, fontWeight: 700, color: '#0f2744' }}>{count}</span>
                  </div>
                )
              })}
              {events.filter(e => {
                const d = new Date(e.start_date)
                return d.getMonth() === viewMonth && d.getFullYear() === viewYear
              }).length === 0 && <div className="cal-empty">Sin eventos este mes</div>}
            </div>
          </div>
        </div>
      </div>
    </>
  )
}