'use client'

/** Detalle de una actividad para el estudiante: entrega de tarea, cuestionario o foro. */
import { useEffect, useState } from 'react'
import { useLocale, useTranslations } from 'next-intl'
import { X } from 'lucide-react'
import { apiClient } from '@/lib/api/client'
import { errorMessage } from '@/lib/api/shapes'
import { asList } from '@/lib/dashboard/helpers'

export interface Activity {
  id: string
  title: string
  instructions: string | null
  type: 'TASK' | 'PDF' | 'FORM' | 'FORUM'
  course_name: string
  opens_at: string
  closes_at: string
  resources: { id: string; label: string | null; url: string }[]
}

export interface Submission {
  id: string
  activity: string
  activity_title: string
  activity_closes_at: string
  course_name: string
  status: 'PENDING' | 'SUBMITTED' | 'GRADED' | 'LATE' | 'MISSING'
  score: number | string | null
  auto_score: number | string | null
  body_text: string | null
  file_url: string | null
  observations: string | null
}

interface Question {
  id: string
  question: string
  type: 'MULTIPLE' | 'OPEN' | 'TRUE_FALSE'
  options: { id: string; text: string }[]
}

interface Post {
  id: string
  author_name: string
  parent: string | null
  body: string
  created_at: string
}

/** Solo se enlazan direcciones web: nunca `javascript:` u otros esquemas. */
const isWebUrl = (url: string) => /^https?:\/\//i.test(url)

interface Props {
  activity: Activity
  submission?: Submission
  onClose: () => void
  onChange: () => Promise<void> | void
}

export function ActivityPanel({ activity, submission, onClose, onChange }: Props) {
  const t = useTranslations('studentActivities')
  const locale = useLocale()
  const date = (value: string) => new Date(value).toLocaleString(locale, { dateStyle: 'medium', timeStyle: 'short' })

  return (
    <div className="ap-overlay" onClick={(e) => e.target === e.currentTarget && onClose()}>
      <style>{`
        .ap-overlay { position:fixed; inset:0; z-index:200; background:rgba(0,0,0,.4); display:flex; justify-content:center; align-items:flex-start; padding:32px 16px; overflow-y:auto; }
        .ap { width:100%; max-width:640px; background:#fff; color:#1d3528; border-radius:18px; padding:24px; display:flex; flex-direction:column; gap:14px; }
        .ap-head { display:flex; justify-content:space-between; gap:12px; }
        .ap h2 { font-size:18px; font-weight:800; }
        .ap-meta { font-size:12px; color:#6b8070; }
        .ap-text { font-size:13px; white-space:pre-wrap; overflow-wrap:anywhere; }
        .ap a { color:#1d4ed8; font-size:13px; text-decoration:underline; overflow-wrap:anywhere; }
        .ap textarea, .ap input[type=url] { width:100%; border:1.5px solid #e5e7eb; border-radius:10px; padding:10px 14px; font-size:13px; }
        .ap form { display:flex; flex-direction:column; gap:10px; }
        .ap fieldset { border:.5px solid rgba(29,53,40,.15); border-radius:12px; padding:12px; display:flex; flex-direction:column; gap:6px; font-size:13px; }
        .ap legend { font-weight:700; padding:0 4px; }
        .ap-btn { align-self:flex-start; border:none; border-radius:10px; background:#1d3528; color:#fff; padding:10px 18px; font-size:13px; font-weight:700; cursor:pointer; }
        .ap-btn:disabled { opacity:.5; cursor:default; }
        .ap-x, .ap-link { border:none; background:none; cursor:pointer; color:#6b8070; font-size:12px; }
        .ap-note { padding:10px 14px; border-radius:10px; background:#f1f5f2; font-size:13px; }
        .ap-error { padding:10px 14px; border-radius:10px; background:#fef2f2; color:#b91c1c; font-size:13px; }
        .ap-post { border-left:3px solid rgba(29,53,40,.15); padding:4px 12px; font-size:13px; }
        .ap-post.reply { margin-left:24px; }
      `}</style>
      <div className="ap" role="dialog" aria-label={activity.title}>
        <div className="ap-head">
          <div>
            <h2>{activity.title}</h2>
            <div className="ap-meta">{activity.course_name} · {t('closes', { date: date(activity.closes_at) })}</div>
          </div>
          <button type="button" className="ap-x" aria-label={t('close')} onClick={onClose}><X size={18} /></button>
        </div>
        {activity.instructions && <p className="ap-text">{activity.instructions}</p>}
        {activity.resources.filter((r) => isWebUrl(r.url)).map((r) => (
          <a key={r.id} href={r.url} target="_blank" rel="noopener noreferrer">{r.label || r.url}</a>
        ))}
        {submission?.status === 'GRADED' && (
          <div className="ap-note">
            <strong>{t('grade', { score: Number(submission.score).toFixed(1) })}</strong>
            {submission.observations && <p className="ap-text">{submission.observations}</p>}
          </div>
        )}
        {activity.type === 'FORUM' ? (
          <Forum activity={activity} date={date} />
        ) : activity.type === 'FORM' ? (
          <Quiz activity={activity} submission={submission} onChange={onChange} />
        ) : (
          <Task activity={activity} submission={submission} onChange={onChange} />
        )}
      </div>
    </div>
  )
}

