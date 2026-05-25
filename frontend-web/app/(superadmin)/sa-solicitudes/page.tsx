'use client'

import { useEffect, useState } from 'react'
import { requestsService, InstitutionRequest } from '@/lib/api/requests.service'
import { apiClient } from '@/lib/api/client'
import { CheckCircle, XCircle, Clock, X, Loader2, Copy, Check, User, Mail } from 'lucide-react'

const STATUS_LABELS: Record<string, { label: string; color: string; bg: string; icon: typeof Clock }> = {
  PENDING:  { label: 'Pendiente', color: '#C9A84C', bg: '#fdf8ee', icon: Clock },
  APPROVED: { label: 'Aprobada',  color: '#22c55e', bg: '#f0fdf4', icon: CheckCircle },
  REJECTED: { label: 'Rechazada', color: '#ef4444', bg: '#fef2f2', icon: XCircle },
}

interface CreatedRector {
  name: string
  email: string
  password: string
  institution: string
}

export default function SolicitudesPage() {
  const [requests,     setRequests]     = useState<InstitutionRequest[]>([])
  const [loading,      setLoading]      = useState(true)
  const [filter,       setFilter]       = useState<string>('PENDING')
  const [selected,     setSelected]     = useState<InstitutionRequest | null>(null)
  const [rejReason,    setRejReason]    = useState('')
  const [acting,       setActing]       = useState(false)
  const [actionError,  setActionError]  = useState('')

  // Modal credenciales post-aprobación
  const [showCreds,    setShowCreds]    = useState(false)
  const [createdRector, setCreatedRector] = useState<CreatedRector | null>(null)
  const [copied,       setCopied]       = useState(false)

  const fetchRequests = async () => {
    setLoading(true)
    try {
      const data = await requestsService.getAll(filter)
      setRequests(data)
    } catch { } finally { setLoading(false) }
  }

  useEffect(() => { fetchRequests() }, [filter])

    const handleApprove = async () => {
  if (!selected) return
  setActing(true); setActionError('')
  try {
    const res = await requestsService.approve(selected.id)

    setCreatedRector({
      name:        selected.rector_name,
      email:       selected.rector_email,
      password:    res.temp_password,
      institution: selected.institution_name,
    })
    setShowCreds(true)
    setSelected(null)
    fetchRequests()
  } catch (err: unknown) {
    const e = err as { response?: { data?: { error?: string } } }
    setActionError(e.response?.data?.error || 'Error al aprobar')
  } finally { setActing(false) }
}

  const handleReject = async () => {
    if (!selected || !rejReason.trim()) return
    setActing(true); setActionError('')
    try {
      await requestsService.reject(selected.id, rejReason)
      setSelected(null)
      setRejReason('')
      fetchRequests()
    } catch (err: unknown) {
      const e = err as { response?: { data?: { error?: string } } }
      setActionError(e.response?.data?.error || 'Error al rechazar')
    } finally { setActing(false) }
  }

  const handleCopy = () => {
    if (!createdRector) return
    const text = `Institución: ${createdRector.institution}\nRector: ${createdRector.name}\nCorreo: ${createdRector.email}\nContraseña temporal: ${createdRector.password}\n\nPor favor cambia tu contraseña al ingresar por primera vez.`
    navigator.clipboard.writeText(text)
    setCopied(true)
    setTimeout(() => setCopied(false), 2000)
  }

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');
        .sol { font-family: 'Plus Jakarta Sans', sans-serif; }

        .sol-header { display:flex; align-items:center; justify-content:space-between; margin-bottom:24px; }
        .sol-title  { font-size:22px; font-weight:800; color:#1d3528; }
        .sol-sub    { font-size:12px; color:#6b8070; margin-top:3px; }

        .sol-filters { display:flex; gap:8px; }
        .sol-filter-btn {
          padding:8px 18px; border-radius:20px; font-size:12px; font-weight:600;
          border:1.5px solid rgba(29,53,40,.12); background:#fff; cursor:pointer;
          font-family:'Plus Jakarta Sans',sans-serif; color:#6b8070; transition:all .15s;
        }
        .sol-filter-btn:hover { border-color:#1d3528; color:#1d3528; }
        .sol-filter-btn.active { background:#1d3528; color:#fff; border-color:#1d3528; }

        .sol-table-wrap {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(29,53,40,.07); overflow:hidden;
        }
        .sol-table { width:100%; border-collapse:collapse; }
        .sol-table th {
          text-align:left; padding:13px 20px;
          font-size:10px; font-weight:700; color:#9aab9f;
          text-transform:uppercase; letter-spacing:.8px;
          border-bottom:.5px solid rgba(29,53,40,.07); background:#fafcfa;
        }
        .sol-table td {
          padding:13px 20px; font-size:13px; color:#1d3528;
          border-bottom:.5px solid rgba(29,53,40,.05); vertical-align:middle;
        }
        .sol-table tr:last-child td { border-bottom:none; }
        .sol-table tr:hover td { background:#f7faf7; cursor:pointer; }

        .sol-badge {
          display:inline-flex; align-items:center; gap:5px;
          padding:3px 10px; border-radius:20px; font-size:11px; font-weight:700;
        }

        .sol-color-dot {
          display:inline-block; width:14px; height:14px;
          border-radius:50%; border:1.5px solid rgba(0,0,0,.1);
          flex-shrink:0;
        }

        .sol-empty { padding:60px 20px; text-align:center; color:#9aab9f; font-size:13px; }

        @keyframes fadeIn { from{opacity:0} to{opacity:1} }
        @keyframes slideUp { from{opacity:0;transform:translateY(16px)} to{opacity:1;transform:translateY(0)} }
        @keyframes spin { to{transform:rotate(360deg)} }
        .spin { animation:spin 1s linear infinite; }

        /* Detail modal */
        .sol-overlay {
          position:fixed; inset:0; background:rgba(0,0,0,.5);
          display:flex; align-items:center; justify-content:center;
          z-index:100; padding:20px; animation:fadeIn .2s ease;
        }
        .sol-modal {
          background:#fff; border-radius:20px;
          width:100%; max-width:560px; max-height:90vh; overflow-y:auto;
          box-shadow:0 20px 60px rgba(0,0,0,.2); animation:slideUp .25s ease;
        }
        .sol-modal-hdr {
          display:flex; align-items:center; justify-content:space-between;
          padding:20px 24px; border-bottom:.5px solid rgba(29,53,40,.08);
          position:sticky; top:0; background:#fff; z-index:1;
        }
        .sol-modal-title { font-size:17px; font-weight:800; color:#1d3528; }
        .sol-modal-close {
          width:32px; height:32px; border-radius:50%;
          border:none; background:rgba(29,53,40,.06); cursor:pointer;
          display:flex; align-items:center; justify-content:center; color:#6b8070;
        }
        .sol-modal-body { padding:24px; }

        .sol-row {
          display:flex; justify-content:space-between; align-items:center;
          padding:10px 0; border-bottom:.5px solid rgba(29,53,40,.06);
        }
        .sol-row:last-child { border-bottom:none; }
        .sol-row-label { font-size:11px; color:#6b8070; font-weight:600; text-transform:uppercase; letter-spacing:.5px; }
        .sol-row-val   { font-size:13px; font-weight:700; color:#1d3528; }

        .sol-section-title {
          font-size:11px; font-weight:700; color:#9aab9f;
          text-transform:uppercase; letter-spacing:1px;
          margin:20px 0 8px;
        }

        .sol-rej-area {
          width:100%; border:1.5px solid #e5e7eb; border-radius:10px;
          padding:10px 14px; font-size:13px; font-family:'Plus Jakarta Sans',sans-serif;
          color:#1d3528; outline:none; resize:vertical; min-height:80px;
          margin-bottom:14px; transition:border-color .2s;
        }
        .sol-rej-area:focus { border-color:#1d3528; }

        .sol-actions { display:flex; gap:10px; margin-top:24px; }
        .sol-btn-reject {
          flex:1; height:42px; border-radius:10px;
          border:1.5px solid #fecaca; background:#fef2f2;
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:700; color:#ef4444;
          cursor:pointer; display:flex; align-items:center;
          justify-content:center; gap:7px; transition:all .15s;
        }
        .sol-btn-reject:hover { background:#fee2e2; }
        .sol-btn-approve {
          flex:2; height:42px; border-radius:10px; border:none;
          background:linear-gradient(135deg,#1d3528,#2a4a36);
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:700; color:#fff; cursor:pointer;
          display:flex; align-items:center; justify-content:center; gap:7px;
          box-shadow:0 4px 14px rgba(29,53,40,.25); transition:opacity .2s;
        }
        .sol-btn-approve:hover:not(:disabled) { opacity:.9; }
        .sol-btn-approve:disabled { opacity:.6; cursor:not-allowed; }

        .sol-err {
          background:#fef2f2; border:1px solid #fecaca;
          color:#ef4444; font-size:12px;
          padding:10px 14px; border-radius:8px; margin-bottom:14px;
        }

        /* Credentials modal */
        .cred-modal {
          background:#fff; border-radius:20px;
          width:100%; max-width:440px;
          box-shadow:0 20px 60px rgba(0,0,0,.2); animation:slideUp .25s ease;
          overflow:hidden;
        }
        .cred-hdr {
          padding:24px 24px 20px;
          background:linear-gradient(135deg,#1d3528,#2a4a36);
          text-align:center;
        }
        .cred-hdr-icon {
          width:52px; height:52px; border-radius:50%;
          background:rgba(110,231,183,.2); border:2px solid rgba(110,231,183,.4);
          display:flex; align-items:center; justify-content:center;
          margin:0 auto 12px;
        }
        .cred-hdr-title { font-size:18px; font-weight:800; color:#fff; }
        .cred-hdr-sub   { font-size:12px; color:rgba(255,255,255,.6); margin-top:4px; }

        .cred-body { padding:24px; }
        .cred-field {
          background:#f7faf7; border-radius:12px;
          padding:14px 16px; margin-bottom:10px;
        }
        .cred-field-label {
          font-size:10px; font-weight:700; color:#6b8070;
          text-transform:uppercase; letter-spacing:.6px; margin-bottom:4px;
        }
        .cred-field-val {
          font-size:14px; font-weight:700; color:#1d3528;
          font-family:monospace; word-break:break-all;
        }

        .cred-warn {
          background:#fdf8ee; border:.5px solid rgba(201,168,76,.3);
          border-radius:10px; padding:12px 14px;
          font-size:11px; color:#92731f; margin-bottom:16px;
          display:flex; gap:8px; align-items:flex-start;
        }

        .cred-btn-copy {
          width:100%; height:44px; border-radius:11px; border:none;
          background:linear-gradient(135deg,#1d3528,#2a4a36);
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:700; color:#fff; cursor:pointer;
          display:flex; align-items:center; justify-content:center; gap:8px;
          box-shadow:0 4px 14px rgba(29,53,40,.25); margin-bottom:10px;
          transition:opacity .2s;
        }
        .cred-btn-copy:hover { opacity:.9; }
        .cred-btn-close {
          width:100%; height:40px; border-radius:11px;
          border:1.5px solid rgba(29,53,40,.12); background:#fff;
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:600; color:#6b8070; cursor:pointer;
        }
      `}</style>

      <div className="sol">
        <div className="sol-header">
          <div>
            <div className="sol-title">Solicitudes</div>
            <div className="sol-sub">Gestión de instituciones pendientes</div>
          </div>
          <div className="sol-filters">
            {['PENDING', 'APPROVED', 'REJECTED'].map(s => (
              <button
                key={s}
                className={`sol-filter-btn${filter === s ? ' active' : ''}`}
                onClick={() => setFilter(s)}
              >
                {STATUS_LABELS[s].label}
              </button>
            ))}
          </div>
        </div>

        <div className="sol-table-wrap">
          {loading ? (
            <div style={{ padding:40, textAlign:'center', color:'#9aab9f', fontSize:13 }}>
              <Loader2 size={24} className="spin" style={{ margin:'0 auto 8px', display:'block' }} />
              Cargando solicitudes...
            </div>
          ) : requests.length === 0 ? (
            <div className="sol-empty">Sin solicitudes {STATUS_LABELS[filter]?.label.toLowerCase()}</div>
          ) : (
            <table className="sol-table">
              <thead>
                <tr>
                  <th>Institución</th>
                  <th>NIT</th>
                  <th>Rector</th>
                  <th>Colores</th>
                  <th>Estado</th>
                  <th>Fecha</th>
                </tr>
              </thead>
              <tbody>
                {requests.map(r => {
                  const st = STATUS_LABELS[r.status]
                  return (
                    <tr key={r.id} onClick={() => { setSelected(r); setRejReason(''); setActionError('') }}>
                      <td style={{ fontWeight:700 }}>{r.institution_name}</td>
                      <td style={{ color:'#6b8070', fontFamily:'monospace', fontSize:12 }}>{r.nit}</td>
                      <td>
                        <div style={{ fontWeight:600 }}>{r.rector_name}</div>
                        <div style={{ fontSize:11, color:'#9aab9f' }}>{r.rector_email}</div>
                      </td>
                      <td>
                        <div style={{ display:'flex', gap:6, alignItems:'center' }}>
                          <span className="sol-color-dot" style={{ background: r.primary_color ?? '#ccc' }} title={r.primary_color ?? ''} />
                          <span className="sol-color-dot" style={{ background: r.secondary_color ?? '#ccc' }} title={r.secondary_color ?? ''} />
                        </div>
                      </td>
                      <td>
                        <span className="sol-badge" style={{ color: st.color, background: st.bg }}>
                          <st.icon size={11} />
                          {st.label}
                        </span>
                      </td>
                      <td style={{ color:'#9aab9f', fontSize:12 }}>
                        {new Date(r.created_at).toLocaleDateString('es-CO')}
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          )}
        </div>
      </div>

      {/* Modal detalle solicitud */}
      {selected && (
        <div className="sol-overlay" onClick={e => { if (e.target === e.currentTarget) setSelected(null) }}>
          <div className="sol-modal">
            <div className="sol-modal-hdr">
              <div className="sol-modal-title">{selected.institution_name}</div>
              <button className="sol-modal-close" onClick={() => setSelected(null)}><X size={15} /></button>
            </div>
            <div className="sol-modal-body">

              <div className="sol-section-title">Datos institucionales</div>
              {[
                { label: 'NIT',     val: selected.nit },
                { label: 'País',    val: selected.country || '—' },
                { label: 'Ciudad',  val: selected.city || '—' },
                { label: 'Período', val: selected.period_mode },
                { label: 'Escala',  val: `${selected.grading_min} — ${selected.grading_max}` },
              ].map(r => (
                <div key={r.label} className="sol-row">
                  <span className="sol-row-label">{r.label}</span>
                  <span className="sol-row-val">{r.val}</span>
                </div>
              ))}

              <div className="sol-section-title">Rector solicitante</div>
              {[
                { label: 'Nombre',  val: selected.rector_name },
                { label: 'Email',   val: selected.rector_email },
                { label: 'Teléfono', val: selected.rector_phone || '—' },
              ].map(r => (
                <div key={r.label} className="sol-row">
                  <span className="sol-row-label">{r.label}</span>
                  <span className="sol-row-val">{r.val}</span>
                </div>
              ))}

              <div className="sol-section-title">Identidad visual</div>
              <div className="sol-row">
                <span className="sol-row-label">Color primario</span>
                <div style={{ display:'flex', alignItems:'center', gap:8 }}>
                  <span className="sol-color-dot" style={{ width:20, height:20, background: selected.primary_color ?? '#ccc' }} />
                  <span className="sol-row-val">{selected.primary_color ?? '—'}</span>
                </div>
              </div>
              <div className="sol-row">
                <span className="sol-row-label">Color secundario</span>
                <div style={{ display:'flex', alignItems:'center', gap:8 }}>
                  <span className="sol-color-dot" style={{ width:20, height:20, background: selected.secondary_color ?? '#ccc' }} />
                  <span className="sol-row-val">{selected.secondary_color ?? '—'}</span>
                </div>
              </div>

              {selected.status === 'PENDING' && (
                <>
                  <div className="sol-section-title" style={{ marginTop:24 }}>Rechazar solicitud</div>
                  <textarea
                    className="sol-rej-area"
                    placeholder="Motivo del rechazo (requerido para rechazar)..."
                    value={rejReason}
                    onChange={e => setRejReason(e.target.value)}
                  />

                  {actionError && <div className="sol-err">{actionError}</div>}

                  <div className="sol-actions">
                    <button className="sol-btn-reject" disabled={acting || !rejReason.trim()} onClick={handleReject}>
                      {acting ? <Loader2 size={14} className="spin" /> : <XCircle size={14} />}
                      Rechazar
                    </button>
                    <button className="sol-btn-approve" disabled={acting} onClick={handleApprove}>
                      {acting ? <Loader2 size={14} className="spin" /> : <CheckCircle size={14} />}
                      Aprobar y crear rector
                    </button>
                  </div>
                </>
              )}

              {selected.status !== 'PENDING' && (
                <div style={{ marginTop:20, padding:'12px 16px', borderRadius:10, background:'#f7faf7', fontSize:12, color:'#6b8070' }}>
                  Esta solicitud fue {STATUS_LABELS[selected.status].label.toLowerCase()} el{' '}
                  {selected.reviewed_at ? new Date(selected.reviewed_at).toLocaleDateString('es-CO') : '—'}
                </div>
              )}

            </div>
          </div>
        </div>
      )}

      {/* Modal credenciales generadas */}
      {showCreds && createdRector && (
        <div className="sol-overlay">
          <div className="cred-modal">
            <div className="cred-hdr">
              <div className="cred-hdr-icon">
                <CheckCircle size={24} color="#6ee7b7" />
              </div>
              <div className="cred-hdr-title">¡Institución aprobada!</div>
              <div className="cred-hdr-sub">Comparte estas credenciales con el rector</div>
            </div>
            <div className="cred-body">

              <div className="cred-warn">
                ⚠️ Copia y guarda estas credenciales antes de cerrar. No se volverán a mostrar.
              </div>

              {[
                { label: 'Institución', val: createdRector.institution },
                { label: 'Nombre del rector', val: createdRector.name },
                { label: 'Correo de acceso', val: createdRector.email },
                { label: 'Contraseña temporal', val: createdRector.password },
              ].map(f => (
                <div key={f.label} className="cred-field">
                  <div className="cred-field-label">{f.label}</div>
                  <div className="cred-field-val">{f.val}</div>
                </div>
              ))}

              <button className="cred-btn-copy" onClick={handleCopy}>
                {copied ? <><Check size={14} /> ¡Copiado!</> : <><Copy size={14} /> Copiar credenciales</>}
              </button>
              <button className="cred-btn-close" onClick={() => { setShowCreds(false); setCreatedRector(null) }}>
                Cerrar
              </button>
            </div>
          </div>
        </div>
      )}
    </>
  )
}