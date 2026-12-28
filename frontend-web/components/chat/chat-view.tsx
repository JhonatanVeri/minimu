'use client'

/** Chat del rector y del docente: conversaciones directas y canales de curso. */
import { useCallback, useEffect, useRef, useState } from 'react'
import { useTranslations } from 'next-intl'
import { Hash, MessageSquare, Plus, Search, Send } from 'lucide-react'
import { apiClient } from '@/lib/api/client'
import { errorMessage } from '@/lib/api/shapes'
import { asList } from '@/lib/dashboard/helpers'
import { useAuthStore } from '@/stores/auth.store'

interface Conversation {
  id: string
  user_a: string
  user_a_name: string
  user_b: string
  user_b_name: string
  last_message_body: string | null
}

interface Message {
  id: string
  sender: string
  sender_name: string
  body: string
  sent_at: string
}

interface Channel { id: string; name: string }
interface Contact { id: string; name: string; role: string; institution: string }
interface Course { id: string; subject_name: string; group_name: string; institution: string }

type Active = { kind: 'direct' | 'channel'; id: string; name: string }

const messagesUrl = (a: Active) =>
  `/chat/${a.kind === 'direct' ? 'conversations' : 'channels'}/${a.id}/messages/`

export function ChatView({ canCreateChannel = false }: { canCreateChannel?: boolean }) {
  const t = useTranslations('chat')
  const user = useAuthStore((s) => s.user)
  const primary = useAuthStore((s) => s.institution?.primary_color) ?? '#1d3528'

  const [tab, setTab] = useState<'direct' | 'channels'>('direct')
  const [conversations, setConversations] = useState<Conversation[]>([])
  const [channels, setChannels] = useState<Channel[]>([])
  const [active, setActive] = useState<Active | null>(null)
  const [messages, setMessages] = useState<Message[]>([])
  const [contacts, setContacts] = useState<Contact[] | null>(null)
  const [courses, setCourses] = useState<Course[] | null>(null)
  const [channel, setChannel] = useState({ course: '', name: '' })
  const [draft, setDraft] = useState('')
  const [search, setSearch] = useState('')
  const [loading, setLoading] = useState(true)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const bottomRef = useRef<HTMLDivElement>(null)

  const otherName = useCallback(
    (c: Conversation) => (c.user_a === user?.id ? c.user_b_name : c.user_a_name),
    [user?.id],
  )

  /** Ejecuta una llamada bloqueando los botones y mostrando el error de la API. */
  const run = async (action: () => Promise<void>) => {
    setBusy(true)
    setError('')
    try {
      await action()
    } catch (err) {
      setError(errorMessage(err, t('failed')))
    } finally {
      setBusy(false)
    }
  }

  const loadLists = useCallback(async () => {
    const [conv, chan] = await Promise.all([
      apiClient.get('/chat/conversations/'),
      apiClient.get('/chat/channels/'),
    ])
    setConversations(asList<Conversation>(conv.data))
    setChannels(asList<Channel>(chan.data))
  }, [])

  useEffect(() => {
    loadLists()
      .catch((err) => setError(errorMessage(err, t('failed'))))
      .finally(() => setLoading(false))
  }, [loadLists, t])

  useEffect(() => {
    bottomRef.current?.scrollIntoView?.({ behavior: 'smooth' })
  }, [messages])

  const open = (next: Active) => {
    setActive(next)
    setMessages([])
    run(async () => setMessages(asList<Message>((await apiClient.get(messagesUrl(next))).data)))
  }

  const send = () => {
    const body = draft.trim()
    if (!active || !body || busy) return
    run(async () => {
      await apiClient.post(messagesUrl(active), { body })
      setDraft('')
      setMessages(asList<Message>((await apiClient.get(messagesUrl(active))).data))
      await loadLists()
    })
  }

  const showContacts = () =>
    run(async () => setContacts(asList<Contact>((await apiClient.get('/chat/contacts/')).data)))

  const startConversation = (contact: Contact) =>
    run(async () => {
      const { data } = await apiClient.post('/chat/conversations/', {
        user_a: user?.id,
        user_b: contact.id,
        institution: contact.institution,
      })
      setContacts(null)
      await loadLists()
      open({ kind: 'direct', id: (data as Conversation).id, name: contact.name })
    })

  const showCourses = () => {
    setChannel({ course: '', name: '' })
    run(async () => setCourses(asList<Course>((await apiClient.get('/academic/courses/')).data)))
  }

  const createChannel = () => {
    const course = courses?.find((c) => c.id === channel.course)
    if (!course || !channel.name.trim()) return
    run(async () => {
      await apiClient.post('/chat/channels/', {
        course: course.id,
        institution: course.institution,
        name: channel.name.trim(),
      })
      setCourses(null)
      await loadLists()
    })
  }

  const matches = (name: string) => name.toLowerCase().includes(search.toLowerCase())
  const item = (key: string, name: string, detail: string, next: Active) => (
    <button key={key} type="button" className={`chat-item${active?.id === key ? ' on' : ''}`} onClick={() => open(next)}>
      <span className="chat-av" style={{ color: primary }}>{next.kind === 'channel' ? <Hash size={16} /> : name[0]}</span>
      <span className="chat-item-text">
        <strong>{name}</strong>
        {detail && <small>{detail}</small>}
      </span>
    </button>
  )

  return (
    <>
      <style>{`
        .chat-root { display:flex; height:calc(100vh - 80px); background:#fff; border-radius:20px; border:.5px solid rgba(29,53,40,.08); overflow:hidden; color:#1d3528; }
        .chat-side { width:280px; flex-shrink:0; display:flex; flex-direction:column; border-right:.5px solid rgba(29,53,40,.08); background:#fafcfa; }
        .chat-hdr { padding:16px; border-bottom:.5px solid rgba(29,53,40,.07); font-weight:800; }
        .chat-search { display:flex; align-items:center; gap:8px; margin-top:10px; background:#fff; border:.5px solid rgba(29,53,40,.12); border-radius:9px; padding:8px 12px; }
        .chat-search input { border:none; outline:none; font-size:12px; width:100%; background:transparent; }
        .chat-tabs { display:flex; gap:4px; padding:10px 12px 0; }
        .chat-tabs button { flex:1; display:flex; align-items:center; justify-content:center; gap:5px; padding:7px; border:none; border-radius:8px; background:transparent; font-size:12px; font-weight:700; color:#6b8070; cursor:pointer; }
        .chat-tabs button.on { background:rgba(29,53,40,.08); color:#1d3528; }
        .chat-list { flex:1; overflow-y:auto; padding:8px; }
        .chat-item { width:100%; display:flex; align-items:center; gap:10px; padding:10px; border:none; border-radius:10px; background:transparent; cursor:pointer; text-align:left; }
        .chat-item:hover, .chat-item.on { background:rgba(29,53,40,.06); }
        .chat-av { width:36px; height:36px; flex-shrink:0; border-radius:50%; background:rgba(29,53,40,.07); display:flex; align-items:center; justify-content:center; font-weight:800; }
        .chat-item-text { min-width:0; display:flex; flex-direction:column; font-size:13px; }
        .chat-item-text small { font-size:11px; color:#9aab9f; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
        .chat-new { width:100%; display:flex; align-items:center; justify-content:center; gap:6px; margin-bottom:8px; padding:9px; border-radius:10px; border:1px dashed rgba(29,53,40,.25); background:transparent; font-size:12px; font-weight:700; cursor:pointer; }
        .chat-note { padding:20px; text-align:center; font-size:12px; color:#9aab9f; }
        .chat-main { flex:1; display:flex; flex-direction:column; min-width:0; }
        .chat-messages { flex:1; overflow-y:auto; padding:18px; display:flex; flex-direction:column; gap:10px; }
        .chat-msg { max-width:70%; align-self:flex-start; padding:9px 13px; border-radius:14px; background:#f1f5f2; font-size:13px; white-space:pre-wrap; overflow-wrap:anywhere; }
        .chat-msg.me { align-self:flex-end; color:#fff; }
        .chat-msg small { display:block; font-size:10px; opacity:.65; }
        .chat-empty { flex:1; display:flex; flex-direction:column; align-items:center; justify-content:center; gap:8px; color:#9aab9f; font-size:13px; }
        .chat-form { display:flex; gap:8px; padding:12px; border-top:.5px solid rgba(29,53,40,.07); }
        .chat-form input, .chat-modal input, .chat-modal select { flex:1; border:1.5px solid #e5e7eb; border-radius:10px; padding:10px 14px; font-size:13px; outline:none; }
        .chat-btn { border:none; border-radius:10px; padding:0 16px; min-height:38px; color:#fff; font-size:13px; font-weight:700; cursor:pointer; }
        .chat-btn:disabled { opacity:.5; cursor:default; }
        .chat-error { padding:8px 18px; background:#fef2f2; color:#b91c1c; font-size:12px; font-weight:600; }
        .chat-overlay { position:fixed; inset:0; background:rgba(0,0,0,.35); display:flex; align-items:center; justify-content:center; z-index:200; }
        .chat-modal { width:100%; max-width:400px; max-height:80vh; overflow-y:auto; display:flex; flex-direction:column; gap:10px; background:#fff; border-radius:18px; padding:22px; }
      `}</style>

      <div className="chat-root">
        <div className="chat-side">
          <div className="chat-hdr">
            {t('title')}
            <label className="chat-search">
              <Search size={13} color="#9aab9f" />
              <input placeholder={t('search')} value={search} onChange={(e) => setSearch(e.target.value)} />
            </label>
          </div>
          <div className="chat-tabs">
            <button type="button" className={tab === 'direct' ? 'on' : ''} onClick={() => setTab('direct')}>
              <MessageSquare size={13} /> {t('direct')}
            </button>
            <button type="button" className={tab === 'channels' ? 'on' : ''} onClick={() => setTab('channels')}>
              <Hash size={13} /> {t('channels')}
            </button>
          </div>
          <div className="chat-list">
            {tab === 'direct' && (
              <button type="button" className="chat-new" disabled={busy} onClick={showContacts}>
                <Plus size={14} /> {t('newMessage')}
              </button>
            )}
            {tab === 'channels' && canCreateChannel && (
              <button type="button" className="chat-new" disabled={busy} onClick={showCourses}>
                <Plus size={14} /> {t('newChannel')}
              </button>
            )}
            {loading ? (
              <div className="chat-note">{t('loading')}</div>
            ) : tab === 'direct' ? (
              conversations.length === 0 ? (
                <div className="chat-note">{t('noConversations')}</div>
              ) : (
                conversations.filter((c) => matches(otherName(c))).map((c) =>
                  item(c.id, otherName(c), c.last_message_body ?? '', { kind: 'direct', id: c.id, name: otherName(c) }))
              )
            ) : channels.length === 0 ? (
              <div className="chat-note">{t('noChannels')}</div>
            ) : (
              channels.filter((c) => matches(c.name)).map((c) =>
                item(c.id, c.name, '', { kind: 'channel', id: c.id, name: c.name }))
            )}
          </div>
        </div>

        <div className="chat-main">
          {error && <div className="chat-error" role="alert">{error}</div>}
          {!active ? (
            <div className="chat-empty">
              <MessageSquare size={40} color="#d1d9d4" />
              {t('pick')}
            </div>
          ) : (
            <>
              <div className="chat-hdr">{active.name}</div>
              <div className="chat-messages">
                {messages.length === 0 && <div className="chat-note">{t('empty')}</div>}
                {messages.map((m) => {
                  const mine = m.sender === user?.id
                  return (
                    <div key={m.id} className={`chat-msg${mine ? ' me' : ''}`} style={mine ? { background: primary } : undefined}>
                      {!mine && <small>{m.sender_name}</small>}
                      {m.body}
                      <small>{new Date(m.sent_at).toLocaleString(undefined, { dateStyle: 'short', timeStyle: 'short' })}</small>
                    </div>
                  )
                })}
                <div ref={bottomRef} />
              </div>
              <form className="chat-form" onSubmit={(e) => { e.preventDefault(); send() }}>
                <input placeholder={t('placeholder')} value={draft} onChange={(e) => setDraft(e.target.value)} />
                <button type="submit" className="chat-btn" style={{ background: primary }} aria-label={t('send')} disabled={busy || !draft.trim()}>
                  <Send size={16} />
                </button>
              </form>
            </>
          )}
        </div>
      </div>

      {contacts && (
        <div className="chat-overlay" onClick={(e) => e.target === e.currentTarget && setContacts(null)}>
          <div className="chat-modal" role="dialog" aria-label={t('pickPerson')}>
            <strong>{t('pickPerson')}</strong>
            {contacts.length === 0 && <div className="chat-note">{t('noContacts')}</div>}
            {contacts.map((c) => (
              <button key={`${c.id}-${c.institution}`} type="button" className="chat-item" disabled={busy} onClick={() => startConversation(c)}>
                <span className="chat-av" style={{ color: primary }}>{c.name[0]}</span>
                <span className="chat-item-text"><strong>{c.name}</strong></span>
              </button>
            ))}
            <button type="button" className="chat-new" onClick={() => setContacts(null)}>{t('cancel')}</button>
          </div>
        </div>
      )}

      {courses && (
        <div className="chat-overlay" onClick={(e) => e.target === e.currentTarget && setCourses(null)}>
          <form className="chat-modal" role="dialog" aria-label={t('newChannel')} onSubmit={(e) => { e.preventDefault(); createChannel() }}>
            <strong>{t('newChannel')}</strong>
            <select aria-label={t('course')} value={channel.course} onChange={(e) => setChannel({ ...channel, course: e.target.value })}>
              <option value="">{t('pickCourse')}</option>
              {courses.map((c) => <option key={c.id} value={c.id}>{c.subject_name} — {c.group_name}</option>)}
            </select>
            <input placeholder={t('channelName')} value={channel.name} onChange={(e) => setChannel({ ...channel, name: e.target.value })} />
            {error && <div className="chat-error">{error}</div>}
            <button type="submit" className="chat-btn" style={{ background: primary }} disabled={busy || !channel.course || !channel.name.trim()}>
              {t('create')}
            </button>
            <button type="button" className="chat-new" onClick={() => setCourses(null)}>{t('cancel')}</button>
          </form>
        </div>
      )}
    </>
  )
}
