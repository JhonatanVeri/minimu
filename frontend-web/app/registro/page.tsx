'use client'
/**
 * Archivo:      app/registro/page.tsx
 * Descripción:  Solicitud de onboarding de un colegio en 4 pasos (institución,
 *               rector, identidad visual y reglas académicas). Validación por
 *               paso con errores en línea; la lógica de envío no cambió.
 *               Si las APIs públicas de países/ciudades fallan, los campos
 *               pasan a texto libre para no bloquear la solicitud.
 */

import { useEffect, useRef, useState } from 'react'
import Link from 'next/link'
import { useTranslations } from 'next-intl'
import {
  AlertTriangle,
  BookOpen,
  Building2,
  CheckCircle2,
  Mail,
  MapPin,
  Palette,
  Phone,
  Settings2,
  Upload,
  User,
  X,
} from 'lucide-react'
import { requestsService } from '@/lib/api/requests.service'
import { authErrorInfo } from '@/lib/auth/errors'
import { isValidEmail } from '@/lib/auth/validators'
import { AuthShell } from '@/components/auth/auth-shell'
import { AuthField, AuthSelect } from '@/components/auth/auth-field'
import { AuthLogo, FormError, Stepper, SubmitButton } from '@/components/auth/auth-bits'
import { Button } from '@/components/ui/button'
import { cn } from '@/lib/utils'

type Step = 1 | 2 | 3 | 4
type Errors = Record<string, string>
interface Country {
  name: { common: string }
  cca2: string
}

const HEX_RE = /^#[0-9a-fA-F]{6}$/
const PERIODS = [
  { val: 'SEMESTER', label: 'semester', sub: 'semesterSub' },
  { val: 'QUARTER', label: 'quarter', sub: 'quarterSub' },
  { val: 'BIMESTER', label: 'bimester', sub: 'bimesterSub' },
  { val: 'ANNUAL', label: 'annual', sub: 'annualSub' },
] as const