/** Envía una petición bloqueando el botón y guardando el mensaje de error de la API. */
function useSend(fallback: string) {
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const send = async (action: () => Promise<unknown>) => {
    setBusy(true)
    setError('')
    try {
      await action()
    } catch (err) {
      setError(errorMessage(err, fallback))
    } finally {
      setBusy(false)
    }
  }
  return { busy, error, send }
}

function Task({ activity, submission, onChange }: Pick<Props, 'activity' | 'submission' | 'onChange'>) {
  const t = useTranslations('studentActivities')
  const { busy, error, send } = useSend(t('failed'))
  const [body, setBody] = useState('')
  const [link, setLink] = useState('')

  if (submission && submission.status !== 'MISSING') {
    return (
      <div className="ap-note">
        <strong>{t('yourWork')}</strong>
        {submission.body_text && <p className="ap-text">{submission.body_text}</p>}
        {submission.file_url && isWebUrl(submission.file_url) && (
          <a href={submission.file_url} target="_blank" rel="noopener noreferrer">{submission.file_url}</a>
        )}
      </div>
    )
  }

  const late = new Date(activity.closes_at) < new Date()
  return (
    <form onSubmit={(e) => {
      e.preventDefault()
      send(async () => {
        await apiClient.post('/lms/submissions/', { activity: activity.id, body_text: body.trim(), file_url: link.trim() || null })
        await onChange()
      })
    }}>
      {late && <div className="ap-note">{t('lateWarning')}</div>}
      <textarea rows={6} aria-label={t('answer')} placeholder={t('answer')} value={body} onChange={(e) => setBody(e.target.value)} />
      <input type="url" aria-label={t('link')} placeholder={t('link')} value={link} onChange={(e) => setLink(e.target.value)} />
      {error && <div className="ap-error" role="alert">{error}</div>}
      <button type="submit" className="ap-btn" disabled={busy || (!body.trim() && !link.trim())}>{t('submit')}</button>
    </form>
  )
}

