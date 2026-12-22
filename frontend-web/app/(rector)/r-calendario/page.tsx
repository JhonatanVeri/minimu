'use client'

import { useEffect, useState, useCallback } from 'react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { Plus, X, Loader2, ChevronLeft, ChevronRight, Calendar } from 'lucide-react'

interface CalendarEvent {
  id: string
  institution: string
  created_by?: string
  created_by_name?: string
  title: string
  description?: string | null
  type: string
  audience?: string
  audience_grade?: string | null
  audience_group?: string | null
  audience_role?: string | null
  starts_at: string
  ends_at?: string | null
  created_at?: string
}

const EVENT_TYPES = [
  { val: 'ACADEMIC', label: 'Académico', color: '#3b82f6' },
  { val: 'ADMINISTRATIVE', label: 'Administrativo', color: '#8b5cf6' },
  { val: 'CULTURAL', label: 'Cultural', color: '#f59e0b' },
  { val: 'SPORTS', label: 'Deportivo', color: '#22c55e' },
  { val: 'HOLIDAY', label: 'Festivo', color: '#ef4444' },
  { val: 'OTHER', label: 'Otro', color: '#6b7280' },
]

const DAYS = ['Dom', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb']
const MONTHS = [
  'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
  'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
]

export default function RectorCalendarioPage() {
  const { institution } = useAuthStore()

  const [events, setEvents] = useState<CalendarEvent[]>([])
  const [loading, setLoading] = useState(true)
  const [showModal, setShowModal] = useState(false)
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState('')
  const [selectedDay, setSelectedDay] = useState<number | null>(null)
  const [showDayEvents, setShowDayEvents] = useState(false)

  const today = new Date()
  const [viewYear, setViewYear] = useState(today.getFullYear())
  const [viewMonth, setViewMonth] = useState(today.getMonth())

  const primary = institution?.primary_color ?? '#1d3528'

  const [form, setForm] = useState({
    title: '',
    description: '',
    start_date: '',
    end_date: '',
    event_type: 'ACADEMIC',
  })

  const set = (k: string, v: string) => {
    setForm(prev => ({ ...prev, [k]: v }))
  }

  const loadEvents = useCallback(async () => {
    if (!institution?.id) {
      setEvents([])
      setLoading(false)
      return
    }

    setLoading(true)
    try {
      const res = await apiClient.get(`/calendar/?institution_id=${institution.id}`)
      const list = Array.isArray(res.data)
        ? res.data
        : (res.data as { value: CalendarEvent[] }).value ?? []
      setEvents(list)
    } catch (err) {
      console.error('Error cargando eventos:', err)
      setEvents([])
    } finally {
      setLoading(false)
    }
  }, [institution?.id])

  useEffect(() => {
    if (!institution?.id) return
    loadEvents()
  }, [institution?.id, loadEvents])

  const handleSave = async () => {
    if (!form.title.trim() || !form.start_date) {
      setError('Título y fecha de inicio son obligatorios')
      return
    }

    if (!institution?.id) {
      setError('No se encontró la institución activa')
      return
    }

    if (form.end_date && form.end_date < form.start_date) {
      setError('La fecha fin no puede ser menor que la fecha inicio')
      return
    }

    setSaving(true)
    setError('')

    try {
      await apiClient.post('/calendar/', {
        title: form.title.trim(),
        description: form.description.trim() || null,
        starts_at: form.start_date,
        ends_at: form.end_date || null,
        type: form.event_type,
        institution: institution.id,
        audience: 'ALL',
      })

      setShowModal(false)
      setForm({
        title: '',
        description: '',
        start_date: '',
        end_date: '',
        event_type: 'ACADEMIC',
      })

      await loadEvents()
    } catch (err: unknown) {
      console.error('Error guardando evento:', err)

      const e = err as {
        response?: {
          data?: Record<string, string | string[]>
        }
      }

      const data = e.response?.data
      const msg =
        typeof data === 'object' && data
          ? Object.entries(data)
              .map(([k, v]) => `${k}: ${Array.isArray(v) ? v.join(', ') : v}`)
              .join(' | ')
          : 'Error al guardar'

      setError(msg)
    } finally {
      setSaving(false)
    }
  }

  const firstDay = new Date(viewYear, viewMonth, 1).getDay()
  const daysInMonth = new Date(viewYear, viewMonth + 1, 0).getDate()

  const prevMonth = () => {
    if (viewMonth === 0) {
      setViewMonth(11)
      setViewYear(y => y - 1)
    } else {
      setViewMonth(m => m - 1)
    }
  }

  const nextMonth = () => {
    if (viewMonth === 11) {
      setViewMonth(0)
      setViewYear(y => y + 1)
    } else {
      setViewMonth(m => m + 1)
    }
  }

  const getEventsForDay = (day: number) => {
    return events.filter(e => {
      const d = new Date(e.starts_at)
      return (
        d.getFullYear() === viewYear &&
        d.getMonth() === viewMonth &&
        d.getDate() === day
      )
    })
  }

  const getEventColor = (type?: string) => {
    return EVENT_TYPES.find(t => t.val === type)?.color ?? '#6b7280'
  }

  const selectedDayEvents = selectedDay ? getEventsForDay(selectedDay) : []

  const upcomingEvents = events
    .filter(e => new Date(e.starts_at) >= today)
    .sort((a, b) => new Date(a.starts_at).getTime() - new Date(b.starts_at).getTime())
    .slice(0, 5)

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');
        @keyframes fadeUp { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }
        @keyframes fadeIn { from{opacity:0} to{opacity:1} }
        @keyframes spin { to{transform:rotate(360deg)} }
        .spin { animation:spin 1s linear infinite; }

        .cal { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; }
        .cal-header { display:flex; align-items:center; justify-content:space-between; margin-bottom:24px; }
        .cal-title { font-size:22px; font-weight:800; color:#1d3528; }
        .cal-sub { font-size:12px; color:#6b8070; margin-top:3px; }

        .cal-btn-new {
          display:flex; align-items:center; gap:7px;
          padding:10px 18px; border-radius:11px; border:none;
          color:#fff; font-size:13px; font-weight:700;
          font-family:'Plus Jakarta Sans',sans-serif;
          cursor:pointer; transition:opacity .2s;
          box-shadow:0 4px 14px rgba(29,53,40,.25);
        }
        .cal-btn-new:hover { opacity:.9; }

        .cal-grid { display:grid; grid-template-columns:1fr 300px; gap:16px; }

        .cal-card {
          background:#fff; border-radius:18px;
          border:.5px solid rgba(29,53,40,.07); overflow:hidden;
        }

        .cal-nav {
          display:flex; align-items:center; justify-content:space-between;
          padding:16px 20px; border-bottom:.5px solid rgba(29,53,40,.06);
        }
        .cal-nav-btn {
          width:32px; height:32px; border-radius:8px;
          border:none; background:rgba(29,53,40,.06); cursor:pointer;
          display:flex; align-items:center; justify-content:center;
          transition:background .15s;
        }
        .cal-nav-btn:hover { background:rgba(29,53,40,.12); }
        .cal-nav-title { font-size:15px; font-weight:800; color:#1d3528; }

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
          position:relative; min-height:44px;
        }
        .cal-day:hover { background:rgba(29,53,40,.05); }
        .cal-day.today .cal-day-num {
          font-weight:800; color:#fff;
          width:24px; height:24px; border-radius:50%;
          display:flex; align-items:center; justify-content:center;
        }
        .cal-day.selected { background:rgba(29,53,40,.08); }
        .cal-day.empty { cursor:default; pointer-events:none; }

        .cal-day-num {
          font-size:12px; font-weight:600; color:#1d3528;
          width:24px; height:24px; display:flex;
          align-items:center; justify-content:center;
        }
        .cal-day-dots {
          display:flex; gap:2px; flex-wrap:wrap;
          justify-content:center; margin-top:2px;
        }
        .cal-dot { width:5px; height:5px; border-radius:50%; }

        .cal-side { display:flex; flex-direction:column; gap:14px; }

        .cal-panel {
          background:#fff; border-radius:18px;
          border:.5px solid rgba(29,53,40,.07);
          padding:18px 20px;
        }
        .cal-panel-title {
          font-size:13px; font-weight:800; color:#1d3528;
          margin-bottom:14px; display:flex; align-items:center; gap:8px;
        }

        .cal-day-events {
          margin-top:8px; display:flex; flex-direction:column; gap:6px;
        }
        .cal-event-item {
          display:flex; align-items:center; gap:8px;
          padding:8px 10px; border-radius:10px; background:#f7faf7;
        }
        .cal-event-dot { width:8px; height:8px; border-radius:50%; flex-shrink:0; }
        .cal-event-title { font-size:12px; font-weight:700; color:#1d3528; }
        .cal-event-date { font-size:10px; color:#9aab9f; margin-top:1px; }

        .cal-empty-side {
          font-size:12px; color:#9aab9f; text-align:center; padding:12px 0;
        }

        .cal-upcoming-item {
          display:flex; align-items:center; gap:10px;
          padding:8px 0; border-bottom:.5px solid rgba(29,53,40,.05);
        }
        .cal-upcoming-item:last-child { border-bottom:none; }
        .cal-upcoming-date {
          width:36px; height:36px; border-radius:10px;
          display:flex; flex-direction:column; align-items:center;
          justify-content:center; flex-shrink:0;
        }
        .cal-upcoming-day { font-size:14px; font-weight:800; color:#fff; line-height:1; }
        .cal-upcoming-month { font-size:9px; font-weight:700; color:rgba(255,255,255,.7); text-transform:uppercase; }
        .cal-upcoming-title { font-size:12px; font-weight:700; color:#1d3528; }
        .cal-upcoming-type { font-size:10px; color:#9aab9f; margin-top:1px; }

        .cal-legend { display:flex; flex-wrap:wrap; gap:8px; }
        .cal-legend-item {
          display:flex; align-items:center; gap:5px;
          font-size:10px; color:#6b8070; font-weight:600;
        }
        .cal-legend-dot { width:8px; height:8px; border-radius:50%; }

        .cal-overlay {
          position:fixed; inset:0; background:rgba(0,0,0,.45);
          display:flex; align-items:center; justify-content:center;
          z-index:100; padding:20px; animation:fadeIn .2s ease;
        }
        .cal-modal {
          background:#fff; border-radius:20px;
          width:100%; max-width:480px; max-height:90vh; overflow-y:auto;
          box-shadow:0 20px 60px rgba(0,0,0,.2);
        }
        .cal-modal-hdr {
          display:flex; align-items:center; justify-content:space-between;
          padding:20px 24px; border-bottom:.5px solid rgba(29,53,40,.08);
        }
        .cal-modal-title { font-size:16px; font-weight:800; color:#1d3528; }
        .cal-modal-close {
          width:32px; height:32px; border-radius:50%;
          border:none; background:rgba(29,53,40,.06); cursor:pointer;
          display:flex; align-items:center; justify-content:center; color:#6b8070;
        }
        .cal-modal-body { padding:24px; }

        .cal-field { margin-bottom:16px; }
        .cal-label {
          font-size:10px; font-weight:700; color:#6b8070;
          text-transform:uppercase; letter-spacing:.6px;
          margin-bottom:6px; display:block;
        }
        .cal-input, .cal-textarea {
          width:100%; border:1.5px solid #e5e7eb; border-radius:10px;
          padding:10px 14px; font-size:13px; color:#1d3528;
          font-family:'Plus Jakarta Sans',sans-serif;
          outline:none; background:#fafafa;
          transition:border-color .2s, box-shadow .2s;
        }
        .cal-input:focus, .cal-textarea:focus {
          border-color:#1d3528; box-shadow:0 0 0 3px rgba(29,53,40,.08); background:#fff;
        }
        .cal-input::placeholder, .cal-textarea::placeholder { color:#c5c5c5; }
        .cal-textarea { resize:vertical; min-height:72px; }
        .cal-grid2 { display:grid; grid-template-columns:1fr 1fr; gap:14px; }

        .cal-type-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:8px; }
        .cal-type-btn {
          padding:8px; border-radius:9px; border:1.5px solid #e5e7eb;
          background:#fafafa; cursor:pointer; text-align:center;
          font-size:11px; font-weight:600; color:#6b8070;
          font-family:'Plus Jakarta Sans',sans-serif; transition:all .15s;
          display:flex; flex-direction:column; align-items:center; gap:4px;
        }
        .cal-type-btn.sel { color:#1d3528; font-weight:700; }

        .cal-error {
          background:#fef2f2; border:1px solid #fecaca;
          color:#ef4444; font-size:12px;
          padding:10px 14px; border-radius:8px; margin-bottom:14px;
        }
        .cal-modal-actions { display:flex; gap:10px; margin-top:20px; }
        .cal-btn-cancel {
          flex:1; height:42px; border-radius:10px;
          border:1.5px solid #e5e7eb; background:#fff;
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:600; color:#6b8070; cursor:pointer;
        }
        .cal-btn-save {
          flex:2; height:42px; border-radius:10px; border:none;
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:700; color:#fff; cursor:pointer;
          display:flex; align-items:center; justify-content:center; gap:7px;
          box-shadow:0 4px 14px rgba(29,53,40,.25); transition:opacity .2s;
        }
        .cal-btn-save:hover:not(:disabled) { opacity:.9; }
        .cal-btn-save:disabled { opacity:.6; cursor:not-allowed; }
      `}</style>

      <div className="cal">
        <div className="cal-header">
          <div>
            <div className="cal-title">Calendario</div>
            <div className="cal-sub">Eventos y actividades institucionales</div>
          </div>

          <button
            className="cal-btn-new"
            style={{ background: `linear-gradient(135deg,${primary},${primary}dd)` }}
            onClick={() => {
              setShowModal(true)
              setError('')
            }}
          >
            <Plus size={15} /> Nuevo evento
          </button>
        </div>

        <div className="cal-grid">
          <div className="cal-card">
            <div className="cal-nav">
              <button className="cal-nav-btn" onClick={prevMonth}>
                <ChevronLeft size={15} color="#1d3528" />
              </button>
              <div className="cal-nav-title">{MONTHS[viewMonth]} {viewYear}</div>
              <button className="cal-nav-btn" onClick={nextMonth}>
                <ChevronRight size={15} color="#1d3528" />
              </button>
            </div>

            <div className="cal-days-hdr">
              {DAYS.map(d => <div key={d} className="cal-day-hdr">{d}</div>)}
            </div>

            <div className="cal-days">
              {Array.from({ length: firstDay }).map((_, i) => (
                <div key={`empty-${i}`} className="cal-day empty" />
              ))}

              {Array.from({ length: daysInMonth }).map((_, i) => {
                const day = i + 1
                const isToday =
                  day === today.getDate() &&
                  viewMonth === today.getMonth() &&
                  viewYear === today.getFullYear()

                const dayEvents = getEventsForDay(day)

                return (
                  <div
                    key={day}
                    className={`cal-day${isToday ? ' today' : ''}${selectedDay === day ? ' selected' : ''}`}
                    onClick={() => {
                      setSelectedDay(day)
                      setShowDayEvents(true)
                    }}
                  >
                    <div
                      className="cal-day-num"
                      style={isToday ? { background: primary } : {}}
                    >
                      {day}
                    </div>

                    {dayEvents.length > 0 && (
                      <div className="cal-day-dots">
                        {dayEvents.slice(0, 3).map(e => (
                          <div
                            key={e.id}
                            className="cal-dot"
                            style={{ background: getEventColor(e.type) }}
                          />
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

            {showDayEvents && selectedDay && (
              <div style={{ padding: '0 20px 20px' }}>
                <div style={{ borderTop: '.5px solid rgba(29,53,40,.06)', paddingTop: 14 }}>
                  <div style={{ fontSize: 12, fontWeight: 700, color: '#6b8070', marginBottom: 8 }}>
                    {selectedDay} de {MONTHS[viewMonth]}
                  </div>

                  {selectedDayEvents.length === 0 ? (
                    <div className="cal-empty-side">Sin eventos este día</div>
                  ) : (
                    <div className="cal-day-events">
                      {selectedDayEvents.map(e => (
                        <div key={e.id} className="cal-event-item">
                          <div
                            className="cal-event-dot"
                            style={{ background: getEventColor(e.type) }}
                          />
                          <div>
                            <div className="cal-event-title">{e.title}</div>
                            {e.description && (
                              <div className="cal-event-date">{e.description}</div>
                            )}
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
                <div className="cal-empty-side">Cargando...</div>
              ) : upcomingEvents.length === 0 ? (
                <div className="cal-empty-side">Sin eventos próximos</div>
              ) : (
                upcomingEvents.map(e => {
                  const d = new Date(e.starts_at)
                  const color = getEventColor(e.type)
                  const typeLabel = EVENT_TYPES.find(t => t.val === e.type)?.label ?? 'Otro'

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
                })
              )}
            </div>

            <div className="cal-panel">
              <div className="cal-panel-title">Resumen del mes</div>

              {EVENT_TYPES.map(t => {
                const count = events.filter(e => {
                  const d = new Date(e.starts_at)
                  return e.type === t.val && d.getMonth() === viewMonth && d.getFullYear() === viewYear
                }).length

                if (count === 0) return null

                return (
                  <div
                    key={t.val}
                    style={{
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'space-between',
                      padding: '6px 0',
                      borderBottom: '.5px solid rgba(29,53,40,.05)',
                    }}
                  >
                    <div style={{ display: 'flex', alignItems: 'center', gap: 7 }}>
                      <div style={{ width: 8, height: 8, borderRadius: '50%', background: t.color }} />
                      <span style={{ fontSize: 12, color: '#6b8070' }}>{t.label}</span>
                    </div>
                    <span style={{ fontSize: 12, fontWeight: 700, color: '#1d3528' }}>{count}</span>
                  </div>
                )
              })}

              {events.filter(e => {
                const d = new Date(e.starts_at)
                return d.getMonth() === viewMonth && d.getFullYear() === viewYear
              }).length === 0 && (
                <div className="cal-empty-side">Sin eventos este mes</div>
              )}
            </div>
          </div>
        </div>
      </div>

      {showModal && (
        <div
          className="cal-overlay"
          onClick={e => {
            if (e.target === e.currentTarget) setShowModal(false)
          }}
        >
          <div className="cal-modal">
            <div className="cal-modal-hdr">
              <div className="cal-modal-title">Nuevo evento</div>
              <button className="cal-modal-close" onClick={() => setShowModal(false)}>
                <X size={15} />
              </button>
            </div>

            <div className="cal-modal-body">
              {error && <div className="cal-error">{error}</div>}

              <div className="cal-field">
                <label className="cal-label">Título del evento</label>
                <input
                  className="cal-input"
                  placeholder="Ej: Reunión de padres de familia"
                  value={form.title}
                  onChange={e => set('title', e.target.value)}
                />
              </div>

              <div className="cal-field">
                <label className="cal-label">Descripción</label>
                <textarea
                  className="cal-textarea"
                  placeholder="Detalles del evento (opcional)"
                  value={form.description}
                  onChange={e => set('description', e.target.value)}
                />
              </div>

              <div className="cal-grid2">
                <div className="cal-field">
                  <label className="cal-label">Fecha inicio</label>
                  <input
                    className="cal-input"
                    type="date"
                    value={form.start_date}
                    onChange={e => set('start_date', e.target.value)}
                  />
                </div>
                <div className="cal-field">
                  <label className="cal-label">Fecha fin</label>
                  <input
                    className="cal-input"
                    type="date"
                    value={form.end_date}
                    onChange={e => set('end_date', e.target.value)}
                  />
                </div>
              </div>

              <div className="cal-field">
                <label className="cal-label">Tipo de evento</label>
                <div className="cal-type-grid">
                  {EVENT_TYPES.map(t => (
                    <button
                      key={t.val}
                      type="button"
                      className={`cal-type-btn${form.event_type === t.val ? ' sel' : ''}`}
                      style={
                        form.event_type === t.val
                          ? { borderColor: t.color, background: `${t.color}12` }
                          : {}
                      }
                      onClick={() => set('event_type', t.val)}
                    >
                      <div
                        style={{
                          width: 10,
                          height: 10,
                          borderRadius: '50%',
                          background: t.color,
                        }}
                      />
                      {t.label}
                    </button>
                  ))}
                </div>
              </div>

              <div className="cal-modal-actions">
                <button className="cal-btn-cancel" onClick={() => setShowModal(false)}>
                  Cancelar
                </button>
                <button
                  className="cal-btn-save"
                  style={{ background: `linear-gradient(135deg,${primary},${primary}dd)` }}
                  disabled={saving}
                  onClick={handleSave}
                >
                  {saving ? (
                    <>
                      <Loader2 size={14} className="spin" /> Guardando...
                    </>
                  ) : (
                    <>
                      <Plus size={14} /> Crear evento
                    </>
                  )}
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </>
  )
}