export default function RegistroPage() {
  const t = useTranslations('register')
  const ta = useTranslations('auth')

  const [step, setStep] = useState<Step>(1)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')
  const [errors, setErrors] = useState<Errors>({})
  const [success, setSuccess] = useState(false)

  const [countries, setCountries] = useState<{ code: string; name: string }[]>([])
  const [cities, setCities] = useState<string[]>([])
  const [loadingCities, setLoadingCities] = useState(false)

  const [logoPreview, setLogoPreview] = useState<string | null>(null)
  const fileRef = useRef<HTMLInputElement>(null)

  const [form, setForm] = useState({
    institution_name: '',
    nit: '',
    rector_name: '',
    rector_email: '',
    rector_phone: '',
    city: '',
    country: '',
    primary_color: '#2E5E1E',
    secondary_color: '#C9A84C',
    grading_min: '0',
    grading_max: '5',
    period_mode: 'SEMESTER',
    weeks_per_period: '16',
    min_graded_activities: '3',
    activity_loss_threshold: '3',
    at_risk_threshold: '2',
    enable_parents: false,
  })
  const set = (k: keyof typeof form, v: string | boolean) => {
    setForm((p) => ({ ...p, [k]: v }))
    setErrors((e) => (e[k] ? { ...e, [k]: '' } : e))
  }

  const loadCities = async (countryName: string) => {
    setLoadingCities(true)
    setCities([])
    setForm((p) => ({ ...p, city: '' }))
    try {
      const res = await fetch('https://countriesnow.space/api/v0.1/countries/cities', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ country: countryName }),
      })
      const data = await res.json()
      if (data.data) setCities([...data.data].sort())
    } catch {
      setCities([])
    } finally {
      setLoadingCities(false)
    }
  }

  useEffect(() => {
    let cancelled = false
    fetch('https://restcountries.com/v3.1/all?fields=name,cca2')
      .then((r) => r.json())
      .then((data: Country[]) => {
        if (cancelled) return
        const sorted = data
          .map((c) => ({ code: c.cca2, name: c.name.common }))
          .sort((a, b) => a.name.localeCompare(b.name))
        setCountries(sorted)
        const co = sorted.find((c) => c.code === 'CO')
        if (co) {
          setForm((p) => ({ ...p, country: co.name }))
          void loadCities(co.name)
        }
      })
      .catch(() => {})
    return () => {
      cancelled = true
    }
  }, [])

  const handleLogoChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0]
    if (!file) return
    if (file.size > 2 * 1024 * 1024) {
      setErrors((x) => ({ ...x, logo: t('errors.logoTooBig') }))
      return
    }
    setErrors((x) => ({ ...x, logo: '' }))
    const reader = new FileReader()
    reader.onload = () => setLogoPreview(reader.result as string)
    reader.readAsDataURL(file)
  }

  const removeLogo = () => {
    setLogoPreview(null)
    if (fileRef.current) fileRef.current.value = ''
  }

  const validate = (s: Step): Errors => {
    const e: Errors = {}
    if (s === 1) {
      if (!form.institution_name.trim()) e.institution_name = t('errors.institutionRequired')
      if (!form.nit.trim()) e.nit = t('errors.nitRequired')
    }
    if (s === 2) {
      if (!form.rector_name.trim()) e.rector_name = t('errors.rectorNameRequired')
      if (!form.rector_email.trim()) e.rector_email = t('errors.rectorEmailRequired')
      else if (!isValidEmail(form.rector_email)) e.rector_email = t('errors.rectorEmailInvalid')
    }
    if (s === 3) {
      if (parseFloat(form.grading_max) <= parseFloat(form.grading_min)) e.grading_max = t('errors.gradingRange')
    }
    if (s === 4) {
      if (!(parseInt(form.min_graded_activities) >= 1)) e.min_graded_activities = t('errors.minActivities')
      if (!(parseInt(form.activity_loss_threshold) >= 1)) e.activity_loss_threshold = t('errors.lossThreshold')
    }
    return e
  }

  const goNext = () => {
    const e = validate(step)
    setErrors(e)
    if (Object.keys(e).length) return
    setStep((s) => (s + 1) as Step)
  }

  const goBack = () => {
    setErrors({})
    setStep((s) => (s - 1) as Step)
  }

  const handleSubmit = async () => {
    const e = validate(4)
    setErrors(e)
    if (Object.keys(e).length) return
    setLoading(true)
    setError('')
    try {
      await requestsService.create({
        institution_name: form.institution_name.trim(),
        nit: form.nit.trim(),
        rector_name: form.rector_name.trim(),
        rector_email: form.rector_email.trim(),
        rector_phone: form.rector_phone || undefined,
        city: form.city || undefined,
        country: form.country,
        logo_url: logoPreview || null,
        primary_color: form.primary_color,
        secondary_color: form.secondary_color,
        grading_min: form.grading_min as unknown as string,
        grading_max: form.grading_max as unknown as string,
        period_mode: form.period_mode,
        weeks_per_period: parseInt(form.weeks_per_period) as unknown as string,
        min_graded_activities: parseInt(form.min_graded_activities) as unknown as string,
        activity_loss_threshold: parseInt(form.activity_loss_threshold) as unknown as string,
        at_risk_threshold: parseInt(form.at_risk_threshold) as unknown as string,
        enable_parents: form.enable_parents,
      })
      setSuccess(true)
    } catch (err) {
      const info = authErrorInfo(err, 'generic')
      setError(info.key === 'network' ? ta('errors.network') : t('errors.submitFailed'))
    } finally {
      setLoading(false)
    }
  }

  const stepLabels = [
    t('steps.institution'),
    t('steps.rector'),
    t('steps.visual'),
    t('steps.academic'),
  ]
  const headings = [
    t('institution.heading'),
    t('rector.heading'),
    t('visual.heading'),
    t('academic.heading'),
  ]

  if (success) {
    return (
      <AuthShell image="/registro_imagen.png" imageAlt={t('imageAlt')} caption={t('caption')}>
        <AuthLogo alt={ta('logoAlt')} />
        <div className="flex flex-col items-center gap-4 text-center" role="status">
          <span className="flex size-16 items-center justify-center rounded-lg bg-success/15 text-success">
            <CheckCircle2 className="size-9" aria-hidden />
          </span>
          <h1 className="text-xl font-extrabold">{t('success.heading')}</h1>
          <p className="text-sm text-muted-foreground">
            {t('success.body', { email: form.rector_email })}
          </p>
          <Button size="lg" className="w-full" render={<Link href="/login" />} nativeButton={false}>
            {t('success.goLogin')}
          </Button>
        </div>
      </AuthShell>
    )
  }

  return (
    <AuthShell image="/registro_imagen.png" imageAlt={t('imageAlt')} caption={t('caption')}>
      <AuthLogo alt={ta('logoAlt')} />
      <Stepper
        steps={stepLabels}
        current={step}
        counter={t('stepCounter', { current: step, total: 4 })}
      />

      <h1 className="mb-4 text-center text-lg font-extrabold">{headings[step - 1]}</h1>

      <div className="flex flex-col gap-4">
        {step === 1 && (
          <>
            <AuthField
              label={t('institution.name')}
              icon={Building2}
              placeholder={t('institution.namePlaceholder')}
              value={form.institution_name}
              onChange={(e) => set('institution_name', e.target.value)}
              error={errors.institution_name}
              autoComplete="organization"
            />
            <AuthField
              label={t('institution.nit')}
              placeholder={t('institution.nitPlaceholder')}
              value={form.nit}
              onChange={(e) => set('nit', e.target.value)}
              error={errors.nit}
            />

            <div className="flex flex-col gap-1.5">
              <span className="text-sm font-semibold">{t('institution.logo')}</span>
              {logoPreview ? (
                <div className="glass-flat flex items-center gap-3 rounded-md p-3">
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img src={logoPreview} alt="" className="size-12 rounded-sm bg-white object-contain" />
                  <div className="min-w-0 flex-1">
                    <p className="text-sm font-semibold">{t('institution.logoLoaded')}</p>
                    <p className="text-xs text-muted-foreground">{t('institution.logoLoadedSub')}</p>
                  </div>
                  <Button
                    type="button"
                    variant="ghost"
                    size="icon"
                    onClick={removeLogo}
                    aria-label={t('institution.logoRemove')}
                  >
                    <X />
                  </Button>
                </div>
              ) : (
                <label className="glass-flat flex cursor-pointer flex-col items-center gap-1.5 rounded-md border-dashed px-4 py-6 text-center transition-colors hover:bg-white/60 focus-within:ring-2 focus-within:ring-ring dark:hover:bg-white/10">
                  <input
                    ref={fileRef}
                    type="file"
                    accept="image/png,image/jpeg,image/svg+xml,image/webp"
                    onChange={handleLogoChange}
                    className="sr-only"
                  />
                  <Upload className="size-6 text-primary" aria-hidden />
                  <span className="text-sm font-semibold">{t('institution.logoUpload')}</span>
                  <span className="text-xs text-muted-foreground">{t('institution.logoHint')}</span>
                </label>
              )}
              {errors.logo && (
                <p role="alert" className="text-sm font-medium text-destructive">
                  {errors.logo}
                </p>
              )}
            </div>

            <div className="grid gap-4 sm:grid-cols-2">
              {countries.length > 0 ? (
                <AuthSelect
                  label={t('institution.country')}
                  icon={MapPin}
                  value={form.country}
                  onChange={(e) => {
                    set('country', e.target.value)
                    void loadCities(e.target.value)
                  }}
                >
                  <option value="">{t('select')}</option>
                  {countries.map((c) => (
                    <option key={c.code} value={c.name}>
                      {c.name}
                    </option>
                  ))}
                </AuthSelect>
              ) : (
                <AuthField
                  label={t('institution.country')}
                  icon={MapPin}
                  value={form.country}
                  onChange={(e) => set('country', e.target.value)}
                />
              )}
              {cities.length > 0 || loadingCities ? (
                <AuthSelect
                  label={t('institution.city')}
                  value={form.city}
                  onChange={(e) => set('city', e.target.value)}
                  disabled={loadingCities}
                >
                  <option value="">{loadingCities ? t('loadingList') : t('select')}</option>
                  {cities.map((c) => (
                    <option key={c} value={c}>
                      {c}
                    </option>
                  ))}
                </AuthSelect>
              ) : (
                <AuthField
                  label={t('institution.city')}
                  value={form.city}
                  onChange={(e) => set('city', e.target.value)}
                  autoComplete="address-level2"
                />
              )}
            </div>
          </>
        )}

        {step === 2 && (
          <>
            <AuthField
              label={t('rector.name')}
              icon={User}
              placeholder={t('rector.namePlaceholder')}
              value={form.rector_name}
              onChange={(e) => set('rector_name', e.target.value)}
              error={errors.rector_name}
              autoComplete="name"
            />
            <AuthField
              label={t('rector.email')}
              icon={Mail}
              type="email"
              inputMode="email"
              placeholder={t('rector.emailPlaceholder')}
              value={form.rector_email}
              onChange={(e) => set('rector_email', e.target.value)}
              error={errors.rector_email}
              autoComplete="email"
            />
            <AuthField
              label={t('rector.phone')}
              icon={Phone}
              type="tel"
              inputMode="tel"
              placeholder={t('rector.phonePlaceholder')}
              value={form.rector_phone}
              onChange={(e) => set('rector_phone', e.target.value)}
              autoComplete="tel"
            />
          </>
        )}

        {step === 3 && (
          <>
            {(['primary_color', 'secondary_color'] as const).map((k) => (
              <div key={k} className="flex flex-col gap-1.5">
                <label htmlFor={k} className="flex items-center gap-1.5 text-sm font-semibold">
                  <Palette className="size-4 text-muted-foreground" aria-hidden />
                  {t(k === 'primary_color' ? 'visual.primary' : 'visual.secondary')}
                </label>
                <div className="flex items-center gap-3">
                  <input
                    type="color"
                    aria-label={t(k === 'primary_color' ? 'visual.primary' : 'visual.secondary')}
                    value={HEX_RE.test(form[k]) ? form[k] : '#000000'}
                    onChange={(e) => set(k, e.target.value.toUpperCase())}
                    className="size-12 shrink-0 cursor-pointer rounded-md border border-input bg-transparent p-1"
                  />
                  <input
                    id={k}
                    value={form[k]}
                    maxLength={7}
                    onChange={(e) => set(k, e.target.value)}
                    aria-invalid={!HEX_RE.test(form[k]) || undefined}
                    className="h-12 w-full rounded-md border border-input bg-white/60 px-4 font-mono text-base uppercase outline-none focus-visible:border-ring focus-visible:ring-2 focus-visible:ring-ring aria-[invalid=true]:border-destructive dark:bg-white/5"
                  />
                </div>
              </div>
            ))}

            <fieldset className="flex flex-col gap-1.5">
              <legend className="mb-1.5 flex items-center gap-1.5 text-sm font-semibold">
                <BookOpen className="size-4 text-muted-foreground" aria-hidden />
                {t('visual.scale')}
              </legend>
              <div className="grid grid-cols-2 gap-3">
                <AuthField
                  label={t('visual.min')}
                  type="number"
                  min={0}
                  max={10}
                  step={0.5}
                  value={form.grading_min}
                  onChange={(e) => set('grading_min', e.target.value)}
                />
                <AuthField
                  label={t('visual.max')}
                  type="number"
                  min={1}
                  max={10}
                  step={0.5}
                  value={form.grading_max}
                  onChange={(e) => set('grading_max', e.target.value)}
                  error={errors.grading_max}
                />
              </div>
            </fieldset>

            <fieldset>
              <legend className="mb-1.5 text-sm font-semibold">{t('visual.periodMode')}</legend>
              <div className="grid grid-cols-2 gap-2" role="radiogroup">
                {PERIODS.map((p) => {
                  const on = form.period_mode === p.val
                  return (
                    <button
                      key={p.val}
                      type="button"
                      role="radio"
                      aria-checked={on}
                      onClick={() => set('period_mode', p.val)}
                      className={cn(
                        'min-h-14 rounded-md border px-3 py-2 text-left transition-colors focus-visible:ring-2 focus-visible:ring-ring',
                        on
                          ? 'border-primary bg-primary/10'
                          : 'border-input bg-white/50 hover:bg-white/80 dark:bg-white/5 dark:hover:bg-white/10'
                      )}
                    >
                      <span className="block text-sm font-bold">{t(`visual.${p.label}`)}</span>
                      <span className="block text-xs text-muted-foreground">{t(`visual.${p.sub}`)}</span>
                    </button>
                  )
                })}
              </div>
            </fieldset>

            <div className="glass-flat overflow-hidden rounded-md">
              <div
                className="flex items-center gap-3 px-4 py-3"
                style={{ background: HEX_RE.test(form.primary_color) ? form.primary_color : '#2E5E1E' }}
              >
                {logoPreview ? (
                  // eslint-disable-next-line @next/next/no-img-element
                  <img src={logoPreview} alt="" className="size-8 rounded-sm bg-white object-contain" />
                ) : (
                  <span
                    className="flex size-8 items-center justify-center rounded-sm text-sm font-extrabold"
                    style={{
                      background: HEX_RE.test(form.secondary_color) ? form.secondary_color : '#C9A84C',
                      color: HEX_RE.test(form.primary_color) ? form.primary_color : '#2E5E1E',
                    }}
                  >
                    {(form.institution_name[0] ?? t('visual.previewName')[0]).toUpperCase()}
                  </span>
                )}
                <span className="text-sm font-bold text-white [text-shadow:0_1px_2px_rgba(0,0,0,0.35)]">
                  {form.institution_name || t('visual.previewName')}
                </span>
              </div>
              <p className="px-4 py-2 text-xs text-muted-foreground">{t('visual.previewSub')}</p>
            </div>
          </>
        )}

        {step === 4 && (
          <>
            <p className="flex items-start gap-2 rounded-md bg-info/10 px-3.5 py-3 text-sm font-medium text-info">
              <AlertTriangle className="mt-0.5 size-4 shrink-0" aria-hidden />
              {t('academic.hint')}
            </p>

            {(
              [
                ['weeks_per_period', 'weeks', 'weeksDesc', Settings2, 4, 52, 'default'],
                ['min_graded_activities', 'minActivities', 'minActivitiesDesc', BookOpen, 1, 20, 'default'],
                ['activity_loss_threshold', 'loss', 'lossDesc', AlertTriangle, 1, 20, 'danger'],
                ['at_risk_threshold', 'risk', 'riskDesc', AlertTriangle, 1, 20, 'warning'],
              ] as const
            ).map(([key, title, desc, Icon, min, max, tone]) => (
              <div
                key={key}
                className={cn(
                  'glass-flat flex flex-col gap-2 rounded-md p-4',
                  tone === 'danger' && 'border-destructive/40',
                  tone === 'warning' && 'border-warning/40'
                )}
              >
                <label
                  htmlFor={key}
                  className={cn(
                    'flex items-center gap-2 text-sm font-bold',
                    tone === 'danger' && 'text-destructive',
                    tone === 'warning' && 'text-warning'
                  )}
                >
                  <Icon className="size-4" aria-hidden />
                  {t(`academic.${title}`)}
                </label>
                <p id={`${key}-d`} className="text-xs text-muted-foreground">
                  {t(`academic.${desc}`)}
                </p>
                <input
                  id={key}
                  type="number"
                  min={min}
                  max={max}
                  aria-describedby={`${key}-d`}
                  aria-invalid={errors[key] ? true : undefined}
                  value={form[key]}
                  onChange={(e) => set(key, e.target.value)}
                  className="h-11 w-28 rounded-md border border-input bg-white/60 px-3 text-base font-semibold outline-none focus-visible:border-ring focus-visible:ring-2 focus-visible:ring-ring aria-[invalid=true]:border-destructive dark:bg-white/5"
                />
                {errors[key] && (
                  <p role="alert" className="text-sm font-medium text-destructive">
                    {errors[key]}
                  </p>
                )}
              </div>
            ))}

            <button
              type="button"
              role="switch"
              aria-checked={form.enable_parents}
              onClick={() => set('enable_parents', !form.enable_parents)}
              className={cn(
                'group glass-flat flex items-center gap-4 rounded-md p-4 text-left transition-colors focus-visible:ring-2 focus-visible:ring-ring',
                form.enable_parents && 'border-primary bg-primary/10'
              )}
            >
              <span className="min-w-0 flex-1">
                <span className="block text-sm font-bold">{t('academic.parents')}</span>
                <span className="mt-0.5 block text-xs text-muted-foreground">{t('academic.parentsDesc')}</span>
              </span>
              <span
                aria-hidden
                className={cn(
                  'relative h-7 w-12 shrink-0 rounded-full transition-colors',
                  form.enable_parents ? 'bg-primary' : 'bg-foreground/20'
                )}
              >
                <span
                  className={cn(
                    'absolute top-1 left-1 h-5 w-5 rounded-full bg-white shadow transition-all duration-300 group-active:w-6',
                    form.enable_parents && 'translate-x-5 group-active:translate-x-4'
                  )}
                />
              </span>
            </button>
          </>
        )}

        <FormError>{error}</FormError>

        <div className="flex gap-3">
          {step > 1 && (
            <Button type="button" variant="glass" size="lg" onClick={goBack}>
              ← {t('back')}
            </Button>
          )}
          {step < 4 ? (
            <Button type="button" size="lg" className="flex-1" onClick={goNext}>
              {t('next')} →
            </Button>
          ) : (
            <SubmitButton
              type="button"
              className="flex-1"
              loading={loading}
              loadingLabel={t('submitting')}
              onClick={handleSubmit}
            >
              {t('submit')}
            </SubmitButton>
          )}
        </div>

        <p className="text-center text-sm text-muted-foreground">
          {t('haveAccount')}{' '}
          <Link href="/login" className="font-bold text-primary underline-offset-4 hover:underline">
            {t('login')}
          </Link>
        </p>
      </div>
    </AuthShell>
  )
}
