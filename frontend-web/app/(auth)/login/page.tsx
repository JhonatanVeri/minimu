'use client'
/**
 * Archivo:      app/(auth)/login/page.tsx
 * Descripción:  Inicio de sesión con 2FA por correo (email/contraseña → OTP → JWT).
 *               Muestra errores traducidos por código del backend, intentos
 *               restantes y el aviso del bloqueo temporal (5 intentos → 15 min).
 *               La lógica de autenticación no cambió; solo la presentación.
 * Dependencias: next-intl, auth.store, auth.service, components/auth/*
 */

import { useState } from 'react'
import Link from 'next/link'
import { useRouter } from 'next/navigation'
import { useTranslations } from 'next-intl'
import { LayoutGrid, Lock, Mail, ShieldCheck, Users } from 'lucide-react'
import { useAuthStore } from '@/stores/auth.store'
import { authService } from '@/lib/api/auth.service'
import { apiClient } from '@/lib/api/client'
import { authErrorInfo, type AuthErrorInfo } from '@/lib/auth/errors'
import { formatMmSs, isValidEmail } from '@/lib/auth/validators'
import { useCountdown } from '@/lib/hooks/use-countdown'
import { AuthShell } from '@/components/auth/auth-shell'
import { AuthField } from '@/components/auth/auth-field'
import { OtpInput } from '@/components/auth/otp-input'
import { AuthLogo, FormError, LockoutNotice, SubmitButton } from '@/components/auth/auth-bits'
import { Button } from '@/components/ui/button'
import { toast } from 'sonner'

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

interface LoginResult {
  access: string
  refresh: string
  user: { id: string; name: string; email: string; role: string; language?: 'es' | 'en' | 'fr' | 'pt'; theme?: 'light' | 'dark' | 'system' }
}

const ROLE_ROUTES: Record<string, string> = {
  SUPERADMIN: '/sa-dashboard',
  RECTOR: '/r-dashboard',
  ADMIN: '/r-dashboard',
  DIRECTOR: '/r-dashboard',
  TEACHER: '/d-dashboard',
  STUDENT: '/e-dashboard',
  PARENT: '/p-dashboard',
}

