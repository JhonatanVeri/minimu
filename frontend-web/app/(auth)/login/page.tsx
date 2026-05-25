'use client'
/**
 * Archivo:      app/(auth)/login/page.tsx
 * Descripción:  Página de inicio de sesión. Maneja el flujo completo de
 *               autenticación JWT con soporte de doble factor (2FA): el primer
 *               intento puede retornar { requires_2fa: true } activando el paso
 *               OTP; tras verificación redirige al dashboard del rol del usuario.
 *               Incluye un temporizador regresivo para reenvío del código OTP.
 * Autor:        Jhonatan Felipe Vera Rico
 * Creado:       2026-05-25
 * Modificado:   2026-05-25
 * Dependencias: React, next/navigation, auth.store, auth.service, apiClient,
 *               lucide-react
 */

import { useState, useEffect } from 'react'
import { useRouter } from 'next/navigation'
import { useAuthStore } from '@/stores/auth.store'
import { authService } from '@/lib/api/auth.service'
import { Loader2 } from 'lucide-react'
import { apiClient } from '@/lib/api/client'

interface Institution {
  id: string
  name: string
  logo_url: string | null
  primary_color: string
  secondary_color: string
  grading_min: number
  grading_max: number
  period_mode: string
  status: string
}

function OtpTimer({
  initialSeconds,
  onExpire,
}: {
  initialSeconds: number
  onExpire: () => void
}) {
  const [seconds, setSeconds] = useState(initialSeconds)

  useEffect(() => {
    setSeconds(initialSeconds)
  }, [initialSeconds])

  useEffect(() => {
    if (seconds <= 0) {
      onExpire()
      return
    }
    const t = setTimeout(() => setSeconds(s => s - 1), 1000)
    return () => clearTimeout(t)
  }, [seconds, onExpire])

  if (seconds <= 0) return null

  const m = Math.floor(seconds / 60).toString().padStart(2, '0')
  const s = (seconds % 60).toString().padStart(2, '0')
  const pct = (seconds / 600) * 100
  const r = 28
  const circ = 2 * Math.PI * r
  const dash = (pct / 100) * circ
  const color = seconds < 60 ? '#ef4444' : seconds < 180 ? '#f59e0b' : '#2E5E1E'

  return (
    <div
      style={{
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        gap: 8,
        margin: '4px 0 20px',
      }}
    >
      <svg width="80" height="80" viewBox="0 0 80 80">
        <circle cx="40" cy="40" r={r} fill="none" stroke="#e5e7eb" strokeWidth="5" />
        <circle
          cx="40"
          cy="40"
          r={r}
          fill="none"
          stroke={color}
          strokeWidth="5"
          strokeLinecap="round"
          strokeDasharray={`${dash} ${circ}`}
          transform="rotate(-90 40 40)"
          style={{ transition: 'stroke-dasharray 1s linear, stroke 0.5s' }}
        />
        <text
          x="40"
          y="45"
          textAnchor="middle"
          style={{
            fontSize: 15,
            fontWeight: 800,
            fontFamily: 'Poppins, sans-serif',
            fill: color,
          }}
        >
          {m}:{s}
        </text>
      </svg>
      <div
        style={{
          fontSize: 11,
          color,
          fontFamily: 'Poppins, sans-serif',
          fontWeight: 600,
        }}
      >
        {seconds < 60 ? '¡Código por expirar!' : 'Tiempo restante'}
      </div>
    </div>
  )
}

