'use client'

import { useEffect, useState, useRef, useCallback } from 'react'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { Send, Search, MessageSquare, Hash, Plus, Loader2 } from 'lucide-react'

interface Conversation {
  id: string
  participants: { id: string; name: string; email: string }[]
  last_message?: { content: string; created_at: string }
  unread_count?: number
}

interface DirectMessage {
  id: string
  sender: { id: string; name: string }
  content: string
  created_at: string
}

interface Channel {
  id: string
  name: string
  description?: string
  member_count?: number
}

interface ChannelMessage {
  id: string
  sender: { id: string; name: string }
  content: string
  created_at: string
}

type Tab = 'direct' | 'channels'

export default function RectorChatPage() {
  const { user, institution } = useAuthStore()
  const [tab, setTab] = useState<Tab>('direct')

  // Direct messages
  const [conversations, setConversations] = useState<Conversation[]>([])
  const [activeConv, setActiveConv] = useState<Conversation | null>(null)
  const [messages, setMessages] = useState<DirectMessage[]>([])

  // Channels
  const [channels, setChannels] = useState<Channel[]>([])
  const [activeChannel, setActiveChannel] = useState<Channel | null>(null)
  const [channelMessages, setChannelMessages] = useState<ChannelMessage[]>([])

  const [newMsg, setNewMsg] = useState('')
  const [search, setSearch] = useState('')
  const [loading, setLoading] = useState(true)
  const [sending, setSending] = useState(false)
  const [showNewChannel, setShowNewChannel] = useState(false)
  const [newChannelName, setNewChannelName] = useState('')
  const [newChannelDesc, setNewChannelDesc] = useState('')
  const bottomRef = useRef<HTMLDivElement>(null)

  const primary = institution?.primary_color ?? '#1d3528'
  const secondary = institution?.secondary_color ?? '#C9A84C'

  const openConversation = useCallback(async (conv: Conversation) => {
    setActiveConv(conv)
    setActiveChannel(null)
    try {
      const res = await apiClient.get(`/chat/conversations/${conv.id}/messages/`)
      const list = Array.isArray(res.data) ? res.data : (res.data as { value: DirectMessage[] }).value ?? []
      setMessages(list)
    } catch { setMessages([]) }
  }, [])

  const loadData = useCallback(async () => {
    setLoading(true)
    try {
      const [convRes, chanRes] = await Promise.all([
        apiClient.get('/chat/conversations/').catch(() => ({ data: [] })),
        apiClient.get('/chat/channels/').catch(() => ({ data: [] })),
      ])
      const convList = Array.isArray(convRes.data) ? convRes.data : (convRes.data as { value: Conversation[] }).value ?? []
      const chanList = Array.isArray(chanRes.data) ? chanRes.data : (chanRes.data as { value: Channel[] }).value ?? []
      setConversations(convList)
      setChannels(chanList)
      if (convList.length > 0) openConversation(convList[0])
    } catch { } finally { setLoading(false) }
  }, [openConversation])

  useEffect(() => {
    loadData()
  }, [loadData])
  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: 'smooth' })
  }, [messages, channelMessages])


  const openChannel = async (chan: Channel) => {
    setActiveChannel(chan)
    setActiveConv(null)
    try {
      const res = await apiClient.get(`/chat/channels/${chan.id}/messages/`)
      const list = Array.isArray(res.data) ? res.data : (res.data as { value: ChannelMessage[] }).value ?? []
      setChannelMessages(list)
    } catch { setChannelMessages([]) }
  }

  const sendMessage = async () => {
    if (!newMsg.trim() || sending) return
    setSending(true)
    try {
      if (activeConv) {
        await apiClient.post(`/chat/conversations/${activeConv.id}/messages/`, { content: newMsg })
        const res = await apiClient.get(`/chat/conversations/${activeConv.id}/messages/`)
        const list = Array.isArray(res.data) ? res.data : (res.data as { value: DirectMessage[] }).value ?? []
        setMessages(list)
      } else if (activeChannel) {
        await apiClient.post(`/chat/channels/${activeChannel.id}/messages/`, { content: newMsg })
        const res = await apiClient.get(`/chat/channels/${activeChannel.id}/messages/`)
        const list = Array.isArray(res.data) ? res.data : (res.data as { value: ChannelMessage[] }).value ?? []
        setChannelMessages(list)
      }
      setNewMsg('')
    } catch { } finally { setSending(false) }
  }

  const createChannel = async () => {
    if (!newChannelName.trim()) return
    try {
      await apiClient.post('/chat/channels/', {
        name: newChannelName,
        description: newChannelDesc,
        institution_id: institution?.id,
      })
      setShowNewChannel(false)
      setNewChannelName('')
      setNewChannelDesc('')
      loadData()
    } catch { }
  }

  const getOtherParticipant = (conv: Conversation) => {
    return conv.participants?.find(p => p.id !== user?.id) ?? conv.participants?.[0]
  }

  const filteredConvs = conversations.filter(c => {
    const other = getOtherParticipant(c)
    return other?.name?.toLowerCase().includes(search.toLowerCase())
  })

  const filteredChans = channels.filter(c =>
    c.name.toLowerCase().includes(search.toLowerCase())
  )

  const activeMessages = activeConv ? messages : channelMessages
  const activeSender = (m: DirectMessage | ChannelMessage) => m.sender?.id === user?.id

  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');
        @keyframes fadeIn { from{opacity:0} to{opacity:1} }
        @keyframes fadeUp { from{opacity:0;transform:translateY(8px)} to{opacity:1;transform:translateY(0)} }
        @keyframes spin   { to{transform:rotate(360deg)} }
        .spin { animation:spin 1s linear infinite; }

        .chat-root {
          font-family:'Plus Jakarta Sans',sans-serif;
          display:flex; height:calc(100vh - 80px);
          background:#fff; border-radius:20px;
          border:.5px solid rgba(29,53,40,.08);
          overflow:hidden; animation:fadeIn .3s ease;
        }

        /* Sidebar */
        .chat-sidebar {
          width:280px; flex-shrink:0;
          border-right:.5px solid rgba(29,53,40,.08);
          display:flex; flex-direction:column;
          background:#fafcfa;
        }

        .chat-sidebar-hdr {
          padding:18px 16px 12px;
          border-bottom:.5px solid rgba(29,53,40,.07);
        }
        .chat-sidebar-title {
          font-size:15px; font-weight:800; color:#1d3528;
          margin-bottom:10px;
        }

        .chat-search {
          display:flex; align-items:center; gap:8px;
          background:#fff; border:.5px solid rgba(29,53,40,.12);
          border-radius:9px; padding:8px 12px;
        }
        .chat-search input {
          border:none; outline:none; font-size:12px;
          font-family:'Plus Jakarta Sans',sans-serif;
          color:#1d3528; background:transparent; width:100%;
        }
        .chat-search input::placeholder { color:#9aab9f; }

        .chat-tabs {
          display:flex; gap:4px; padding:10px 12px 0;
        }
        .chat-tab {
          flex:1; padding:6px 0; border-radius:8px;
          border:none; background:none; cursor:pointer;
          font-size:11px; font-weight:600; color:#9aab9f;
          font-family:'Plus Jakarta Sans',sans-serif;
          display:flex; align-items:center; justify-content:center; gap:5px;
          transition:all .15s;
        }
        .chat-tab.on {
          background:rgba(29,53,40,.08); color:#1d3528;
        }

        .chat-list { flex:1; overflow-y:auto; padding:8px; }

        .chat-item {
          display:flex; align-items:center; gap:10px;
          padding:10px 10px; border-radius:11px; cursor:pointer;
          transition:background .15s; margin-bottom:2px;
        }
        .chat-item:hover { background:rgba(29,53,40,.05); }
        .chat-item.active { background:rgba(29,53,40,.09); }

        .chat-av {
          width:38px; height:38px; border-radius:50%; flex-shrink:0;
          display:flex; align-items:center; justify-content:center;
          font-size:14px; font-weight:800;
        }
        .chat-av-ch {
          width:38px; height:38px; border-radius:10px; flex-shrink:0;
          display:flex; align-items:center; justify-content:center;
          font-size:14px; font-weight:800;
        }

        .chat-item-name  { font-size:13px; font-weight:700; color:#1d3528; }
        .chat-item-last  { font-size:11px; color:#9aab9f; margin-top:1px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:160px; }

        .chat-item-new-btn {
          width:100%; display:flex; align-items:center; gap:8px;
          padding:10px 10px; border-radius:11px; cursor:pointer;
          border:none; background:none; font-family:'Plus Jakarta Sans',sans-serif;
          font-size:12px; font-weight:600; color:#9aab9f;
          transition:all .15s; margin-top:4px;
        }
        .chat-item-new-btn:hover { background:rgba(29,53,40,.05); color:#1d3528; }

        /* Main */
        .chat-main { flex:1; display:flex; flex-direction:column; }

        .chat-main-hdr {
          padding:16px 20px; border-bottom:.5px solid rgba(29,53,40,.07);
          display:flex; align-items:center; gap:12px;
          background:#fff;
        }
        .chat-main-name  { font-size:15px; font-weight:800; color:#1d3528; }
        .chat-main-sub   { font-size:11px; color:#9aab9f; }

        .chat-messages {
          flex:1; overflow-y:auto; padding:20px;
          display:flex; flex-direction:column; gap:12px;
          background:#f7faf7;
        }

        .chat-bubble-wrap {
          display:flex; align-items:flex-end; gap:8px;
          animation:fadeUp .2s ease;
        }
        .chat-bubble-wrap.me { flex-direction:row-reverse; }

        .chat-bubble-av {
          width:28px; height:28px; border-radius:50%; flex-shrink:0;
          display:flex; align-items:center; justify-content:center;
          font-size:11px; font-weight:800;
        }

        .chat-bubble {
          max-width:65%; padding:10px 14px; border-radius:16px;
          font-size:13px; line-height:1.5; word-break:break-word;
        }
        .chat-bubble.them {
          background:#fff; color:#1d3528;
          border-bottom-left-radius:4px;
          box-shadow:0 1px 4px rgba(0,0,0,.06);
        }
        .chat-bubble.me {
          color:#fff;
          border-bottom-right-radius:4px;
        }
        .chat-bubble-time {
          font-size:10px; color:#9aab9f; margin-top:3px;
          text-align:right;
        }

        .chat-empty {
          flex:1; display:flex; flex-direction:column;
          align-items:center; justify-content:center;
          color:#9aab9f; font-size:13px; gap:10px;
        }

        /* Input */
        .chat-input-bar {
          padding:12px 16px; border-top:.5px solid rgba(29,53,40,.07);
          display:flex; align-items:center; gap:10px;
          background:#fff;
        }
        .chat-input {
          flex:1; border:.5px solid rgba(29,53,40,.12); border-radius:22px;
          padding:10px 16px; font-size:13px; color:#1d3528;
          font-family:'Plus Jakarta Sans',sans-serif; outline:none;
          background:#fafcfa; transition:border-color .2s;
          resize:none; height:42px; line-height:1.4;
        }
        .chat-input:focus { border-color:#1d3528; background:#fff; }
        .chat-send {
          width:42px; height:42px; border-radius:50%; border:none;
          display:flex; align-items:center; justify-content:center;
          cursor:pointer; transition:opacity .2s, transform .2s;
          flex-shrink:0;
        }
        .chat-send:hover:not(:disabled) { opacity:.85; transform:scale(1.05); }
        .chat-send:disabled { opacity:.4; cursor:not-allowed; }

        /* New channel modal */
        .chat-overlay {
          position:fixed; inset:0; background:rgba(0,0,0,.4);
          display:flex; align-items:center; justify-content:center;
          z-index:200; animation:fadeIn .2s ease;
        }
        .chat-nc-modal {
          background:#fff; border-radius:18px; width:100%; max-width:400px;
          padding:24px; box-shadow:0 20px 60px rgba(0,0,0,.2);
        }
        .chat-nc-title { font-size:16px; font-weight:800; color:#1d3528; margin-bottom:16px; }
        .chat-nc-input {
          width:100%; border:1.5px solid #e5e7eb; border-radius:10px;
          padding:10px 14px; font-size:13px; color:#1d3528;
          font-family:'Plus Jakarta Sans',sans-serif; outline:none;
          background:#fafafa; margin-bottom:10px;
          transition:border-color .2s;
        }
        .chat-nc-input:focus { border-color:#1d3528; }
        .chat-nc-input::placeholder { color:#c5c5c5; }
        .chat-nc-actions { display:flex; gap:8px; margin-top:16px; }
        .chat-nc-cancel {
          flex:1; height:40px; border-radius:10px;
          border:1.5px solid #e5e7eb; background:#fff;
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:600; color:#6b8070; cursor:pointer;
        }
        .chat-nc-save {
          flex:2; height:40px; border-radius:10px; border:none;
          font-family:'Plus Jakarta Sans',sans-serif;
          font-size:13px; font-weight:700; color:#fff; cursor:pointer;
          transition:opacity .2s;
        }
        .chat-nc-save:hover { opacity:.9; }
      `}</style>

      <div className="chat-root">

        {/* Sidebar */}
        <div className="chat-sidebar">
          <div className="chat-sidebar-hdr">
            <div className="chat-sidebar-title">Mensajes</div>
            <div className="chat-search">
              <Search size={13} color="#9aab9f" />
              <input placeholder="Buscar..." value={search} onChange={e => setSearch(e.target.value)} />
            </div>
          </div>

          <div className="chat-tabs">
            <button className={`chat-tab${tab === 'direct' ? ' on' : ''}`} onClick={() => setTab('direct')}>
              <MessageSquare size={13} /> Directos
            </button>
            <button className={`chat-tab${tab === 'channels' ? ' on' : ''}`} onClick={() => setTab('channels')}>
              <Hash size={13} /> Canales
            </button>
          </div>

          <div className="chat-list">
            {loading ? (
              <div style={{ padding: 20, textAlign: 'center', color: '#9aab9f', fontSize: 12 }}>Cargando...</div>
            ) : tab === 'direct' ? (
              filteredConvs.length === 0 ? (
                <div style={{ padding: 20, textAlign: 'center', color: '#9aab9f', fontSize: 12 }}>
                  Sin conversaciones aún
                </div>
              ) : filteredConvs.map(conv => {
                const other = getOtherParticipant(conv)
                return (
                  <div
                    key={conv.id}
                    className={`chat-item${activeConv?.id === conv.id ? ' active' : ''}`}
                    onClick={() => openConversation(conv)}
                  >
                    <div className="chat-av" style={{ background: `${secondary}20`, color: secondary }}>
                      {other?.name?.[0] ?? '?'}
                    </div>
                    <div style={{ flex: 1, minWidth: 0 }}>
                      <div className="chat-item-name">{other?.name ?? 'Usuario'}</div>
                      <div className="chat-item-last">{conv.last_message?.content ?? 'Sin mensajes'}</div>
                    </div>
                  </div>
                )
              })
            ) : (
              <>
                {filteredChans.map(chan => (
                  <div
                    key={chan.id}
                    className={`chat-item${activeChannel?.id === chan.id ? ' active' : ''}`}
                    onClick={() => openChannel(chan)}
                  >
                    <div className="chat-av-ch" style={{ background: `${primary}15`, color: primary }}>
                      <Hash size={16} />
                    </div>
                    <div style={{ flex: 1, minWidth: 0 }}>
                      <div className="chat-item-name">{chan.name}</div>
                      <div className="chat-item-last">{chan.description ?? 'Canal institucional'}</div>
                    </div>
                  </div>
                ))}
                <button className="chat-item-new-btn" onClick={() => setShowNewChannel(true)}>
                  <Plus size={14} /> Nuevo canal
                </button>
              </>
            )}
          </div>
        </div>

        {/* Main */}
        <div className="chat-main">
          {!activeConv && !activeChannel ? (
            <div className="chat-empty">
              <MessageSquare size={40} color="#d1d9d4" />
              <div>Selecciona una conversación</div>
            </div>
          ) : (
            <>
              <div className="chat-main-hdr">
                {activeConv ? (
                  <>
                    <div className="chat-av" style={{ width: 36, height: 36, borderRadius: '50%', background: `${secondary}20`, color: secondary, display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 800, fontSize: 14 }}>
                      {getOtherParticipant(activeConv)?.name?.[0] ?? '?'}
                    </div>
                    <div>
                      <div className="chat-main-name">{getOtherParticipant(activeConv)?.name ?? 'Usuario'}</div>
                      <div className="chat-main-sub">Mensaje directo</div>
                    </div>
                  </>
                ) : (
                  <>
                    <div style={{ width: 36, height: 36, borderRadius: 10, background: `${primary}15`, color: primary, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                      <Hash size={16} />
                    </div>
                    <div>
                      <div className="chat-main-name">#{activeChannel?.name}</div>
                      <div className="chat-main-sub">{activeChannel?.description ?? 'Canal institucional'}</div>
                    </div>
                  </>
                )}
              </div>

              <div className="chat-messages">
                {activeMessages.length === 0 ? (
                  <div style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center', color: '#9aab9f', fontSize: 13 }}>
                    Sin mensajes aún. ¡Sé el primero en escribir!
                  </div>
                ) : (activeMessages as (DirectMessage | ChannelMessage)[]).map(m => {
                  const isMe = activeSender(m as DirectMessage)
                  return (
                    <div key={m.id} className={`chat-bubble-wrap${isMe ? ' me' : ''}`}>
                      {!isMe && (
                        <div className="chat-bubble-av" style={{ background: `${secondary}20`, color: secondary }}>
                          {m.sender?.name?.[0] ?? '?'}
                        </div>
                      )}
                      <div>
                        {!isMe && <div style={{ fontSize: 10, color: '#9aab9f', marginBottom: 3, fontWeight: 600 }}>{m.sender?.name}</div>}
                        <div className="chat-bubble" style={isMe ? { background: primary } : {}}>
                          {m.content}
                        </div>
                        <div className="chat-bubble-time">
                          {new Date(m.created_at).toLocaleTimeString('es-CO', { hour: '2-digit', minute: '2-digit' })}
                        </div>
                      </div>
                    </div>
                  )
                })}
                <div ref={bottomRef} />
              </div>

              <div className="chat-input-bar">
                <input
                  className="chat-input"
                  placeholder="Escribe un mensaje..."
                  value={newMsg}
                  onChange={e => setNewMsg(e.target.value)}
                  onKeyDown={e => { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); sendMessage() } }}
                />
                <button
                  className="chat-send"
                  style={{ background: primary }}
                  disabled={!newMsg.trim() || sending}
                  onClick={sendMessage}
                >
                  {sending
                    ? <Loader2 size={16} color="#fff" className="spin" />
                    : <Send size={16} color="#fff" />
                  }
                </button>
              </div>
            </>
          )}
        </div>
      </div>

      {showNewChannel && (
        <div className="chat-overlay" onClick={e => { if (e.target === e.currentTarget) setShowNewChannel(false) }}>
          <div className="chat-nc-modal">
            <div className="chat-nc-title">Nuevo canal</div>
            <input className="chat-nc-input" placeholder="Nombre del canal" value={newChannelName} onChange={e => setNewChannelName(e.target.value)} />
            <input className="chat-nc-input" placeholder="Descripción (opcional)" value={newChannelDesc} onChange={e => setNewChannelDesc(e.target.value)} />
            <div className="chat-nc-actions">
              <button className="chat-nc-cancel" onClick={() => setShowNewChannel(false)}>Cancelar</button>
              <button className="chat-nc-save" style={{ background: primary }} onClick={createChannel}>Crear canal</button>
            </div>
          </div>
        </div>
      )}
    </>
  )
}