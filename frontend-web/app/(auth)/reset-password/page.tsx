'use client'

import { useState, useEffect, Suspense } from 'react'
import { useSearchParams, useRouter } from 'next/navigation'
import { apiClient } from '@/lib/api/client'
import { Loader2, Mail, KeyRound, CheckCircle } from 'lucide-react'

function ResetPasswordContent() {
  const searchParams = useSearchParams()
  const router       = useRouter()
  const token        = searchParams.get('token')

  const [email,     setEmail]    = useState('')
  const [password,  setPassword] = useState('')
  const [password2, setPassword2]= useState('')
  const [showPass,  setShowPass] = useState(false)
  const [showPass2, setShowPass2]= useState(false)
  const [loading,   setLoading]  = useState(false)
  const [error,     setError]    = useState('')
  const [success,   setSuccess]  = useState(false)
  const [sent,      setSent]     = useState(false)

  const handleRequest = async (e: React.FormEvent) => {
    e.preventDefault(); setLoading(true); setError('')
    try {
      await apiClient.post('/auth/password/reset/', { email })
      setSent(true)
    } catch (err: unknown) {
      const e = err as { response?: { data?: { error?: string } } }
      setError(e.response?.data?.error || 'Error al enviar el correo')
    } finally { setLoading(false) }
  }

  const handleConfirm = async (e: React.FormEvent) => {
    e.preventDefault()
    if (password !== password2) { setError('Las contraseñas no coinciden'); return }
    if (password.length < 8)    { setError('Mínimo 8 caracteres'); return }
    setLoading(true); setError('')
    try {
      await apiClient.post('/auth/password/confirm/', { token, password })
      setSuccess(true)
      setTimeout(() => router.push('/login'), 3000)
    } catch (err: unknown) {
      const e = err as { response?: { data?: { error?: string } } }
      setError(e.response?.data?.error || 'Enlace inválido o expirado')
    } finally { setLoading(false) }
  }

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap');
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        .rp-root {
          font-family: 'Poppins', sans-serif;
          min-height: 100vh; width: 100%;
          display: flex; background: #fff; overflow: hidden;
        }

        /* ── IZQUIERDO (formulario) ── */
        .rp-left {
          width: 50%; min-height: 100%;
          display: flex; flex-direction: column;
          align-items: center; justify-content: center;
          background: #ffffff; padding: 48px 56px;
          position: relative; overflow: hidden;
        }

        /* burbujas flotantes igual que login */
        .circle { position: absolute; border-radius: 50%; pointer-events: none; }
        .c1 { width:220px; height:220px; top:-70px; left:-70px; background:rgba(46,94,30,0.18); animation:floatA 7s ease-in-out infinite; }
        .c2 { width:150px; height:150px; bottom:-50px; right:-50px; background:rgba(201,168,76,0.2); animation:floatB 9s ease-in-out infinite; }
        .c3 { width:80px; height:80px; top:18%; right:6%; background:rgba(46,94,30,0.13); animation:floatA 6s ease-in-out infinite 1s; }
        .c4 { width:55px; height:55px; bottom:22%; left:8%; background:rgba(201,168,76,0.18); animation:floatB 8s ease-in-out infinite 0.5s; }
        .c5 { width:35px; height:35px; top:42%; left:14%; background:rgba(46,94,30,0.15); animation:floatA 5s ease-in-out infinite 2s; }
        .c6 { width:28px; height:28px; top:70%; right:18%; background:rgba(201,168,76,0.22); animation:floatB 7s ease-in-out infinite 1.5s; }
        .c7 { width:18px; height:18px; top:12%; left:30%; background:rgba(46,94,30,0.2); animation:floatA 4s ease-in-out infinite 0.8s; }
        .c8 { width:14px; height:14px; bottom:35%; right:10%; background:rgba(201,168,76,0.25); animation:floatB 6s ease-in-out infinite 2.2s; }

        /* ── DERECHO (imagen) ── */
        .rp-right { width: 50%; min-height: 100vh; position: relative; overflow: hidden; }
        .rp-right img.bg {
          position: absolute; inset: 0; width: 100%; height: 100%;
          object-fit: cover; object-position: center;
          animation: zoomIn 1.2s ease-out forwards;
        }

        /* form box */
        .rp-box {
          width: 100%; max-width: 380px;
          display: flex; flex-direction: column; align-items: center;
          position: relative; z-index: 1;
          animation: slideUp 0.7s cubic-bezier(.22,.68,0,1.2) forwards; opacity: 0;
        }

        .rp-logo-img {
          width: 270px; object-fit: contain; margin-bottom: 6px;
          animation: logoPop 0.8s cubic-bezier(.22,.68,0,1.3) 0.3s forwards;
          opacity: 0; transform: scale(0.8);
        }

        .rp-divider {
          display: flex; align-items: center; gap: 12px;
          width: 100%; margin-bottom: 28px;
          animation: fadeIn 0.6s ease 0.6s forwards; opacity: 0;
        }
        .rp-divider::before, .rp-divider::after { content: ''; flex: 1; height: 1px; background: #e0e0e0; }
        .rp-divider span { font-size: 10px; color: #bbb; font-weight: 600; white-space: nowrap; letter-spacing: 1px; }

        .rp-form-inner { width: 100%; animation: fadeIn 0.5s ease 0.7s forwards; opacity: 0; }

        /* input row igual que login */
        .rp-input-row { position: relative; width: 100%; margin-bottom: 22px; }
        .rp-input-icon { position: absolute; left: 0; top: 50%; transform: translateY(-50%); color: #c5c5c5; transition: color 0.2s; }
        .rp-input-row:focus-within .rp-input-icon { color: #2E5E1E; }
        .rp-input-row input {
          width: 100%; border: none; border-bottom: 1.5px solid #e4e4e4; outline: none;
          padding: 10px 32px 10px 26px; font-size: 13px;
          font-family: 'Poppins', sans-serif; color: #444;
          background: transparent; transition: border-color 0.25s;
        }
        .rp-input-row input::placeholder { color: #ccc; }
        .rp-input-row input:focus { border-bottom-color: #2E5E1E; }

        .rp-eye-btn {
          position: absolute; right: 0; top: 50%; transform: translateY(-50%);
          background: none; border: none; cursor: pointer; color: #c5c5c5;
          padding: 0; display: flex; align-items: center; transition: color 0.2s;
        }
        .rp-eye-btn:hover { color: #777; }

        /* botón principal igual que login */
        .rp-btn {
          width: 100%; height: 52px; border-radius: 30px; border: none; cursor: pointer;
          font-family: 'Poppins', sans-serif; font-weight: 700;
          font-size: 13px; letter-spacing: 2.5px; color: white;
          display: flex; align-items: center; justify-content: center; position: relative;
          background: linear-gradient(90deg, #2E5E1E 0%, #3d7a25 100%);
          transition: opacity 0.2s, transform 0.2s, box-shadow 0.2s;
          margin-bottom: 16px; box-shadow: 0 6px 22px rgba(46,94,30,0.32);
        }
        .rp-btn:hover:not(:disabled) { opacity: 0.92; transform: translateY(-2px); box-shadow: 0 10px 28px rgba(46,94,30,0.38); }
        .rp-btn:active:not(:disabled) { transform: translateY(0px); }
        .rp-btn:disabled { opacity: 0.6; cursor: not-allowed; }

        .rp-btn-icon {
          position: absolute; left: 5px; width: 42px; height: 42px;
          border-radius: 50%; background: rgba(255,255,255,0.2);
          display: flex; align-items: center; justify-content: center; transition: transform 0.3s;
        }
        .rp-btn:hover:not(:disabled) .rp-btn-icon { transform: translateX(3px); }

        .rp-back {
          font-size: 12px; color: #aaa; background: none; border: none;
          cursor: pointer; font-family: 'Poppins', sans-serif;
          text-align: center; display: block; width: 100%;
          margin-top: 4px; transition: color 0.2s;
        }
        .rp-back:hover { color: #2E5E1E; }

        .rp-error {
          width: 100%; background: #fef2f2; border: 1px solid #fecaca;
          color: #ef4444; font-size: 12px; padding: 10px 14px; border-radius: 10px;
          margin-bottom: 14px; font-family: 'Poppins', sans-serif;
          animation: shake 0.4s ease;
        }

        /* success / sent state */
        .rp-success-ico {
          width: 72px; height: 72px; border-radius: 20px;
          background: rgba(46,94,30,0.08);
          display: flex; align-items: center; justify-content: center;
          margin: 0 auto 20px;
        }
        .rp-success-title { font-size: 18px; font-weight: 800; color: #1d3528; text-align:center; margin-bottom: 8px; }
        .rp-success-sub   { font-size: 12px; color: #888; text-align:center; line-height: 1.7; margin-bottom: 24px; }

        @keyframes zoomIn  { from{transform:scale(1.08);opacity:.7} to{transform:scale(1);opacity:1} }
        @keyframes slideUp { from{opacity:0;transform:translateY(32px)} to{opacity:1;transform:translateY(0)} }
        @keyframes logoPop { from{opacity:0;transform:scale(.8)} to{opacity:1;transform:scale(1)} }
        @keyframes fadeIn  { from{opacity:0} to{opacity:1} }
        @keyframes floatA  { 0%,100%{transform:translateY(0) scale(1)} 50%{transform:translateY(-18px) scale(1.04)} }
        @keyframes floatB  { 0%,100%{transform:translateY(0) scale(1)} 50%{transform:translateY(14px) scale(.97)} }
        @keyframes shake   { 0%,100%{transform:translateX(0)} 20%{transform:translateX(-6px)} 40%{transform:translateX(6px)} 60%{transform:translateX(-4px)} 80%{transform:translateX(4px)} }
        @keyframes spin    { to{transform:rotate(360deg)} }
        .spin { animation:spin 1s linear infinite; }

        /* ── MOBILE ── */
        @media (max-width: 768px) {
          .rp-root { flex-direction: column; min-height: 100vh; }

          /* form sube arriba */
          .rp-left {
            width: 100%; min-height: 0; order: 1;
            padding: 44px 28px 32px;
          }

          /* franja de imagen abajo */
          .rp-right {
            width: 100%; order: 2;
            height: 260px; min-height: 0;
            flex-shrink: 0;
          }

          /* gradiente blanco→transparente para fusionar con el formulario */
          .rp-right::before {
            content: '';
            position: absolute; top: 0; left: 0; right: 0;
            height: 72px;
            background: linear-gradient(to bottom, #ffffff 0%, transparent 100%);
            z-index: 2; pointer-events: none;
          }

          /* tinte oscuro de profundidad */
          .rp-right::after {
            content: '';
            position: absolute; inset: 0;
            background: rgba(13,31,22,0.22);
            z-index: 1; pointer-events: none;
          }

          .rp-right img.bg { object-position: top center; }
          .rp-box { max-width: 100%; }
          .rp-logo-img { width: 200px; }
        }

        @media (max-width: 420px) {
          .rp-left  { padding: 36px 20px 28px; }
          .rp-right { height: 220px; }
        }
      `}</style>

      <div className="rp-root">

        {/* ── IZQUIERDO: formulario ── */}
        <div className="rp-left">
          <div className="circle c1"/><div className="circle c2"/>
          <div className="circle c3"/><div className="circle c4"/>
          <div className="circle c5"/><div className="circle c6"/>
          <div className="circle c7"/><div className="circle c8"/>

          <div className="rp-box">
            <img src="/logo.png" alt="MINIMU" className="rp-logo-img" />

            {/* ── ÉXITO ── */}
            {success && (
              <>
                <div className="rp-divider"><span>CONTRASEÑA ACTUALIZADA</span></div>
                <div className="rp-success-ico">
                  <CheckCircle size={36} color="#2E5E1E" />
                </div>
                <div className="rp-success-title">¡Listo!</div>
                <div className="rp-success-sub">
                  Tu contraseña fue actualizada correctamente.<br/>
                  Redirigiendo al login en unos segundos...
                </div>
                <button className="rp-back" onClick={() => router.push('/login')}>
                  → Ir al login ahora
                </button>
              </>
            )}

            {/* ── CORREO ENVIADO ── */}
            {!success && sent && !token && (
              <>
                <div className="rp-divider"><span>CORREO ENVIADO</span></div>
                <div className="rp-success-ico">
                  <Mail size={36} color="#2E5E1E" />
                </div>
                <div className="rp-success-title">Revisa tu bandeja</div>
                <div className="rp-success-sub">
                  Si el correo está registrado, recibirás un enlace para restablecer tu contraseña.<br/>
                  Recuerda revisar la carpeta de spam.
                </div>
                <button className="rp-back" onClick={() => router.push('/login')}>
                  ← Volver al inicio de sesión
                </button>
              </>
            )}

            {/* ── SOLICITAR RESET ── */}
            {!success && !sent && !token && (
              <>
                <div className="rp-divider"><span>RESTABLECER CONTRASEÑA</span></div>
                <div className="rp-form-inner">
                  <form onSubmit={handleRequest}>
                    <div className="rp-input-row">
                      <svg className="rp-input-icon" width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8">
                        <rect x="2" y="4" width="20" height="16" rx="2"/><path d="M2 7l10 7 10-7"/>
                      </svg>
                      <input
                        type="email" placeholder="Correo electrónico"
                        value={email} onChange={e => setEmail(e.target.value)} required
                      />
                    </div>
                    {error && <div key={error} className="rp-error">{error}</div>}
                    <button type="submit" disabled={loading} className="rp-btn">
                      <div className="rp-btn-icon">
                        {loading
                          ? <Loader2 size={18} color="white" className="spin" />
                          : <Mail size={16} color="white" />}
                      </div>
                      {loading ? 'ENVIANDO...' : 'ENVIAR ENLACE'}
                    </button>
                    <button type="button" className="rp-back" onClick={() => router.push('/login')}>
                      ← Volver al inicio de sesión
                    </button>
                  </form>
                </div>
              </>
            )}

            {/* ── NUEVA CONTRASEÑA ── */}
            {!success && token && (
              <>
                <div className="rp-divider"><span>CREAR NUEVA CONTRASEÑA</span></div>
                <div className="rp-form-inner">
                  <form onSubmit={handleConfirm}>
                    <div className="rp-input-row">
                      <svg className="rp-input-icon" width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8">
                        <rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>
                      </svg>
                      <input
                        type={showPass ? 'text' : 'password'}
                        placeholder="Nueva contraseña"
                        value={password} onChange={e => setPassword(e.target.value)} required
                      />
                      <button type="button" className="rp-eye-btn" onClick={() => setShowPass(!showPass)}>
                        {showPass
                          ? <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"/><line x1="1" y1="1" x2="23" y2="23"/></svg>
                          : <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                        }
                      </button>
                    </div>
                    <div className="rp-input-row">
                      <svg className="rp-input-icon" width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8">
                        <rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>
                      </svg>
                      <input
                        type={showPass2 ? 'text' : 'password'}
                        placeholder="Confirmar contraseña"
                        value={password2} onChange={e => setPassword2(e.target.value)} required
                      />
                      <button type="button" className="rp-eye-btn" onClick={() => setShowPass2(!showPass2)}>
                        {showPass2
                          ? <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"/><line x1="1" y1="1" x2="23" y2="23"/></svg>
                          : <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                        }
                      </button>
                    </div>
                    {error && <div key={error} className="rp-error">{error}</div>}
                    <button type="submit" disabled={loading} className="rp-btn">
                      <div className="rp-btn-icon">
                        {loading
                          ? <Loader2 size={18} color="white" className="spin" />
                          : <KeyRound size={16} color="white" />}
                      </div>
                      {loading ? 'GUARDANDO...' : 'CAMBIAR CONTRASEÑA'}
                    </button>
                    <button type="button" className="rp-back" onClick={() => router.push('/login')}>
                      ← Volver al inicio de sesión
                    </button>
                  </form>
                </div>
              </>
            )}
          </div>
        </div>

        {/* ── DERECHO: imagen ── */}
        <div className="rp-right">
          <img className="bg" src="/contraseña.png" alt="MINIMU" />
        </div>

      </div>
    </>
  )
}

export default function ResetPasswordPage() {
  return (
    <Suspense>
      <ResetPasswordContent />
    </Suspense>
  )
}