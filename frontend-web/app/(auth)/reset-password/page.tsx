'use client'
/**
 * Archivo:      app/(auth)/reset-password/page.tsx
 * Descripción:  Recuperación de contraseña en tres estados: solicitar enlace,
 *               confirmación de envío y crear la nueva contraseña (con ?token=).
 *               Validación en línea, medidor de seguridad y errores traducidos.
 */

import { useEffect, useState, Suspense } from 'react'
import Link from 'next/link'
import { useSearchParams, useRouter } from 'next/navigation'
import { useTranslations } from 'next-intl'
import { CheckCircle2, Lock, Mail, MailCheck } from 'lucide-react'
import { apiClient } from '@/lib/api/client'
import { authErrorInfo } from '@/lib/auth/errors'
import { isValidEmail, passwordChecks, passwordStrength, PASSWORD_MIN } from '@/lib/auth/validators'
import { AuthShell } from '@/components/auth/auth-shell'
import { AuthField } from '@/components/auth/auth-field'
import { AuthLogo, FormError, RuleList, StrengthMeter, SubmitButton } from '@/components/auth/auth-bits'
import { Button } from '@/components/ui/button'

function ResetPasswordContent() {
  const t = useTranslations('auth')
  const searchParams = useSearchParams()
  const router = useRouter()
  const token = searchParams.get('token')

  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [password2, setPassword2] = useState('')
  const [touched, setTouched] = useState({ email: false, password: false, password2: false })
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')
  const [success, setSuccess] = useState(false)
  const [sent, setSent] = useState(false)

  // Tras el éxito, volver al login en 3 s (se cancela al desmontar).
  useEffect(() => {
    if (!success) return
    const id = setTimeout(() => router.push('/login'), 3000)
    return () => clearTimeout(id)
  }, [success, router])

  const emailError = !email.trim()
    ? t('errors.emailRequired')
    : !isValidEmail(email)
      ? t('errors.emailInvalid')
      : undefined

  const checks = passwordChecks(password)
  const match = password.length > 0 && password === password2
  const strength = passwordStrength(password)
  const passwordError = !checks.min ? t('errors.passwordMin') : undefined
  const password2Error = !match ? t('errors.passwordsMismatch') : undefined

  const handleRequest = async (e: React.FormEvent) => {
    e.preventDefault()
    setTouched((s) => ({ ...s, email: true }))
    if (emailError) return
    setLoading(true)
    setError('')
    try {
      await apiClient.post('/auth/password/reset/', { email: email.trim() })
      setSent(true)
    } catch (err) {
      const info = authErrorInfo(err, 'resetSend')
      setError(t(`errors.${info.key === 'invalidCredentials' ? 'resetSend' : info.key}`, info.values))
    } finally {
      setLoading(false)
    }
  }

  const handleConfirm = async (e: React.FormEvent) => {
    e.preventDefault()
    setTouched({ email: false, password: true, password2: true })
    if (passwordError || password2Error) return
    setLoading(true)
    setError('')
    try {
      await apiClient.post('/auth/password/confirm/', { token, password })
      setSuccess(true)
    } catch (err) {
      const info = authErrorInfo(err, 'resetInvalid')
      setError(t(`errors.${info.key === 'invalidCredentials' ? 'resetInvalid' : info.key}`, info.values))
    } finally {
      setLoading(false)
    }
  }

  return (
    <AuthShell
      image="/contraseña.png"
      imageAlt={t('imageAlt')}
      caption={t('reset.caption')}
      imageSide="right"
    >
      <AuthLogo alt={t('logoAlt')} tagline={t('tagline')} />

      {success ? (
        <div className="flex flex-col items-center gap-4 text-center" role="status">
          <span className="flex size-16 items-center justify-center rounded-lg bg-success/15 text-success">
            <CheckCircle2 className="size-9" aria-hidden />
          </span>
          <h1 className="text-xl font-extrabold">{t('reset.successHeading')}</h1>
          <p className="text-sm text-muted-foreground">{t('reset.successBody')}</p>
          <Button size="lg" className="w-full" onClick={() => router.push('/login')}>
            {t('reset.goLogin')}
          </Button>
        </div>
      ) : sent && !token ? (
        <div className="flex flex-col items-center gap-4 text-center" role="status">
          <span className="flex size-16 items-center justify-center rounded-lg bg-primary/10 text-primary">
            <MailCheck className="size-9" aria-hidden />
          </span>
          <h1 className="text-xl font-extrabold">{t('reset.sentHeading')}</h1>
          <p className="text-sm text-muted-foreground">{t('reset.sentBody')}</p>
          <Button variant="glass" size="lg" className="w-full" onClick={() => router.push('/login')}>
            ← {t('backToLogin')}
          </Button>
        </div>
      ) : !token ? (
        <form onSubmit={handleRequest} noValidate className="flex flex-col gap-4">
          <div className="text-center">
            <h1 className="text-xl font-extrabold">{t('reset.requestHeading')}</h1>
            <p className="mt-1 text-sm text-muted-foreground">{t('reset.requestIntro')}</p>
          </div>
          <AuthField
            label={t('fields.email')}
            icon={Mail}
            type="email"
            autoComplete="email"
            inputMode="email"
            placeholder={t('fields.emailPlaceholder')}
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            onBlur={() => setTouched((s) => ({ ...s, email: true }))}
            error={touched.email ? emailError : undefined}
          />
          <FormError>{error}</FormError>
          <SubmitButton loading={loading} loadingLabel={t('reset.sending')}>
            {t('reset.send')}
          </SubmitButton>
          <Link
            href="/login"
            className="rounded-sm text-center text-sm font-semibold text-muted-foreground underline-offset-4 hover:text-foreground hover:underline focus-visible:ring-2 focus-visible:ring-ring"
          >
            ← {t('backToLogin')}
          </Link>
        </form>
      ) : (
        <form onSubmit={handleConfirm} noValidate className="flex flex-col gap-4">
          <div className="text-center">
            <h1 className="text-xl font-extrabold">{t('reset.newHeading')}</h1>
            <p className="mt-1 text-sm text-muted-foreground">{t('reset.newIntro')}</p>
          </div>
          <AuthField
            label={t('reset.newPassword')}
            icon={Lock}
            type="password"
            autoComplete="new-password"
            minLength={PASSWORD_MIN}
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            onBlur={() => setTouched((s) => ({ ...s, password: true }))}
            error={touched.password ? passwordError : undefined}
            showLabel={t('fields.showPassword')}
            hideLabel={t('fields.hidePassword')}
          />
          <AuthField
            label={t('reset.confirmPassword')}
            icon={Lock}
            type="password"
            autoComplete="new-password"
            value={password2}
            onChange={(e) => setPassword2(e.target.value)}
            onBlur={() => setTouched((s) => ({ ...s, password2: true }))}
            error={touched.password2 ? password2Error : undefined}
            showLabel={t('fields.showPassword')}
            hideLabel={t('fields.hidePassword')}
          />
          <StrengthMeter
            score={strength}
            label={t('reset.strength')}
            text={t(`reset.strength${strength}`)}
          />
          <RuleList
            rules={[
              { ok: checks.min, label: t('reset.ruleMin') },
              { ok: checks.mix, label: t('reset.ruleMix') },
              { ok: match, label: t('reset.ruleMatch') },
            ]}
          />
          <FormError>{error}</FormError>
          <SubmitButton loading={loading} loadingLabel={t('reset.changing')}>
            {t('reset.change')}
          </SubmitButton>
          <Link
            href="/login"
            className="rounded-sm text-center text-sm font-semibold text-muted-foreground underline-offset-4 hover:text-foreground hover:underline focus-visible:ring-2 focus-visible:ring-ring"
          >
            ← {t('backToLogin')}
          </Link>
        </form>
      )}
    </AuthShell>
  )
}

export default function ResetPasswordPage() {
  return (
    <Suspense>
      <ResetPasswordContent />
    </Suspense>
  )
}