export default function LoginPage() {
  const router = useRouter()
  const { setAuth, setInstitution } = useAuthStore()

  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [showPassword, setShow] = useState(false)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')
  const [requires2fa, set2fa] = useState(false)
  const [userId, setUserId] = useState('')
  const [emailHint, setEmailHint] = useState('')
  const [code, setCode] = useState('')
  const [retryAfter, setRetryAfter] = useState(0)

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault()
    setLoading(true)
    setError('')

    try {
      const data = await authService.login(email, password)

      if (data.requires_2fa) {
        setUserId(data.user_id)
        setEmailHint(data.email_hint ?? '')
        setRetryAfter(data.retry_after ?? 600)
        set2fa(true)
        return
      }

      await finishLogin(data)
    } catch (err: unknown) {
      const e = err as { response?: { data?: { error?: string } } }
      setError(e.response?.data?.error || 'Credenciales incorrectas')
    } finally {
      setLoading(false)
    }
  }

  const handle2fa = async (e: React.FormEvent) => {
    e.preventDefault()
    setLoading(true)
    setError('')

    try {
      const data = await authService.verify2fa(userId, code)
      await finishLogin(data)
    } catch (err: unknown) {
      const e = err as { response?: { data?: { error?: string } } }
      setError(e.response?.data?.error || 'Código inválido')
    } finally {
      setLoading(false)
    }
  }

  const handleResend = async () => {
    setLoading(true)
    setError('')

    try {
      const data = await authService.login(email, password)
      if (data.requires_2fa) {
        setRetryAfter(data.retry_after ?? 600)
        setEmailHint(data.email_hint ?? '')
      }
    } catch (err: unknown) {
      const e = err as { response?: { data?: { error?: string } } }
      setError(e.response?.data?.error || 'Error al reenviar')
    } finally {
      setLoading(false)
    }
  }

  const finishLogin = async (data: {
    access: string
    refresh: string
    user: { id: string; name: string; email: string; role: string }
  }) => {
    setAuth(data.user, data.access, data.refresh)

    try {
      if (data.user.role === 'SUPERADMIN') {
        const { data: insts } = await apiClient.get('/institutions/')
        const list = Array.isArray(insts)
          ? insts
          : (insts as { value: unknown[] }).value ?? []

        if (list.length > 0) {
          setInstitution(list[0] as Institution)
        }
      } else if (data.user.role === 'PARENT') {
        try {
          const res = await apiClient.get('/students/my-children/')
          const list = Array.isArray(res.data)
            ? res.data
            : (res.data as { value: { institution_id: string }[] }).value ?? []

          const first = (list as { institution_id?: string }[])[0]

          if (first?.institution_id) {
            const { data: inst } = await apiClient.get(
              `/institutions/${first.institution_id}/`
            )
            setInstitution(inst as Institution)
          }
        } catch {
          /* sin hijos vinculados aún */
        }
      } else {
        const { data: staffData } = await apiClient.get('/institutions/staff/')
        const list: { institution: string; user: string }[] = Array.isArray(staffData)
          ? staffData
          : (staffData as { value: { institution: string; user: string }[] }).value ?? []

        const myEntry = list.find(s => s.user === data.user.id) ?? list[0]

        if (myEntry?.institution) {
          const { data: inst } = await apiClient.get(
            `/institutions/${myEntry.institution}/`
          )
          setInstitution(inst as Institution)
        }
      }
    } catch {
      /* ok */
    }

    const roleRoutes: Record<string, string> = {
      SUPERADMIN: '/sa-dashboard',
      RECTOR: '/r-dashboard',
      ADMIN: '/r-dashboard',
      DIRECTOR: '/r-dashboard',
      TEACHER: '/d-dashboard',
      STUDENT: '/e-dashboard',
      PARENT: '/p-dashboard',
    }

    router.push(roleRoutes[data.user.role] ?? '/r-dashboard')
  }

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap');
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
        .login-root { font-family:'Poppins',sans-serif; min-height:100vh; width:100%; display:flex; background:#fff; overflow:hidden; }
        .left-panel { width:50%; min-height:100vh; position:relative; overflow:hidden; }
        .left-panel img.bg { position:absolute; inset:0; width:100%; height:100%; object-fit:cover; object-position:center; animation:zoomIn 1.2s ease-out forwards; }
        .right-panel { width:50%; min-height:100%; display:flex; flex-direction:column; align-items:center; justify-content:center; background:#ffffff; padding:48px 56px; position:relative; overflow:hidden; }
        .circle { position:absolute; border-radius:50%; pointer-events:none; }
        .c1 { width:220px; height:220px; top:-70px; right:-70px; background:rgba(46,94,30,0.18); animation:floatA 7s ease-in-out infinite; }
        .c2 { width:150px; height:150px; bottom:-50px; left:-50px; background:rgba(201,168,76,0.2); animation:floatB 9s ease-in-out infinite; }
        .c3 { width:80px; height:80px; top:18%; left:6%; background:rgba(46,94,30,0.13); animation:floatA 6s ease-in-out infinite 1s; }
        .c4 { width:55px; height:55px; bottom:22%; right:8%; background:rgba(201,168,76,0.18); animation:floatB 8s ease-in-out infinite 0.5s; }
        .c5 { width:35px; height:35px; top:42%; right:14%; background:rgba(46,94,30,0.15); animation:floatA 5s ease-in-out infinite 2s; }
        .c6 { width:28px; height:28px; top:70%; left:18%; background:rgba(201,168,76,0.22); animation:floatB 7s ease-in-out infinite 1.5s; }
        .c7 { width:18px; height:18px; top:12%; right:30%; background:rgba(46,94,30,0.2); animation:floatA 4s ease-in-out infinite 0.8s; }
        .c8 { width:14px; height:14px; bottom:35%; left:10%; background:rgba(201,168,76,0.25); animation:floatB 6s ease-in-out infinite 2.2s; }
        .form-box { width:100%; max-width:380px; display:flex; flex-direction:column; align-items:center; position:relative; z-index:1; animation:slideUp 0.7s cubic-bezier(.22,.68,0,1.2) forwards; opacity:0; }
        .logo-img { width:270px; object-fit:contain; margin-bottom:6px; animation:logoPop 0.8s cubic-bezier(.22,.68,0,1.3) 0.3s forwards; opacity:0; transform:scale(0.8); }
        .divider-text { display:flex; align-items:center; gap:12px; width:100%; margin-bottom:28px; animation:fadeIn 0.6s ease 0.6s forwards; opacity:0; }
        .divider-text::before, .divider-text::after { content:''; flex:1; height:1px; background:#e0e0e0; }
        .divider-text span { font-size:10px; color:#bbb; font-weight:600; white-space:nowrap; letter-spacing:1px; }
        .input-row { position:relative; width:100%; margin-bottom:22px; }
        .input-icon { position:absolute; left:0; top:50%; transform:translateY(-50%); color:#c5c5c5; transition:color 0.2s; }
        .input-row:focus-within .input-icon { color:#2E5E1E; }
        .input-row input { width:100%; border:none; border-bottom:1.5px solid #e4e4e4; outline:none; padding:10px 28px 10px 26px; font-size:13px; font-family:'Poppins',sans-serif; color:#444; background:transparent; transition:border-color 0.25s; }
        .input-row input::placeholder { color:#ccc; }
        .input-row input:focus { border-bottom-color:#2E5E1E; }
        .eye-btn { position:absolute; right:0; top:50%; transform:translateY(-50%); background:none; border:none; cursor:pointer; color:#c5c5c5; padding:0; display:flex; align-items:center; transition:color 0.2s; }
        .eye-btn:hover { color:#777; }
        .form-inner { width:100%; animation:fadeIn 0.5s ease 0.7s forwards; opacity:0; }
        .forgot-row { width:100%; display:flex; justify-content:flex-end; margin-bottom:20px; }
        .forgot-btn { font-size:12px; color:#2E5E1E; font-weight:600; background:none; border:none; cursor:pointer; font-family:'Poppins',sans-serif; transition:opacity 0.2s; }
        .forgot-btn:hover { opacity:0.7; text-decoration:underline; }
        .btn-entrar { width:100%; height:52px; border-radius:30px; border:none; cursor:pointer; font-family:'Poppins',sans-serif; font-weight:700; font-size:13px; letter-spacing:2.5px; color:white; display:flex; align-items:center; justify-content:center; position:relative; background:linear-gradient(90deg,#2E5E1E 0%,#3d7a25 100%); transition:opacity 0.2s,transform 0.2s,box-shadow 0.2s; margin-bottom:20px; box-shadow:0 6px 22px rgba(46,94,30,0.32); }
        .btn-entrar:hover:not(:disabled) { opacity:0.92; transform:translateY(-2px); box-shadow:0 10px 28px rgba(46,94,30,0.38); }
        .btn-entrar:active:not(:disabled) { transform:translateY(0px); }
        .btn-entrar:disabled { opacity:0.6; cursor:not-allowed; }
        .btn-icon { position:absolute; left:5px; width:42px; height:42px; border-radius:50%; background:rgba(255,255,255,0.2); display:flex; align-items:center; justify-content:center; transition:transform 0.3s; }
        .btn-entrar:hover:not(:disabled) .btn-icon { transform:translateX(3px); }
        .features { display:flex; gap:12px; width:100%; margin-top:4px; animation:fadeIn 0.5s ease 0.9s forwards; opacity:0; }
        .feature-item { flex:1; display:flex; flex-direction:column; align-items:center; gap:6px; padding:14px 8px; border-radius:14px; background:white; border:1px solid #efefef; box-shadow:0 2px 8px rgba(0,0,0,0.04); transition:transform 0.25s,box-shadow 0.25s; cursor:default; }
        .feature-item:hover { transform:translateY(-3px); box-shadow:0 6px 18px rgba(46,94,30,0.1); }
        .feature-icon { width:36px; height:36px; border-radius:10px; background:rgba(46,94,30,0.09); display:flex; align-items:center; justify-content:center; }
        .feature-label { font-size:10.5px; color:#999; text-align:center; font-weight:500; line-height:1.4; }
        .error-box { width:100%; background:#fef2f2; border:1px solid #fecaca; color:#ef4444; font-size:12px; padding:10px 14px; border-radius:10px; margin-bottom:14px; font-family:'Poppins',sans-serif; animation:shake 0.4s ease; }
        .back-link { font-size:12px; color:#aaa; background:none; border:none; cursor:pointer; font-family:'Poppins',sans-serif; text-align:center; display:block; width:100%; margin-top:4px; transition:color 0.2s; }
        .back-link:hover { color:#2E5E1E; }
        .code-input { width:100%; border:none; border-bottom:1.5px solid #e0e0e0; outline:none; padding:12px 0; font-size:30px; font-family:'Poppins',sans-serif; font-weight:700; letter-spacing:0.5em; text-align:center; color:#333; background:transparent; margin-bottom:28px; transition:border-color 0.2s; }
        .code-input:focus { border-bottom-color:#2E5E1E; }
        .otp-hint { text-align:center; font-size:12px; color:#888; font-family:'Poppins',sans-serif; line-height:1.6; margin-bottom:20px; }
        .otp-hint strong { color:#2E5E1E; }
        .otp-envelope { width:64px; height:64px; border-radius:18px; background:rgba(46,94,30,0.08); display:flex; align-items:center; justify-content:center; margin:0 auto 16px; }
        @keyframes zoomIn { from{transform:scale(1.08);opacity:0.7} to{transform:scale(1);opacity:1} }
        @keyframes slideUp { from{opacity:0;transform:translateY(32px)} to{opacity:1;transform:translateY(0)} }
        @keyframes logoPop { from{opacity:0;transform:scale(0.8)} to{opacity:1;transform:scale(1)} }
        @keyframes fadeIn { from{opacity:0} to{opacity:1} }
        @keyframes floatA { 0%,100%{transform:translateY(0px) scale(1)} 50%{transform:translateY(-18px) scale(1.04)} }
        @keyframes floatB { 0%,100%{transform:translateY(0px) scale(1)} 50%{transform:translateY(14px) scale(0.97)} }
        @keyframes shake { 0%,100%{transform:translateX(0)} 20%{transform:translateX(-6px)} 40%{transform:translateX(6px)} 60%{transform:translateX(-4px)} 80%{transform:translateX(4px)} }
        @keyframes spin { to{transform:rotate(360deg)} }
        .spin { animation:spin 1s linear infinite; }

        /* ── MOBILE ── */
        @media (max-width: 768px) {
          .login-root { flex-direction:column; min-height:100vh; background:#fff; }

          /* form goes on top */
          .right-panel {
            width:100%; min-height:0; order:1;
            padding:44px 28px 32px;
          }

          /* image strip at the bottom */
          .left-panel {
            width:100%; order:2;
            height:260px; min-height:0;
            position:relative; overflow:hidden;
            flex-shrink:0;
          }

          /* white-to-transparent fade so the strip blends into the form */
          .left-panel::before {
            content:'';
            position:absolute; top:0; left:0; right:0;
            height:72px;
            background:linear-gradient(to bottom, #ffffff 0%, transparent 100%);
            z-index:2; pointer-events:none;
          }

          /* subtle dark tint for depth */
          .left-panel::after {
            content:'';
            position:absolute; inset:0;
            background:rgba(13,31,22,0.22);
            z-index:1; pointer-events:none;
          }

          .left-panel img.bg {
            object-position:top center;
            animation:zoomIn 1.4s ease-out forwards;
          }

          /* tighten the form on small screens */
          .form-box { max-width:100%; }
          .logo-img { width:200px; }
          .features { gap:8px; }
          .feature-item { padding:11px 6px; }
        }

        @media (max-width: 420px) {
          .right-panel { padding:36px 20px 28px; }
          .left-panel { height:220px; }
        }
      `}</style>

      <div className="login-root">
        <div className="left-panel">
          <img className="bg" src="/escritorio.png" alt="MINIMU" />
        </div>

        <div className="right-panel">
          <div className="circle c1" /><div className="circle c2" />
          <div className="circle c3" /><div className="circle c4" />
          <div className="circle c5" /><div className="circle c6" />
          <div className="circle c7" /><div className="circle c8" />

          <div className="form-box">
            {!requires2fa && (
              <>
                <img src="/logo.png" alt="MINIMU" className="logo-img" />
                <div className="divider-text">
                  <span>PLATAFORMA ACADÉMICA INSTITUCIONAL</span>
                </div>

                <div className="form-inner">
                  <form onSubmit={handleLogin}>
                    <div className="input-row">
                      <svg
                        className="input-icon"
                        width="15"
                        height="15"
                        viewBox="0 0 24 24"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth="1.8"
                      >
                        <rect x="2" y="4" width="20" height="16" rx="2" />
                        <path d="M2 7l10 7 10-7" />
                      </svg>
                      <input
                        type="email"
                        placeholder="Correo electrónico"
                        value={email}
                        onChange={e => setEmail(e.target.value)}
                        required
                      />
                    </div>

                    <div className="input-row">
                      <svg
                        className="input-icon"
                        width="15"
                        height="15"
                        viewBox="0 0 24 24"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth="1.8"
                      >
                        <rect x="5" y="11" width="14" height="10" rx="2" />
                        <path d="M8 11V7a4 4 0 0 1 8 0v4" />
                      </svg>
                      <input
                        type={showPassword ? 'text' : 'password'}
                        placeholder="Contraseña"
                        value={password}
                        onChange={e => setPassword(e.target.value)}
                        required
                      />
                      <button
                        type="button"
                        className="eye-btn"
                        onClick={() => setShow(!showPassword)}
                      >
                        {showPassword ? (
                          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                            <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24" />
                            <line x1="1" y1="1" x2="23" y2="23" />
                          </svg>
                        ) : (
                          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                            <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" />
                            <circle cx="12" cy="12" r="3" />
                          </svg>
                        )}
                      </button>
                    </div>

                    <div className="forgot-row">
                      <button
                        type="button"
                        className="forgot-btn"
                        onClick={() => router.push('/reset-password')}
                      >
                        ¿Olvidaste tu contraseña?
                      </button>
                    </div>

                    {error && <div key={error} className="error-box">{error}</div>}

                    <button type="submit" disabled={loading} className="btn-entrar">
                      <div className="btn-icon">
                        {loading ? (
                          <Loader2 size={18} color="white" className="spin" />
                        ) : (
                          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth="2.5" strokeLinecap="round">
                            <path d="M5 12h14M13 6l6 6-6 6" />
                          </svg>
                        )}
                      </div>
                      {loading ? 'INGRESANDO...' : 'INGRESAR'}
                    </button>
                  </form>
                </div>

                <div className="features">
                  <div className="feature-item">
                    <div className="feature-icon">
                      <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#2E5E1E" strokeWidth="2">
                        <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" />
                        <circle cx="9" cy="7" r="4" />
                        <path d="M23 21v-2a4 4 0 0 0-3-3.87" />
                        <path d="M16 3.13a4 4 0 0 1 0 7.75" />
                      </svg>
                    </div>
                    <span className="feature-label">Multi-<br />institución</span>
                  </div>

                  <div className="feature-item">
                    <div className="feature-icon">
                      <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#2E5E1E" strokeWidth="2">
                        <rect x="3" y="3" width="18" height="18" rx="2" />
                        <path d="M3 9h18M9 21V9" />
                      </svg>
                    </div>
                    <span className="feature-label">Gestión<br />académica</span>
                  </div>

                  <div className="feature-item">
                    <div className="feature-icon">
                      <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#2E5E1E" strokeWidth="2">
                        <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />
                      </svg>
                    </div>
                    <span className="feature-label">Acceso<br />seguro</span>
                  </div>
                </div>
              </>
            )}

            {requires2fa && (
              <>
                <img src="/logo.png" alt="MINIMU" className="logo-img" />
                <div className="divider-text"><span>VERIFICACIÓN EN DOS PASOS</span></div>

                <div className="otp-envelope">
                  <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="#2E5E1E" strokeWidth="1.8">
                    <rect x="2" y="4" width="20" height="16" rx="2" />
                    <path d="M2 7l10 7 10-7" />
                  </svg>
                </div>

                <div className="otp-hint">
                  Enviamos un código de 6 dígitos a
                  <br />
                  <strong>{emailHint || 'tu correo'}</strong>
                  <br />
                  Ingrésalo antes de que expire.
                </div>

                <OtpTimer
                  initialSeconds={retryAfter}
                  onExpire={() => setRetryAfter(0)}
                />

                <div className="form-inner">
                  <form onSubmit={handle2fa}>
                    <input
                      className="code-input"
                      type="text"
                      inputMode="numeric"
                      placeholder="000000"
                      value={code}
                      onChange={e => setCode(e.target.value.replace(/\D/g, '').slice(0, 6))}
                      maxLength={6}
                      required
                      autoFocus
                    />

                    {error && <div key={error} className="error-box">{error}</div>}

                    <button
                      type="submit"
                      disabled={loading || code.length < 6}
                      className="btn-entrar"
                    >
                      <div className="btn-icon">
                        {loading ? (
                          <Loader2 size={18} color="white" className="spin" />
                        ) : (
                          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth="2.5" strokeLinecap="round">
                            <path d="M5 12h14M13 6l6 6-6 6" />
                          </svg>
                        )}
                      </div>
                      {loading ? 'VERIFICANDO...' : 'VERIFICAR'}
                    </button>

                    {retryAfter <= 0 && (
                      <button
                        type="button"
                        className="back-link"
                        style={{ color: '#2E5E1E', fontWeight: 600, marginTop: 8 }}
                        onClick={handleResend}
                        disabled={loading}
                      >
                        {loading ? 'Enviando...' : '↻ Reenviar código al correo'}
                      </button>
                    )}

                    <button
                      type="button"
                      className="back-link"
                      style={{ marginTop: 6 }}
                      onClick={() => {
                        set2fa(false)
                        setCode('')
                        setError('')
                        setRetryAfter(0)
                      }}
                    >
                      ← Volver al inicio de sesión
                    </button>
                  </form>
                </div>
              </>
            )}
          </div>
        </div>
      </div>
    </>
  )
}