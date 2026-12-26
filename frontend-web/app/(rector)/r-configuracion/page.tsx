'use client'

import { useState, useEffect, useRef } from 'react'
import Image from 'next/image'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { Loader2, Save, Upload, X, Building2, Palette, BookOpen, Users } from 'lucide-react'

export default function ConfiguracionPage() {
  const { institution, setInstitution } = useAuthStore()
  const [saving,       setSaving]       = useState(false)
  const [success,      setSuccess]      = useState(false)
  const [error,        setError]        = useState('')
  const [logoPreview,  setLogoPreview]  = useState<string | null>(null)
  const fileRef = useRef<HTMLInputElement>(null)

  const [form, setForm] = useState({
    name:            '',
    primary_color:   '#1d3528',
    secondary_color: '#C9A84C',
    grading_min:     '0',
    grading_max:     '5',
    period_mode:     'SEMESTER',
    enable_parents:  false,
  })

  useEffect(() => {
    if (!institution) return
    setForm({
      name:            institution.name            ?? '',
      primary_color:   institution.primary_color   ?? '#1d3528',
      secondary_color: institution.secondary_color ?? '#C9A84C',
      grading_min:     String(institution.grading_min ?? '0'),
      grading_max:     String(institution.grading_max ?? '5'),
      period_mode:     (institution as unknown as { period_mode?: string }).period_mode ?? 'SEMESTER',
      enable_parents:  (institution as unknown as { enable_parents?: boolean }).enable_parents ?? false,
    })
    if (institution.logo_url) setLogoPreview(institution.logo_url)
  }, [institution])

  const set = (k: string, v: string) => setForm(p => ({ ...p, [k]: v }))

  const handleLogoChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0]
    if (!file) return
    if (file.size > 2 * 1024 * 1024) { setError('El logo no puede superar 2MB'); return }
    const reader = new FileReader()
    reader.onload = () => setLogoPreview(reader.result as string)
    reader.readAsDataURL(file)
  }

  const removeLogo = () => {
    setLogoPreview(null)
    if (fileRef.current) fileRef.current.value = ''
  }

  const handleSave = async () => {
    if (!institution?.id) return
    setSaving(true); setError(''); setSuccess(false)
    try {
      const payload: Record<string, unknown> = {
        name:            form.name,
        primary_color:   form.primary_color,
        secondary_color: form.secondary_color,
        grading_min:     parseFloat(form.grading_min),
        grading_max:     parseFloat(form.grading_max),
        period_mode:     form.period_mode,
        enable_parents:  form.enable_parents,
      }
      if (logoPreview && logoPreview.startsWith('data:')) {
        payload.logo_url = logoPreview
      } else if (!logoPreview) {
        payload.logo_url = null
      }
      const { data } = await apiClient.patch(`/institutions/${institution.id}/`, payload)
      setInstitution({ ...institution, ...(data as object) })
      setSuccess(true)
      setTimeout(() => setSuccess(false), 3000)
    } catch (err: unknown) {
      const e = err as { response?: { data?: { error?: string } } }
      setError(e.response?.data?.error || 'Error al guardar')
    } finally { setSaving(false) }
  }

  const primary   = institution?.primary_color   ?? '#1d3528'

  return (
    <>
      <style>{`
        @keyframes fadeUp { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }
        @keyframes spin   { to{transform:rotate(360deg)} }
        .spin { animation:spin 1s linear infinite; }

        .cfg { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; max-width:720px; }
        .cfg-header { margin-bottom:28px; }
        .cfg-title  { font-size:22px; font-weight:800; color:#1d3528; }
        .cfg-sub    { font-size:12px; color:#6b8070; margin-top:3px; }

        .cfg-grid { display:grid; grid-template-columns:1fr 1fr; gap:16px; }
        .cfg-full { grid-column:1/-1; }

        .cfg-card {
          background:#fff; border-radius:16px;
          border:.5px solid rgba(29,53,40,.07); padding:22px 24px;
        }
        .cfg-card-title {
          font-size:13px; font-weight:800; color:#1d3528;
          margin-bottom:16px; display:flex; align-items:center; gap:8px;
          padding-bottom:12px; border-bottom:.5px solid rgba(29,53,40,.07);
        }
        .cfg-card-title-ico {
          width:30px; height:30px; border-radius:8px;
          background:rgba(29,53,40,.06);
          display:flex; align-items:center; justify-content:center;
        }

        .cfg-field { margin-bottom:14px; }
        .cfg-field:last-child { margin-bottom:0; }
        .cfg-label {
          font-size:10px; font-weight:700; color:#6b8070;
          text-transform:uppercase; letter-spacing:.6px;
          margin-bottom:6px; display:block;
        }
        .cfg-input, .cfg-select {
          width:100%; border:1.5px solid #e5e7eb; border-radius:10px;
          padding:10px 14px; font-size:13px; color:#1d3528;
          font-family:'Plus Jakarta Sans',sans-serif;
          outline:none; background:#fafafa;
          transition:border-color .2s, box-shadow .2s; appearance:none;
        }
        .cfg-input:focus, .cfg-select:focus {
          border-color:#1d3528; box-shadow:0 0 0 3px rgba(29,53,40,.08); background:#fff;
        }

        .cfg-color-row { display:flex; align-items:center; gap:10px; }
        .cfg-color-swatch {
          width:38px; height:38px; border-radius:9px; padding:2px;
          border:1.5px solid #e5e7eb; cursor:pointer; background:#fff; overflow:hidden; flex-shrink:0;
        }
        .cfg-color-swatch::-webkit-color-swatch-wrapper { padding:0; border-radius:7px; }
        .cfg-color-swatch::-webkit-color-swatch { border:none; border-radius:7px; }
        .cfg-color-text {
          flex:1; border:1.5px solid #e5e7eb; border-radius:10px;
          padding:10px 14px; font-size:13px; color:#1d3528;
          font-family:monospace; outline:none; background:#fafafa; transition:border-color .2s;
        }
        .cfg-color-text:focus { border-color:#1d3528; }

        .cfg-grid2 { display:grid; grid-template-columns:1fr 1fr; gap:12px; }

        /* Logo */
        .cfg-logo-upload {
          width:100%; border:2px dashed #dde5da; border-radius:14px;
          padding:22px; display:flex; flex-direction:column;
          align-items:center; gap:8px; cursor:pointer;
          background:#fafcfa; transition:border-color .2s, background .2s; position:relative;
        }
        .cfg-logo-upload:hover { border-color:#1d3528; background:rgba(29,53,40,.02); }
        .cfg-logo-upload input { position:absolute; inset:0; opacity:0; cursor:pointer; }
        .cfg-logo-upload-ico {
          width:44px; height:44px; border-radius:12px; background:rgba(29,53,40,.07);
          display:flex; align-items:center; justify-content:center;
        }
        .cfg-logo-upload-text { font-size:13px; color:#1d3528; font-weight:600; }
        .cfg-logo-upload-sub  { font-size:11px; color:#9aab9f; }
        .cfg-logo-preview {
          width:100%; border-radius:14px; border:1.5px solid #e5e7eb;
          background:#fafcfa; padding:12px 16px;
          display:flex; align-items:center; gap:14px;
        }
        .cfg-logo-preview img {
          width:60px; height:60px; border-radius:12px;
          object-fit:contain; border:1px solid #e5e7eb; background:#fff;
        }
        .cfg-logo-remove {
          margin-left:auto; width:30px; height:30px; border-radius:50%;
          border:none; background:#fef2f2; cursor:pointer;
          display:flex; align-items:center; justify-content:center; color:#ef4444;
        }

        /* Toggle parents */
        .cfg-toggle-card {
          display:flex; align-items:center; justify-content:space-between;
          gap:16px; padding:16px 20px; border-radius:13px;
          border:1.5px solid rgba(29,53,40,.09);
          background:#fafcfa; cursor:pointer; transition:all .2s;
        }
        .cfg-toggle-card:hover { border-color:rgba(29,53,40,.2); }
        .cfg-toggle-card.on { border-color:${primary}40; background:${primary}06; }
        .cfg-toggle-name { font-size:14px; font-weight:700; color:#1d3528; }
        .cfg-toggle-desc { font-size:12px; color:#6b8070; margin-top:3px; line-height:1.5; }
        .cfg-toggle-badge {
          display:inline-flex; align-items:center; gap:5px;
          padding:3px 10px; border-radius:20px; font-size:10px; font-weight:700; margin-top:6px;
        }
        .cfg-toggle-badge.on  { background:#f0fdf4; color:#16a34a; }
        .cfg-toggle-badge.off { background:#f9fafb; color:#9aab9f; }
        .cfg-toggle-pill {
          width:48px; height:26px; border-radius:13px;
          background:#e5e7eb; position:relative;
          transition:background .25s; flex-shrink:0; cursor:pointer;
        }
        .cfg-toggle-pill.on { background:${primary}; }
        .cfg-toggle-knob {
          position:absolute; top:3px; left:3px;
          width:20px; height:20px; border-radius:50%;
          background:#fff; box-shadow:0 1px 4px rgba(0,0,0,.18);
          transition:transform .25s;
        }
        .cfg-toggle-pill.on .cfg-toggle-knob { transform:translateX(22px); }
        .cfg-toggle-knob { transition:transform .3s cubic-bezier(.34,1.4,.64,1), width .15s; }
        .cfg-toggle-pill:active .cfg-toggle-knob { width:23px; }
        .cfg-toggle-pill.on:active .cfg-toggle-knob { transform:translateX(19px); }

        /* Preview */
        .cfg-preview-bar {
          border-radius:12px; padding:14px 18px;
          display:flex; align-items:center; gap:10px; margin-bottom:10px;
        }
        .cfg-preview-logo {
          width:34px; height:34px; border-radius:9px; overflow:hidden;
          display:flex; align-items:center; justify-content:center;
          font-size:14px; font-weight:800;
        }
        .cfg-preview-logo img { width:100%; height:100%; object-fit:contain; }

        .cfg-scale-preview {
          display:flex; align-items:center; justify-content:center;
          padding:12px; border-radius:10px; background:#f7faf7;
          font-size:22px; font-weight:800; color:#1d3528; margin-top:10px;
        }

        /* Actions */
        .cfg-actions { display:flex; gap:12px; margin-top:20px; align-items:center; }
        .cfg-btn-save {
          display:flex; align-items:center; gap:8px;
          padding:12px 28px; border-radius:11px; border:none;
          background:linear-gradient(135deg,#1d3528,#2a4a36);
          color:#fff; font-size:13px; font-weight:700;
          font-family:'Plus Jakarta Sans',sans-serif;
          cursor:pointer; transition:opacity .2s;
          box-shadow:0 4px 14px rgba(29,53,40,.25);
        }
        .cfg-btn-save:hover:not(:disabled) { opacity:.9; }
        .cfg-btn-save:disabled { opacity:.6; cursor:not-allowed; }
        .cfg-success {
          display:flex; align-items:center; gap:8px;
          padding:10px 16px; border-radius:10px;
          background:#f0fdf4; border:1px solid #bbf7d0;
          color:#16a34a; font-size:13px; font-weight:600;
        }
        .cfg-error {
          padding:10px 16px; border-radius:10px;
          background:#fef2f2; border:1px solid #fecaca;
          color:#ef4444; font-size:13px;
        }
      `}</style>

      <div className="cfg">
        <div className="cfg-header">
          <div className="cfg-title">Configuración</div>
          <div className="cfg-sub">Personaliza tu institución</div>
        </div>

        <div className="cfg-grid">

          {/* Info básica */}
          <div className="cfg-card">
            <div className="cfg-card-title">
              <div className="cfg-card-title-ico"><Building2 size={14} color="#1d3528" /></div>
              Información básica
            </div>
            <div className="cfg-field">
              <label className="cfg-label">Nombre de la institución</label>
              <input className="cfg-input" value={form.name} onChange={e => set('name', e.target.value)} />
            </div>
            <div className="cfg-field">
              <label className="cfg-label">Modo de período</label>
              <select className="cfg-select" value={form.period_mode} onChange={e => set('period_mode', e.target.value)}>
                <option value="SEMESTER">Semestral</option>
                <option value="ANNUAL">Anual</option>
                <option value="QUARTER">Trimestral</option>
                <option value="BIMESTER">Bimestral</option>
              </select>
            </div>
          </div>

          {/* Escala */}
          <div className="cfg-card">
            <div className="cfg-card-title">
              <div className="cfg-card-title-ico"><BookOpen size={14} color="#1d3528" /></div>
              Escala de calificación
            </div>
            <div className="cfg-grid2">
              <div className="cfg-field">
                <label className="cfg-label">Nota mínima</label>
                <input className="cfg-input" type="number" min="0" max="10" step="0.5"
                  value={form.grading_min} onChange={e => set('grading_min', e.target.value)} />
              </div>
              <div className="cfg-field">
                <label className="cfg-label">Nota máxima</label>
                <input className="cfg-input" type="number" min="0" max="10" step="0.5"
                  value={form.grading_max} onChange={e => set('grading_max', e.target.value)} />
              </div>
            </div>
            <div className="cfg-scale-preview">{form.grading_min} — {form.grading_max}</div>
          </div>

          {/* Colores */}
          <div className="cfg-card cfg-full">
            <div className="cfg-card-title">
              <div className="cfg-card-title-ico"><Palette size={14} color="#1d3528" /></div>
              Colores institucionales
            </div>
            <div className="cfg-grid2">
              <div className="cfg-field">
                <label className="cfg-label">Color primario</label>
                <div className="cfg-color-row">
                  <input type="color" className="cfg-color-swatch"
                    value={form.primary_color} onChange={e => set('primary_color', e.target.value)} />
                  <input className="cfg-color-text" value={form.primary_color}
                    onChange={e => set('primary_color', e.target.value)} maxLength={7} />
                  <div style={{ width:36, height:36, borderRadius:9, background:form.primary_color, border:'1.5px solid rgba(0,0,0,.1)', flexShrink:0 }} />
                </div>
              </div>
              <div className="cfg-field">
                <label className="cfg-label">Color secundario</label>
                <div className="cfg-color-row">
                  <input type="color" className="cfg-color-swatch"
                    value={form.secondary_color} onChange={e => set('secondary_color', e.target.value)} />
                  <input className="cfg-color-text" value={form.secondary_color}
                    onChange={e => set('secondary_color', e.target.value)} maxLength={7} />
                  <div style={{ width:36, height:36, borderRadius:9, background:form.secondary_color, border:'1.5px solid rgba(0,0,0,.1)', flexShrink:0 }} />
                </div>
              </div>
            </div>
            {/* Preview */}
            <div className="cfg-preview-bar" style={{ background: form.primary_color, marginTop:14 }}>
              <div className="cfg-preview-logo" style={{ background:`${form.secondary_color}26`, border:`2px solid ${form.secondary_color}` }}>
                {logoPreview
                  ? <Image src={logoPreview} alt="logo" width={34} height={34} unoptimized />
                  : <span style={{ color: form.secondary_color }}>{form.name[0] ?? 'I'}</span>
                }
              </div>
              <span style={{ color:'#fff', fontWeight:700, fontSize:13 }}>{form.name || 'Mi Institución'}</span>
              <span style={{ color:form.secondary_color, fontSize:9, fontWeight:700, letterSpacing:2, textTransform:'uppercase', marginLeft:8 }}>RECTOR</span>
            </div>
          </div>

          {/* Logo */}
          <div className="cfg-card cfg-full">
            <div className="cfg-card-title">
              <div className="cfg-card-title-ico"><Upload size={14} color="#1d3528" /></div>
              Logo institucional
            </div>
            {logoPreview ? (
              <div className="cfg-logo-preview">
                <Image src={logoPreview} alt="Logo" width={60} height={60} unoptimized />
                <div>
                  <div style={{ fontSize:13, fontWeight:700, color:'#1d3528' }}>Logo cargado</div>
                  <div style={{ fontSize:11, color:'#9aab9f', marginTop:3 }}>Se guardará al hacer clic en Guardar</div>
                </div>
                <button className="cfg-logo-remove" onClick={removeLogo} type="button">
                  <X size={13} />
                </button>
              </div>
            ) : (
              <label className="cfg-logo-upload">
                <input ref={fileRef} type="file" accept="image/png,image/jpeg,image/svg+xml,image/webp" onChange={handleLogoChange} />
                <div className="cfg-logo-upload-ico"><Upload size={20} color="#1d3528" /></div>
                <div className="cfg-logo-upload-text">Haz clic para subir el logo</div>
                <div className="cfg-logo-upload-sub">PNG, JPG, SVG o WebP · Máx. 2MB</div>
              </label>
            )}
          </div>

          {/* Módulo padres */}
          <div className="cfg-card cfg-full">
            <div className="cfg-card-title">
              <div className="cfg-card-title-ico"><Users size={14} color="#1d3528" /></div>
              Módulo de padres de familia
            </div>
            <div
              className={`cfg-toggle-card${form.enable_parents ? ' on' : ''}`}
              onClick={() => setForm(p => ({ ...p, enable_parents: !p.enable_parents }))}
            >
              <div>
                <div className="cfg-toggle-name">Habilitar acceso para padres / acudientes</div>
                <div className="cfg-toggle-desc">
                  Cuando está activo, los padres vinculados pueden iniciar sesión y consultar notas, actividades y calendario de sus hijos.
                </div>
                <div className={`cfg-toggle-badge${form.enable_parents ? ' on' : ' off'}`}>
                  <span style={{ width:6, height:6, borderRadius:'50%', background:'currentColor', display:'inline-block' }} />
                  {form.enable_parents ? 'Habilitado' : 'Deshabilitado'}
                </div>
              </div>
              <div
                className={`cfg-toggle-pill${form.enable_parents ? ' on' : ''}`}
                onClick={e => { e.stopPropagation(); setForm(p => ({ ...p, enable_parents: !p.enable_parents })) }}
              >
                <div className="cfg-toggle-knob" />
              </div>
            </div>
          </div>

        </div>

        <div className="cfg-actions">
          <button className="cfg-btn-save" disabled={saving || !institution?.id} onClick={handleSave}>
            {saving ? <><Loader2 size={14} className="spin" /> Guardando...</> : <><Save size={14} /> Guardar cambios</>}
          </button>
          {success && <div className="cfg-success" role="status">
            <svg className="draw-check inline size-4 mr-2 align-[-3px]" viewBox="0 0 24 24" aria-hidden><circle cx="12" cy="12" r="10" pathLength="1" /><path d="M7 12.5l3.2 3.2L17 9" pathLength="1" /></svg>
            Cambios guardados correctamente
          </div>}
          {error   && <div className="cfg-error">{error}</div>}
        </div>
      </div>
    </>
  )
}