'use client'

import { useState, useEffect, useRef } from 'react'
import { requestsService } from '@/lib/api/requests.service'
import { Loader2, CheckCircle, Building2, User, Mail, Phone, MapPin, BookOpen, Palette, ChevronDown, Upload, X, Settings, AlertTriangle } from 'lucide-react'

type Step = 1 | 2 | 3 | 4
interface Country { name: { common: string }; cca2: string; flags: { svg: string } }

export default function RegistroPage() {
  const [step, setStep]       = useState<Step>(1)
  const [loading, setLoading] = useState(false)
  const [error, setError]     = useState('')
  const [success, setSuccess] = useState(false)

  const [countries,     setCountries]     = useState<{ code: string; name: string }[]>([])
  const [cities,        setCities]        = useState<string[]>([])
  const [loadingCities, setLoadingCities] = useState(false)

  const [logoPreview, setLogoPreview] = useState<string | null>(null)
  const [logoBase64,  setLogoBase64]  = useState<string | null>(null)
  const fileRef = useRef<HTMLInputElement>(null)

  const [form, setForm] = useState({
    institution_name:        '',
    nit:                     '',
    rector_name:             '',
    rector_email:            '',
    rector_phone:            '',
    city:                    '',
    country:                 '',
    primary_color:           '#2E5E1E',
    secondary_color:         '#C9A84C',
    grading_min:             '0',
    grading_max:             '5',
    period_mode:             'SEMESTER',
    weeks_per_period:        '16',
    min_graded_activities:   '3',
    activity_loss_threshold: '3',
    at_risk_threshold:       '2',
    enable_parents:          false,
  })
  const set = (k: string, v: string) => setForm(p => ({ ...p, [k]: v }))

  useEffect(() => {
    fetch('https://restcountries.com/v3.1/all?fields=name,cca2')
      .then(r => r.json())
      .then((data: Country[]) => {
        const sorted = data
          .map(c => ({ code: c.cca2, name: c.name.common }))
          .sort((a, b) => a.name.localeCompare(b.name))
        setCountries(sorted)
        const co = sorted.find(c => c.code === 'CO')
        if (co) { set('country', co.name); loadCities(co.name) }
      })
      .catch(() => {})
  }, [])

  const loadCities = async (countryName: string) => {
    setLoadingCities(true); setCities([]); set('city', '')
    try {
      const res = await fetch('https://countriesnow.space/api/v0.1/countries/cities', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ country: countryName }),
      })
      const data = await res.json()
      if (data.data) setCities(data.data.sort())
    } catch { setCities([]) } finally { setLoadingCities(false) }
  }

  const handleLogoChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0]
    if (!file) return
    if (file.size > 2 * 1024 * 1024) { setError('El logo no puede superar 2MB'); return }
    const reader = new FileReader()
    reader.onload = () => {
      const result = reader.result as string
      setLogoPreview(result)
      setLogoBase64(result)
    }
    reader.readAsDataURL(file)
  }

  const removeLogo = () => {
    setLogoPreview(null)
    setLogoBase64(null)
    if (fileRef.current) fileRef.current.value = ''
  }

  const handleSubmit = async () => {
    setLoading(true); setError('')
    try {
      await requestsService.create({
        institution_name:        form.institution_name,
        nit:                     form.nit,
        rector_name:             form.rector_name,
        rector_email:            form.rector_email,
        rector_phone:            form.rector_phone || undefined,
        city:                    form.city || undefined,
        country:                 form.country,
        logo_url:                logoBase64 || null,
        primary_color:           form.primary_color,
        secondary_color:         form.secondary_color,
        grading_min:             form.grading_min as unknown as string,
        grading_max:             form.grading_max as unknown as string,
        period_mode:             form.period_mode,
        weeks_per_period:        parseInt(form.weeks_per_period) as unknown as string,
        min_graded_activities:   parseInt(form.min_graded_activities) as unknown as string,
        activity_loss_threshold: parseInt(form.activity_loss_threshold) as unknown as string,
        at_risk_threshold:       parseInt(form.at_risk_threshold) as unknown as string,
        enable_parents:          form.enable_parents,
      })
      setSuccess(true)
    } catch (err: unknown) {
      const e = err as { response?: { data?: { error?: string } } }
      setError(e.response?.data?.error || 'Error al enviar la solicitud')
    } finally { setLoading(false) }
  }

  const validateStep1 = () => {
    if (!form.institution_name.trim()) { setError('El nombre de la institución es obligatorio'); return false }
    if (!form.nit.trim())              { setError('El NIT es obligatorio'); return false }
    setError(''); return true
  }
  const validateStep2 = () => {
    if (!form.rector_name.trim())  { setError('El nombre del rector es obligatorio'); return false }
    if (!form.rector_email.trim()) { setError('El email del rector es obligatorio'); return false }
    setError(''); return true
  }
  const validateStep3 = () => { setError(''); return true }
  const validateStep4 = () => {
    if (parseInt(form.min_graded_activities) < 1) { setError('El mínimo de actividades debe ser al menos 1'); return false }
    if (parseInt(form.activity_loss_threshold) < 1) { setError('El umbral de pérdida debe ser al menos 1'); return false }
    setError(''); return true
  }

  const nextStep = () => {
    if (step === 1 && !validateStep1()) return
    if (step === 2 && !validateStep2()) return
    if (step === 3 && !validateStep3()) return
    setStep(s => (s + 1) as Step)
  }

  if (success) {
    return (
      <div style={{
        minHeight: '100vh', display: 'flex', alignItems: 'center', justifyContent: 'center',
        background: '#f0f7eb', fontFamily: 'Poppins, sans-serif',
      }}>
        <div style={{
          background: '#fff', borderRadius: 24, padding: '48px 40px',
          textAlign: 'center', maxWidth: 400, boxShadow: '0 8px 32px rgba(46,94,30,.12)',
        }}>
          <CheckCircle size={56} color="#22c55e" style={{ marginBottom: 16 }} />
          <div style={{ fontSize: 22, fontWeight: 800, color: '#1d3528', marginBottom: 8 }}>
            ¡Solicitud enviada!
          </div>
          <div style={{ fontSize: 13, color: '#6b8070', lineHeight: 1.6, marginBottom: 24 }}>
            Revisaremos tu solicitud y te notificaremos al correo <strong>{form.rector_email}</strong> con las credenciales de acceso.
          </div>
          <a href="/login" style={{
            display: 'inline-block', padding: '12px 32px', borderRadius: 30,
            background: 'linear-gradient(135deg,#2E5E1E,#3d7a25)', color: '#fff',
            fontWeight: 700, fontSize: 13, textDecoration: 'none',
          }}>
            Ir al login
          </a>
        </div>
      </div>
    )
  }

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap');
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        .reg-root {
          font-family: 'Poppins', sans-serif;
          min-height: 100vh; display: flex;
          background: #f0f7eb;
        }

        .reg-left {
          width: 50%; flex-shrink: 0;
          position: sticky; top: 0;
          height: 100vh; overflow: hidden;
        }
        .reg-left-img {
          width: 100%; height: 100%;
          object-fit: cover; object-position: center; display: block;
        }

        .reg-right {
          width: 50%; flex-shrink: 0;
          background: #f0f7eb;
          display: flex; flex-direction: column;
          align-items: center; justify-content: center;
          padding: 32px 52px;
          overflow-y: auto; min-height: 100vh;
        }

        .reg-logo { height: 160px; object-fit: contain; margin-bottom: 12px; }

        /* Steps */
        .reg-steps {
          display: flex; align-items: center;
          margin-bottom: 28px; width: 100%;
        }
        .reg-step-item {
          display: flex; flex-direction: column; align-items: center; flex: 1;
        }
        .reg-step-circle {
          width: 30px; height: 30px; border-radius: 50%;
          display: flex; align-items: center; justify-content: center;
          font-size: 11px; font-weight: 800; transition: all .2s;
        }
        .reg-step-circle.done    { background: #2E5E1E; color: #fff; }
        .reg-step-circle.active  { background: #2E5E1E; color: #fff; box-shadow: 0 0 0 4px rgba(46,94,30,.18); }
        .reg-step-circle.pending { background: #e5e7eb; color: #9ca3af; }
        .reg-step-label  { font-size: 9px; font-weight: 600; color: #9aab9f; margin-top: 4px; }
        .reg-step-label.active { color: #2E5E1E; }
        .reg-step-line   { height: 2px; flex: 1; background: #e5e7eb; margin-bottom: 18px; transition: background .2s; }
        .reg-step-line.done { background: #2E5E1E; }

        /* Fields */
        .reg-field { margin-bottom: 16px; width: 100%; }
        .reg-label {
          display: flex; align-items: center; gap: 6px;
          font-size: 10px; font-weight: 700; color: #6b8070;
          text-transform: uppercase; letter-spacing: .6px; margin-bottom: 6px;
        }
        .reg-input, .reg-select {
          width: 100%; border: 1.5px solid #dde5da; border-radius: 11px;
          padding: 11px 14px; font-size: 13px; color: #1d3528;
          font-family: 'Poppins', sans-serif; outline: none;
          background: #fff; transition: border-color .2s, box-shadow .2s;
          appearance: none;
        }
        .reg-input:focus, .reg-select:focus {
          border-color: #2E5E1E; box-shadow: 0 0 0 3px rgba(46,94,30,.1);
        }
        .reg-input::placeholder { color: #c5c5c5; }
        .reg-select { cursor: pointer; padding-right: 36px; }
        .reg-select-wrap { position: relative; }
        .reg-select-wrap .chev {
          position: absolute; right: 12px; top: 50%;
          transform: translateY(-50%); pointer-events: none; color: #9aab9f;
        }
        .reg-grid2 { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }

        /* Logo */
        .reg-logo-upload {
          width: 100%; border: 2px dashed #c5d5bf; border-radius: 14px;
          padding: 20px; display: flex; flex-direction: column;
          align-items: center; gap: 8px; cursor: pointer;
          background: #fff; transition: border-color .2s;
          position: relative;
        }
        .reg-logo-upload:hover { border-color: #2E5E1E; }
        .reg-logo-upload input { position: absolute; inset: 0; opacity: 0; cursor: pointer; }
        .reg-logo-upload-icon {
          width: 44px; height: 44px; border-radius: 12px;
          background: rgba(46,94,30,.08);
          display: flex; align-items: center; justify-content: center;
        }
        .reg-logo-upload-text { font-size: 12px; color: #6b8070; font-weight: 600; }
        .reg-logo-upload-sub  { font-size: 10px; color: #9aab9f; }

        .reg-logo-preview {
          width: 100%; border-radius: 14px; border: 1.5px solid #dde5da;
          background: #fff; padding: 12px 16px;
          display: flex; align-items: center; gap: 12px;
        }
        .reg-logo-preview img {
          width: 56px; height: 56px; border-radius: 10px;
          object-fit: contain; border: 1px solid #e5e7eb;
        }
        .reg-logo-preview-name { font-size: 12px; font-weight: 600; color: #1d3528; }
        .reg-logo-preview-sub  { font-size: 10px; color: #9aab9f; margin-top: 2px; }
        .reg-logo-remove {
          margin-left: auto; width: 28px; height: 28px; border-radius: 50%;
          border: none; background: #fef2f2; cursor: pointer;
          display: flex; align-items: center; justify-content: center;
          color: #ef4444;
        }

        /* Colors */
        .reg-color-row { display: flex; align-items: center; gap: 10px; }
        .reg-color-swatch {
          width: 36px; height: 36px; border-radius: 9px; padding: 2px;
          border: 1.5px solid #dde5da; cursor: pointer; background: #fff; overflow: hidden;
        }
        .reg-color-swatch::-webkit-color-swatch-wrapper { padding: 0; border-radius: 7px; }
        .reg-color-swatch::-webkit-color-swatch { border: none; border-radius: 7px; }
        .reg-color-val {
          flex: 1; border: 1.5px solid #dde5da; border-radius: 11px;
          padding: 10px 14px; font-size: 13px; color: #1d3528;
          font-family: 'Poppins', sans-serif; outline: none;
          background: #fff; font-family: monospace; transition: border-color .2s;
        }
        .reg-color-val:focus { border-color: #2E5E1E; }

        /* Period */
        .reg-period-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
        .reg-period-btn {
          padding: 12px; border-radius: 11px; border: 1.5px solid #dde5da;
          background: #fff; cursor: pointer; text-align: center;
          font-family: 'Poppins', sans-serif; font-size: 12px; font-weight: 600;
          color: #6b8070; transition: all .15s;
        }
        .reg-period-btn.sel { border-color: #2E5E1E; background: rgba(46,94,30,.06); color: #2E5E1E; }

        /* Config académica */
        .reg-config-card {
          background: #fff; border-radius: 14px;
          border: 1.5px solid #dde5da;
          padding: 16px 18px; margin-bottom: 14px; width: 100%;
        }
        .reg-config-card-title {
          font-size: 11px; font-weight: 800; color: #1d3528;
          margin-bottom: 4px; display: flex; align-items: center; gap: 7px;
        }
        .reg-config-card-desc {
          font-size: 10px; color: #9aab9f; line-height: 1.5; margin-bottom: 12px;
        }
        .reg-config-input {
          width: 100%; border: 1.5px solid #dde5da; border-radius: 10px;
          padding: 10px 14px; font-size: 15px; font-weight: 700; color: #1d3528;
          font-family: 'Poppins', sans-serif; outline: none; background: #fafafa;
          text-align: center; transition: border-color .2s;
        }
        .reg-config-input:focus { border-color: #2E5E1E; background: #fff; }

        .reg-config-hint {
          display: flex; align-items: flex-start; gap: 8px;
          background: #fdf8ee; border: 1px solid rgba(201,168,76,.25);
          border-radius: 10px; padding: 10px 14px; margin-bottom: 14px;
          font-size: 11px; color: #92731f; line-height: 1.5; width: 100%;
        }

        /* Buttons */
        .reg-btn {
          width: 100%; height: 48px; border-radius: 30px; border: none;
          background: linear-gradient(135deg,#2E5E1E,#3d7a25);
          color: #fff; font-family: 'Poppins', sans-serif;
          font-size: 13px; font-weight: 700; letter-spacing: 1px;
          cursor: pointer; display: flex; align-items: center;
          justify-content: center; gap: 8px;
          box-shadow: 0 6px 20px rgba(46,94,30,.3);
          transition: opacity .2s, transform .2s; margin-top: 8px;
        }
        .reg-btn:hover:not(:disabled) { opacity: .92; transform: translateY(-1px); }
        .reg-btn:disabled { opacity: .6; cursor: not-allowed; }
        .reg-btn-back {
          width: 100%; height: 40px; border-radius: 30px;
          border: 1.5px solid #dde5da; background: #fff;
          color: #6b8070; font-family: 'Poppins', sans-serif;
          font-size: 12px; font-weight: 600; cursor: pointer;
          margin-top: 8px; transition: border-color .15s;
        }
        .reg-btn-back:hover { border-color: #9aab9f; }

        .reg-error {
          background: #fef2f2; border: 1px solid #fecaca;
          color: #ef4444; font-size: 12px;
          padding: 10px 14px; border-radius: 10px;
          margin-bottom: 14px; width: 100%;
        }

        .reg-login-link {
          font-size: 12px; color: #9aab9f; margin-top: 16px; text-align: center;
        }
        .reg-login-link a { color: #2E5E1E; font-weight: 700; text-decoration: none; }

        @keyframes spin   { to { transform: rotate(360deg); } }
        @keyframes fadeUp { from{opacity:0;transform:translateY(10px)} to{opacity:1;transform:translateY(0)} }
        .spin     { animation: spin 1s linear infinite; }
        .fade-up  { animation: fadeUp .3s ease both; }

        /* ── MOBILE ── */
        @media (max-width: 768px) {
          .reg-root { flex-direction: column; min-height: 100vh; }

          /* formulario ocupa todo el ancho y va arriba */
          .reg-right {
            width: 100%; order: 1;
            min-height: 0; padding: 36px 24px 32px;
          }

          /* imagen sticky → franja decorativa abajo */
          .reg-left {
            width: 100%; order: 2;
            position: relative; top: auto;
            height: 260px; flex-shrink: 0;
            overflow: hidden;
          }

          /* gradiente blanco→transparente */
          .reg-left::before {
            content: '';
            position: absolute; top: 0; left: 0; right: 0;
            height: 72px;
            background: linear-gradient(to bottom, #f0f7eb 0%, transparent 100%);
            z-index: 2; pointer-events: none;
          }

          /* tinte oscuro */
          .reg-left::after {
            content: '';
            position: absolute; inset: 0;
            background: rgba(13,31,22,0.20);
            z-index: 1; pointer-events: none;
          }

          .reg-left-img { object-position: top center; }

          .reg-logo { height: 110px; }
          .reg-grid2 { grid-template-columns: 1fr; }
        }

        @media (max-width: 420px) {
          .reg-right { padding: 28px 16px 24px; }
          .reg-left  { height: 200px; }
        }

        /* Toggle padres */
        .reg-toggle-card {
          width: 100%; background: #fff; border-radius: 14px;
          border: 1.5px solid #dde5da; padding: 16px 18px;
          margin-bottom: 14px; cursor: pointer;
          display: flex; align-items: center; justify-content: space-between; gap: 14px;
          transition: border-color .2s, background .2s;
        }
        .reg-toggle-card.on { border-color: #2E5E1E; background: rgba(46,94,30,.04); }
        .reg-toggle-name { font-size: 12px; font-weight: 800; color: #1d3528; margin-bottom: 3px; display: flex; align-items: center; gap: 6px; }
        .reg-toggle-desc { font-size: 10px; color: #9aab9f; line-height: 1.5; }
        .reg-toggle-pill {
          width: 44px; height: 24px; border-radius: 12px;
          background: #e5e7eb; position: relative;
          transition: background .25s; flex-shrink: 0;
        }
        .reg-toggle-pill.on { background: #2E5E1E; }
        .reg-toggle-knob {
          position: absolute; top: 3px; left: 3px;
          width: 18px; height: 18px; border-radius: 50%;
          background: #fff; box-shadow: 0 1px 4px rgba(0,0,0,.18);
          transition: transform .25s;
        }
        .reg-toggle-pill.on .reg-toggle-knob { transform: translateX(20px); }

      `}</style>

      <div className="reg-root">

        {/* Izquierdo */}
        <div className="reg-left">
          <img className="reg-left-img" src="/registro_imagen.png" alt="MINIMU" />
        </div>

        {/* Derecho */}
        <div className="reg-right">
          <img src="/logo.png" alt="MINIMU" className="reg-logo" />

          {/* Steps */}
          <div className="reg-steps">
            {[
              { num: 1, label: 'Institución' },
              { num: 2, label: 'Rector' },
              { num: 3, label: 'Visual' },
              { num: 4, label: 'Académico' },
            ].map((s, i, arr) => (
              <div key={s.num} style={{ display: 'flex', alignItems: 'center', flex: 1 }}>
                <div className="reg-step-item">
                  <div className={`reg-step-circle ${step > s.num ? 'done' : step === s.num ? 'active' : 'pending'}`}>
                    {step > s.num ? '✓' : s.num}
                  </div>
                  <div className={`reg-step-label ${step === s.num ? 'active' : ''}`}>{s.label}</div>
                </div>
                {i < arr.length - 1 && (
                  <div className={`reg-step-line ${step > s.num ? 'done' : ''}`} />
                )}
              </div>
            ))}
          </div>

          {error && <div className="reg-error">{error}</div>}

          {/* ── STEP 1: Institución ── */}
          {step === 1 && (
            <div className="fade-up" style={{ width: '100%' }}>
              <div className="reg-field">
                <label className="reg-label"><Building2 size={11} /> Nombre de la institución</label>
                <input className="reg-input" placeholder="Ej: Colegio San José"
                  value={form.institution_name} onChange={e => set('institution_name', e.target.value)} />
              </div>

              <div className="reg-field">
                <label className="reg-label">NIT</label>
                <input className="reg-input" placeholder="Ej: 900123456-1"
                  value={form.nit} onChange={e => set('nit', e.target.value)} />
              </div>

              <div className="reg-field">
                <label className="reg-label"><Upload size={11} /> Logo de la institución</label>
                {logoPreview ? (
                  <div className="reg-logo-preview">
                    <img src={logoPreview} alt="Logo" />
                    <div>
                      <div className="reg-logo-preview-name">Logo cargado</div>
                      <div className="reg-logo-preview-sub">Se enviará con la solicitud</div>
                    </div>
                    <button className="reg-logo-remove" onClick={removeLogo} type="button">
                      <X size={13} />
                    </button>
                  </div>
                ) : (
                  <label className="reg-logo-upload">
                    <input ref={fileRef} type="file"
                      accept="image/png,image/jpeg,image/svg+xml,image/webp"
                      onChange={handleLogoChange} />
                    <div className="reg-logo-upload-icon">
                      <Upload size={20} color="#2E5E1E" />
                    </div>
                    <div className="reg-logo-upload-text">Haz clic para subir el logo</div>
                    <div className="reg-logo-upload-sub">PNG, JPG, SVG o WebP · Máx. 2MB · Opcional</div>
                  </label>
                )}
              </div>

              <div className="reg-grid2">
                <div className="reg-field">
                  <label className="reg-label"><MapPin size={11} /> País</label>
                  <div className="reg-select-wrap">
                    <select className="reg-select" value={form.country}
                      onChange={e => { set('country', e.target.value); loadCities(e.target.value) }}>
                      <option value="">Selecciona...</option>
                      {countries.map(c => <option key={c.code} value={c.name}>{c.name}</option>)}
                    </select>
                    <ChevronDown size={13} className="chev" />
                  </div>
                </div>
                <div className="reg-field">
                  <label className="reg-label">Ciudad</label>
                  <div className="reg-select-wrap">
                    <select className="reg-select" value={form.city}
                      onChange={e => set('city', e.target.value)}
                      disabled={loadingCities || cities.length === 0}>
                      <option value="">{loadingCities ? 'Cargando...' : 'Selecciona...'}</option>
                      {cities.map(c => <option key={c} value={c}>{c}</option>)}
                    </select>
                    <ChevronDown size={13} className="chev" />
                  </div>
                </div>
              </div>

              <button className="reg-btn" onClick={nextStep}>Siguiente →</button>
              <div className="reg-login-link">¿Ya tienes cuenta? <a href="/login">Iniciar sesión</a></div>
            </div>
          )}

          {/* ── STEP 2: Rector ── */}
          {step === 2 && (
            <div className="fade-up" style={{ width: '100%' }}>
              <div className="reg-field">
                <label className="reg-label"><User size={11} /> Nombre completo del rector</label>
                <input className="reg-input" placeholder="Ej: Carlos Andrés Pérez"
                  value={form.rector_name} onChange={e => set('rector_name', e.target.value)} />
              </div>
              <div className="reg-field">
                <label className="reg-label"><Mail size={11} /> Correo electrónico</label>
                <input className="reg-input" type="email" placeholder="rector@colegio.edu.co"
                  value={form.rector_email} onChange={e => set('rector_email', e.target.value)} />
              </div>
              <div className="reg-field">
                <label className="reg-label"><Phone size={11} /> Teléfono</label>
                <input className="reg-input" placeholder="3001234567 (opcional)"
                  value={form.rector_phone} onChange={e => set('rector_phone', e.target.value)} />
              </div>
              <div style={{ display: 'flex', gap: 10, marginTop: 8 }}>
                <button className="reg-btn-back" onClick={() => setStep(1)}>← Volver</button>
                <button className="reg-btn" style={{ flex: 1, marginTop: 0 }} onClick={nextStep}>Siguiente →</button>
              </div>
            </div>
          )}

          {/* ── STEP 3: Visual ── */}
          {step === 3 && (
            <div className="fade-up" style={{ width: '100%' }}>
              <div className="reg-field">
                <label className="reg-label"><Palette size={11} /> Color primario</label>
                <div className="reg-color-row">
                  <input type="color" className="reg-color-swatch"
                    value={form.primary_color} onChange={e => set('primary_color', e.target.value)} />
                  <input className="reg-color-val" value={form.primary_color}
                    onChange={e => set('primary_color', e.target.value)} placeholder="#2E5E1E" />
                  <div style={{ width: 36, height: 36, borderRadius: 9, background: form.primary_color,
                    border: '1.5px solid rgba(0,0,0,.1)', flexShrink: 0 }} />
                </div>
              </div>

              <div className="reg-field">
                <label className="reg-label"><Palette size={11} /> Color secundario</label>
                <div className="reg-color-row">
                  <input type="color" className="reg-color-swatch"
                    value={form.secondary_color} onChange={e => set('secondary_color', e.target.value)} />
                  <input className="reg-color-val" value={form.secondary_color}
                    onChange={e => set('secondary_color', e.target.value)} placeholder="#C9A84C" />
                  <div style={{ width: 36, height: 36, borderRadius: 9, background: form.secondary_color,
                    border: '1.5px solid rgba(0,0,0,.1)', flexShrink: 0 }} />
                </div>
              </div>

              <div className="reg-field">
                <label className="reg-label"><BookOpen size={11} /> Escala de calificación</label>
                <div className="reg-grid2">
                  <div>
                    <label className="reg-label" style={{ fontSize: 9 }}>Mínima</label>
                    <input className="reg-input" type="number" min="0" max="10" step="0.5"
                      value={form.grading_min} onChange={e => set('grading_min', e.target.value)} />
                  </div>
                  <div>
                    <label className="reg-label" style={{ fontSize: 9 }}>Máxima</label>
                    <input className="reg-input" type="number" min="1" max="10" step="0.5"
                      value={form.grading_max} onChange={e => set('grading_max', e.target.value)} />
                  </div>
                </div>
              </div>

              <div className="reg-field">
                <label className="reg-label">Modo de períodos</label>
                <div className="reg-period-grid">
                  {[
                    { val: 'SEMESTER', label: 'Semestral',  sub: '2 por año' },
                    { val: 'QUARTER',  label: 'Trimestral', sub: '4 por año' },
                    { val: 'BIMESTER', label: 'Bimestral',  sub: '6 por año' },
                    { val: 'ANNUAL',   label: 'Anual',      sub: '1 por año' },
                  ].map(p => (
                    <button key={p.val}
                      className={`reg-period-btn ${form.period_mode === p.val ? 'sel' : ''}`}
                      onClick={() => set('period_mode', p.val)} type="button">
                      <div>{p.label}</div>
                      <div style={{ fontSize: 10, fontWeight: 400, color: '#9aab9f', marginTop: 2 }}>{p.sub}</div>
                    </button>
                  ))}
                </div>
              </div>

              {/* Preview */}
              <div style={{ borderRadius: 14, overflow: 'hidden', marginBottom: 16,
                border: '1.5px solid #dde5da' }}>
                <div style={{ background: form.primary_color, padding: '12px 16px',
                  display: 'flex', alignItems: 'center', gap: 10 }}>
                  {logoPreview
                    ? <img src={logoPreview} alt="logo" style={{ width: 32, height: 32,
                        borderRadius: 8, objectFit: 'contain', background: '#fff' }} />
                    : <div style={{ width: 32, height: 32, borderRadius: 8,
                        background: form.secondary_color, display: 'flex', alignItems: 'center',
                        justifyContent: 'center', fontWeight: 800,
                        color: form.primary_color, fontSize: 14 }}>
                        {form.institution_name[0] ?? 'I'}
                      </div>
                  }
                  <span style={{ color: '#fff', fontWeight: 700, fontSize: 13 }}>
                    {form.institution_name || 'Mi Institución'}
                  </span>
                </div>
                <div style={{ padding: '8px 16px', background: '#fff',
                  fontSize: 11, color: '#9aab9f' }}>
                  Vista previa de tu marca institucional
                </div>
              </div>

              <div style={{ display: 'flex', gap: 10 }}>
                <button className="reg-btn-back" onClick={() => setStep(2)}>← Volver</button>
                <button className="reg-btn" style={{ flex: 1, marginTop: 0 }} onClick={nextStep}>Siguiente →</button>
              </div>
            </div>
          )}

          {/* ── STEP 4: Configuración académica ── */}
          {step === 4 && (
            <div className="fade-up" style={{ width: '100%' }}>

              <div className="reg-config-hint">
                <AlertTriangle size={14} style={{ flexShrink: 0, marginTop: 1 }} />
                <span>Esta configuración define las reglas académicas de tu institución. Podrás ajustarla después desde el panel del rector.</span>
              </div>

              {/* Semanas por período */}
              <div className="reg-config-card">
                <div className="reg-config-card-title">
                  <Settings size={13} color="#1d3528" />
                  Semanas por período
                </div>
                <div className="reg-config-card-desc">
                  Duración de cada período académico en semanas. Por defecto 16 semanas (un semestre estándar).
                </div>
                <input className="reg-config-input" type="number" min="4" max="52"
                  value={form.weeks_per_period}
                  onChange={e => set('weeks_per_period', e.target.value)} />
              </div>

              {/* Mínimo de actividades */}
              <div className="reg-config-card">
                <div className="reg-config-card-title">
                  <BookOpen size={13} color="#1d3528" />
                  Mínimo de actividades calificadas
                </div>
                <div className="reg-config-card-desc">
                  Número mínimo de actividades que debe tener calificación en el período para que el estudiante sea evaluado correctamente.
                </div>
                <input className="reg-config-input" type="number" min="1" max="20"
                  value={form.min_graded_activities}
                  onChange={e => set('min_graded_activities', e.target.value)} />
              </div>

              {/* Umbral de pérdida */}
              <div className="reg-config-card" style={{ borderColor: '#fecaca' }}>
                <div className="reg-config-card-title" style={{ color: '#ef4444' }}>
                  <AlertTriangle size={13} color="#ef4444" />
                  Actividades sin entregar que causan pérdida automática
                </div>
                <div className="reg-config-card-desc">
                  Si un estudiante tiene este número o más de actividades entregadas en blanco o sin entregar, pierde automáticamente la materia.
                </div>
                <input className="reg-config-input" type="number" min="1" max="20"
                  style={{ borderColor: '#fecaca', color: '#ef4444' }}
                  value={form.activity_loss_threshold}
                  onChange={e => set('activity_loss_threshold', e.target.value)} />
              </div>

              {/* Umbral de riesgo */}
              <div className="reg-config-card" style={{ borderColor: '#fde68a' }}>
                <div className="reg-config-card-title" style={{ color: '#d97706' }}>
                  <AlertTriangle size={13} color="#d97706" />
                  Actividades sin entregar para alerta de riesgo
                </div>
                <div className="reg-config-card-desc">
                  Si un estudiante tiene este número de actividades sin entregar, se marca en riesgo académico y se notifica al docente y rector.
                </div>
                <input className="reg-config-input" type="number" min="1" max="20"
                  style={{ borderColor: '#fde68a', color: '#d97706' }}
                  value={form.at_risk_threshold}
                  onChange={e => set('at_risk_threshold', e.target.value)} />
              </div>

              {/* Módulo de padres */}
              <div
                className={`reg-toggle-card${form.enable_parents ? ' on' : ''}`}
                onClick={() => setForm(p => ({ ...p, enable_parents: !p.enable_parents }))}
              >
                <div>
                  <div className="reg-toggle-name">
                    👨‍👩‍👧 Módulo de padres de familia
                  </div>
                  <div className="reg-toggle-desc">
                    Permite que los padres inicien sesión para ver notas, actividades y calendario de sus hijos. Puedes cambiarlo después desde configuración.
                  </div>
                </div>
                <div className={`reg-toggle-pill${form.enable_parents ? ' on' : ''}`}>
                  <div className="reg-toggle-knob" />
                </div>
              </div>

              <div style={{ display: 'flex', gap: 10 }}>
                <button className="reg-btn-back" onClick={() => setStep(3)}>← Volver</button>
                <button className="reg-btn" style={{ flex: 1, marginTop: 0 }}
                  disabled={loading} onClick={handleSubmit}>
                  {loading
                    ? <><Loader2 size={16} className="spin" /> Enviando...</>
                    : 'Enviar solicitud ✓'
                  }
                </button>
              </div>
            </div>
          )}
        </div>
      </div>
    </>
  )
}