function Quiz({ activity, submission, onChange }: Pick<Props, 'activity' | 'submission' | 'onChange'>) {
  const t = useTranslations('studentActivities')
  const { busy, error, send } = useSend(t('failed'))
  const [questions, setQuestions] = useState<Question[] | null>(null)
  const [limit, setLimit] = useState<number | null>(null)
  const [answers, setAnswers] = useState<Record<string, string>>({})
  const [loadError, setLoadError] = useState('')

  // Una entrega sin nota automática todavía no tiene respuestas
  const answered = !!submission && (submission.status === 'GRADED' || submission.auto_score !== null)
  const closed = new Date(activity.closes_at) < new Date()

  useEffect(() => {
    if (answered || closed) return
    apiClient.get(`/lms/activities/${activity.id}/form/student/`)
      .then(({ data }) => {
        const form = data as { questions: Question[]; time_limit_min: number | null }
        setQuestions(form.questions)
        setLimit(form.time_limit_min)
      })
      .catch((err) => setLoadError(errorMessage(err, t('failed'))))
  }, [activity.id, answered, closed, t])

  if (answered) {
    return submission.status === 'GRADED' ? null : <div className="ap-note">{t('quizSent')}</div>
  }
  if (closed) return <div className="ap-note">{t('closed')}</div>
  if (loadError) return <div className="ap-error" role="alert">{loadError}</div>
  if (!questions) return <div className="ap-meta">{t('loading')}</div>
  if (questions.length === 0) return <div className="ap-note">{t('noQuestions')}</div>

  const complete = questions.every((q) => answers[q.id]?.trim())
  return (
    <form onSubmit={(e) => {
      e.preventDefault()
      send(async () => {
        await apiClient.post(`/lms/activities/${activity.id}/form/submit/`, {
          answers: questions.map((q) => q.type === 'OPEN'
            ? { question: q.id, text_answer: answers[q.id].trim() }
            : { question: q.id, selected_option: answers[q.id] }),
        })
        await onChange()
      })
    }}>
      {limit && <div className="ap-meta">{t('timeLimit', { minutes: limit })}</div>}
      {questions.map((q, i) => (
        <fieldset key={q.id}>
          <legend>{i + 1}. {q.question}</legend>
          {q.type === 'OPEN' ? (
            <textarea rows={3} aria-label={q.question} value={answers[q.id] ?? ''} onChange={(e) => setAnswers({ ...answers, [q.id]: e.target.value })} />
          ) : q.options.map((o) => (
            <label key={o.id}>
              <input type="radio" name={q.id} checked={answers[q.id] === o.id} onChange={() => setAnswers({ ...answers, [q.id]: o.id })} /> {o.text}
            </label>
          ))}
        </fieldset>
      ))}
      {error && <div className="ap-error" role="alert">{error}</div>}
      <button type="submit" className="ap-btn" disabled={busy || !complete}>{t('sendAnswers')}</button>
    </form>
  )
}

function Forum({ activity, date }: { activity: Activity; date: (value: string) => string }) {
  const t = useTranslations('studentActivities')
  const { busy, error, send } = useSend(t('failed'))
  const [posts, setPosts] = useState<Post[] | null>(null)
  const [body, setBody] = useState('')
  const [replyTo, setReplyTo] = useState<Post | null>(null)
  const [loadError, setLoadError] = useState('')
  const url = `/lms/activities/${activity.id}/forum/`

  const [version, setVersion] = useState(0)

  useEffect(() => {
    apiClient.get(url)
      // La API entrega las más recientes primero; se leen en orden
      .then(({ data }) => setPosts(asList<Post>((data as { posts: Post[] }).posts).slice().reverse()))
      .catch((err) => setLoadError(errorMessage(err, t('failed'))))
  }, [url, version, t])

  if (loadError) return <div className="ap-error" role="alert">{loadError}</div>
  if (!posts) return <div className="ap-meta">{t('loading')}</div>

  const ids = new Set(posts.map((p) => p.id))
  const roots = posts.filter((p) => !p.parent || !ids.has(p.parent))
  const item = (p: Post, reply: boolean) => (
    <div key={p.id} className={`ap-post${reply ? ' reply' : ''}`}>
      <strong>{p.author_name}</strong> <span className="ap-meta">{date(p.created_at)}</span>
      <p className="ap-text">{p.body}</p>
      {!reply && <button type="button" className="ap-link" onClick={() => setReplyTo(p)}>{t('reply')}</button>}
    </div>
  )

  return (
    <>
      {posts.length === 0 && <div className="ap-note">{t('noPosts')}</div>}
      {roots.map((root) => [item(root, false), ...posts.filter((p) => p.parent === root.id).map((p) => item(p, true))])}
      <form onSubmit={(e) => {
        e.preventDefault()
        send(async () => {
          await apiClient.post(url, { body: body.trim(), parent: replyTo?.id ?? null })
          setBody('')
          setReplyTo(null)
          setVersion((v) => v + 1)
        })
      }}>
        {replyTo && (
          <div className="ap-meta">
            {t('replyingTo', { name: replyTo.author_name })}{' '}
            <button type="button" className="ap-link" onClick={() => setReplyTo(null)}>{t('cancel')}</button>
          </div>
        )}
        <textarea rows={3} aria-label={t('yourPost')} placeholder={t('yourPost')} value={body} onChange={(e) => setBody(e.target.value)} />
        {error && <div className="ap-error" role="alert">{error}</div>}
        <button type="submit" className="ap-btn" disabled={busy || !body.trim()}>{t('post')}</button>
      </form>
    </>
  )
}