export default function LoginPage() {
  const t = useTranslations('auth')
  const router = useRouter()
  const { setAuth, setInstitution } = useAuthStore()

  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [touched, setTouched] = useState({ email: false, password: false })
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<AuthErrorInfo | null>(null)

  const [requires2fa, set2fa] = useState(false)
  const [userId, setUserId] = useState('')
  const [emailHint, setEmailHint] = useState('')
  const [code, setCode] = useState('')
  const [otpAttempt, setOtpAttempt] = useState(0)
  const otp = useCountdown(0)
  const lock = useCountdown(0)

  const emailError = !email.trim()
    ? t('errors.emailRequired')
    : !isValidEmail(email)
      ? t('errors.emailInvalid')
      : undefined
  const passwordError = !password ? t('errors.passwordRequired') : undefined

  const showError = (err: unknown, fallback = 'generic') => {
    const info = authErrorInfo(err, fallback)
    setError(info)
    if (info.locked) lock.reset(info.retryAfter ?? 0)
  }

  const finishLogin = async (data: LoginResult) => {
    setAuth(data.user, data.access, data.refresh)

    try {
      if (data.user.role === 'SUPERADMIN') {
        const { data: insts } = await apiClient.get('/institutions/')
        const list = Array.isArray(insts) ? insts : (insts as { value: unknown[] }).value ?? []
        if (list.length > 0) setInstitution(list[0] as Institution)
      } else if (data.user.role === 'PARENT') {
        try {
          const res = await apiClient.get('/students/my-children/')
          const list = Array.isArray(res.data)
            ? res.data
            : (res.data as { value: { institution_id: string }[] }).value ?? []
          const first = (list as { institution_id?: string }[])[0]
          if (first?.institution_id) {
            const { data: inst } = await apiClient.get(`/institutions/${first.institution_id}/`)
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
        const myEntry = list.find((s) => s.user === data.user.id) ?? list[0]
        if (myEntry?.institution) {
          const { data: inst } = await apiClient.get(`/institutions/${myEntry.institution}/`)
          setInstitution(inst as Institution)
        }
      }
    } catch {
      /* ok */
    }

    router.push(ROLE_ROUTES[data.user.role] ?? '/r-dashboard')
  }

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault()
    setTouched({ email: true, password: true })
    if (emailError || passwordError) return
    setLoading(true)
    setError(null)
    try {
      const data = await authService.login(email.trim(), password)
      if (data.requires_2fa) {
        setUserId(data.user_id)
        setEmailHint(data.email_hint ?? '')
        otp.reset(data.retry_after ?? 600)
        set2fa(true)
        return
      }
      await finishLogin(data)
    } catch (err) {
      showError(err)
    } finally {
      setLoading(false)
    }
  }

  const verify = async (value: string) => {
    if (loading || value.length < 6) return
    setLoading(true)
    setError(null)
    try {
      const data = await authService.verify2fa(userId, value)
      await finishLogin(data)
    } catch (err) {
      showError(err, 'invalidOtp')
      setCode('')
      setOtpAttempt((n) => n + 1) // remonta las casillas y devuelve el foco a la primera
    } finally {
      setLoading(false)
    }
  }

  const handleResend = async () => {
    setLoading(true)
    setError(null)
    try {
      const data = await authService.login(email.trim(), password)
      if (data.requires_2fa) {
        otp.reset(data.retry_after ?? 600)
        setEmailHint(data.email_hint ?? '')
        setCode('')
        setOtpAttempt((n) => n + 1)
        toast.success(t('otp.resent'))
      }
    } catch (err) {
      showError(err, 'resendFailed')
    } finally {
      setLoading(false)
    }
  }

  const backToCredentials = () => {
    set2fa(false)
    setCode('')
    setError(null)
    otp.reset(0)
  }

  const errorText = error ? t(`errors.${error.key}`, error.values) : ''
  const lockedNow = !!error?.locked
  const lockTime = lock.remaining > 0 ? formatMmSs(lock.remaining) : null
  const submitBlocked = lockedNow && lock.remaining > 0

  return (
    <AuthShell image="/escritorio.png" imageAlt={t('imageAlt')} caption={t('login.caption')}>
      <AuthLogo alt={t('logoAlt')} tagline={t('tagline')} />

      {!requires2fa ? (
        <form onSubmit={handleLogin} noValidate className="flex flex-col gap-4">
          <div className="text-center">
            <h1 className="text-xl font-extrabold text-foreground">{t('login.heading')}</h1>
            <p className="mt-1 text-sm text-muted-foreground">{t('login.subheading')}</p>
          </div>

          <AuthField
            label={t('fields.email')}
            icon={Mail}
            type="email"
            autoComplete="username"
            inputMode="email"
            placeholder={t('fields.emailPlaceholder')}
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            onBlur={() => setTouched((s) => ({ ...s, email: true }))}
            error={touched.email ? emailError : undefined}
          />
          <AuthField
            label={t('fields.password')}
            icon={Lock}
            type="password"
            autoComplete="current-password"
            placeholder={t('fields.passwordPlaceholder')}
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            onBlur={() => setTouched((s) => ({ ...s, password: true }))}
            error={touched.password ? passwordError : undefined}
            showLabel={t('fields.showPassword')}
            hideLabel={t('fields.hidePassword')}
          />

          <div className="-mt-1 text-right">
            <Link
              href="/reset-password"
              className="rounded-sm text-sm font-semibold text-primary underline-offset-4 hover:underline focus-visible:ring-2 focus-visible:ring-ring"
            >
              {t('login.forgot')}
            </Link>
          </div>

          {lockedNow ? (
            <LockoutNotice title={t('errors.lockedTitle')}>
              {lockTime ? t('errors.lockedUntil', { time: lockTime }) : errorText}
            </LockoutNotice>
          ) : (
            <FormError>{errorText}</FormError>
          )}

          <SubmitButton loading={loading} loadingLabel={t('login.submitting')} disabled={submitBlocked}>
            {t('login.submit')}
          </SubmitButton>

          <ul className="mt-1 grid grid-cols-3 gap-2 text-center" aria-hidden>
            {[
              { icon: Users, label: t('login.featureMulti') },
              { icon: LayoutGrid, label: t('login.featureAcademic') },
              { icon: ShieldCheck, label: t('login.featureSecure') },
            ].map(({ icon: Icon, label }) => (
              <li key={label} className="glass-flat flex flex-col items-center gap-1.5 rounded-md px-1.5 py-3">
                <Icon className="size-4 text-primary" />
                <span className="text-[11px] leading-tight font-semibold text-muted-foreground">{label}</span>
              </li>
            ))}
          </ul>

          <p className="text-center text-sm text-muted-foreground">
            {t('login.newSchool')}{' '}
            <Link href="/registro" className="font-bold text-primary underline-offset-4 hover:underline">
              {t('login.register')}
            </Link>
          </p>
        </form>
      ) : (
        <form
          onSubmit={(e) => {
            e.preventDefault()
            void verify(code)
          }}
          className="flex flex-col gap-5"
        >
          <div className="text-center">
            <span className="mx-auto mb-3 flex size-14 items-center justify-center rounded-lg bg-primary/10 text-primary">
              <Mail className="size-7" aria-hidden />
            </span>
            <h1 className="text-xl font-extrabold text-foreground">{t('otp.heading')}</h1>
            <p className="mt-2 text-sm text-muted-foreground">
              {t('otp.hint')} <strong className="text-foreground">{emailHint || t('otp.yourEmail')}</strong>
            </p>
          </div>

          <OtpInput
            key={otpAttempt}
            value={code}
            onChange={setCode}
            onComplete={(v) => void verify(v)}
            disabled={loading}
            invalid={!!error && !lockedNow}
            autoFocus
            getLabel={(i) => t('otp.boxLabel', { n: i + 1, total: 6 })}
          />
          <p className="-mt-2 text-center text-xs text-muted-foreground">{t('otp.paste')}</p>

          {otp.remaining > 0 ? (
            <div className="flex flex-col items-center gap-1.5" role="timer" aria-live="off">
              <span
                className={
                  otp.remaining < 60
                    ? 'text-sm font-bold text-destructive'
                    : 'text-sm font-semibold text-muted-foreground'
                }
              >
                {otp.remaining < 60 ? t('otp.expiring') : t('otp.remaining')} · {formatMmSs(otp.remaining)}
              </span>
              <div className="h-1.5 w-40 overflow-hidden rounded-full bg-foreground/10" aria-hidden>
                <div
                  className={otp.remaining < 60 ? 'h-full bg-destructive' : 'h-full bg-primary'}
                  style={{ width: `${Math.min(100, (otp.remaining / 600) * 100)}%`, transition: 'width 1s linear' }}
                />
              </div>
            </div>
          ) : (
            <p className="text-center text-sm font-semibold text-warning">{t('otp.expired')}</p>
          )}

          {lockedNow ? (
            <LockoutNotice title={t('errors.lockedTitle')}>{errorText}</LockoutNotice>
          ) : (
            <FormError>{errorText}</FormError>
          )}

          <SubmitButton
            loading={loading}
            loadingLabel={t('otp.verifying')}
            disabled={code.length < 6}
          >
            {t('otp.verify')}
          </SubmitButton>

          <Button
            type="button"
            variant="glass"
            size="lg"
            className="w-full"
            onClick={handleResend}
            disabled={loading || otp.remaining > 0}
          >
            {loading
              ? t('otp.resending')
              : otp.remaining > 0
                ? t('otp.resendIn', { time: formatMmSs(otp.remaining) })
                : t('otp.resend')}
          </Button>

          <button
            type="button"
            onClick={backToCredentials}
            className="rounded-sm text-center text-sm font-semibold text-muted-foreground underline-offset-4 hover:text-foreground hover:underline focus-visible:ring-2 focus-visible:ring-ring"
          >
            ← {t('backToLogin')}
          </button>
        </form>
      )}
    </AuthShell>
  )
}
