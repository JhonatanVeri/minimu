'use client'

import { useCallback, useEffect, useState } from 'react'
import { useLocale, useTranslations } from 'next-intl'
import { useAuthStore } from '@/stores/auth.store'
import { apiClient } from '@/lib/api/client'
import { gradeScale } from '@/lib/api/shapes'
import { asList } from '@/lib/dashboard/helpers'
import { ActivityPanel, type Activity, type Submission } from '@/components/student/activity-panel'
import { ClipboardList, ChevronDown, Search, Clock, CheckCircle, AlertCircle, XCircle, MessageSquare } from 'lucide-react'

const STATUS_INFO = {
  PENDING:   { color: '#f59e0b', bg: '#fffbeb', icon: Clock        },
  SUBMITTED: { color: '#3b82f6', bg: '#eff6ff', icon: CheckCircle  },
  GRADED:    { color: '#22c55e', bg: '#f0fdf4', icon: CheckCircle  },
  LATE:      { color: '#f97316', bg: '#fff7ed', icon: AlertCircle  },
  MISSING:   { color: '#ef4444', bg: '#fef2f2', icon: XCircle      },
}

export default function EstudianteActividades() {
  const t = useTranslations('studentActivities')
  const locale = useLocale()
  const { user, institution } = useAuthStore()
  const [activities,  setActivities]  = useState<Activity[]>([])
  const [submissions, setSubmissions] = useState<Submission[]>([])
  const [openId,      setOpenId]      = useState<string | null>(null)
  const [loading,     setLoading]     = useState(true)
  const [failed,      setFailed]      = useState(false)
  const [search,      setSearch]      = useState('')
  const [filterStatus, setFilterStatus] = useState('')

  const load = useCallback(async () => {
    if (!user?.id || !institution?.id) { setLoading(false); return }
    try {
      const [act, sub] = await Promise.all([
        apiClient.get('/lms/activities/'),
        apiClient.get(`/lms/submissions/?student_id=${user.id}&institution_id=${institution.id}`),
      ])
      setActivities(asList<Activity>(act.data))
      setSubmissions(asList<Submission>(sub.data))
      setFailed(false)
    } catch { setFailed(true) } finally { setLoading(false) }
  }, [user, institution])

  useEffect(() => { load() }, [load])

  // Una fila por actividad visible, más las entregas de semanas que ya no se muestran
  const byActivity = new Map(submissions.map(s => [s.activity, s]))
  const rows = [
    ...activities.map(a => ({
      id: a.id, activity: a, submission: byActivity.get(a.id),
      title: a.title, course: a.course_name, closes: a.closes_at,
    })),
    ...submissions.filter(s => !activities.some(a => a.id === s.activity)).map(s => ({
      id: s.id, activity: undefined, submission: s,
      title: s.activity_title, course: s.course_name, closes: s.activity_closes_at,
    })),
  ].map(r => ({
    ...r,
    // En los foros se participa publicando: no hay entrega pendiente
    status: r.submission?.status ?? (r.activity?.type === 'FORUM' ? null : 'PENDING' as const),
  }))

  const filtered = rows.filter(r => {
    const matchSearch = r.title.toLowerCase().includes(search.toLowerCase()) ||
      r.course.toLowerCase().includes(search.toLowerCase())
    return matchSearch && (!filterStatus || r.status === filterStatus)
  })

  const counts = {
    total:     rows.length,
    pending:   rows.filter(r => r.status === 'PENDING').length,
    graded:    rows.filter(r => r.status === 'GRADED').length,
    missing:   rows.filter(r => r.status === 'MISSING').length,
  }

  const isOverdue = (due: string) => new Date(due) < new Date()
  const open = rows.find(r => r.id === openId)

  return (
    <>
      <style>{`
        @keyframes fadeUp  { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }
        @keyframes skPulse { 0%,100%{opacity:1} 50%{opacity:.4} }
        .sk { background:rgba(29,53,40,.07); border-radius:8px; animation:skPulse 1.5s ease-in-out infinite; }

        .ea { font-family:'Plus Jakarta Sans',sans-serif; animation:fadeUp .3s ease both; }

        .ea-header { margin-bottom:24px; }
        .ea-title  { font-size:22px; font-weight:800; color:#1d3528; }
        .ea-sub    { font-size:12px; color:#6b8070; margin-top:3px; }

        .ea-stats {
          display:grid; grid-template-columns:repeat(4,1fr);
          gap:12px; margin-bottom:18px;
          animation:fadeUp .3s .04s ease both;
        }
        .ea-stat {
          background:#fff; border-radius:14px;
          border:.5px solid rgba(29,53,40,.07);
          padding:14px 18px;
          display:flex; align-items:center; gap:12px;
        }
        .ea-stat-ico {
          width:36px; height:36px; border-radius:10px;
          display:flex; align-items:center; justify-content:center;
          flex-shrink:0;
        }
        .ea-stat-val   { font-size:20px; font-weight:800; color:#1d3528; line-height:1; }
        .ea-stat-label { font-size:10px; color:#6b8070; margin-top:3px; font-weight:600; }

        .ea-toolbar {
          display:flex; gap:10px; margin-bottom:16px;
          animation:fadeUp .3s .07s ease both; flex-wrap:wrap;
        }
        .ea-search {
          display:flex; align-items:center; gap:8px;
          background:#fff; border:.5px solid rgba(29,53,40,.12);
          border-radius:11px; padding:10px 14px; flex:1; min-width:180px;
        }
        .ea-search:focus-within { border-color:#1d3528; }
        .ea-search input {
          border:none; outline:none; font-size:13px;
          font-family:'Plus Jakarta Sans',sans-serif;
          color:#1d3528; background:transparent; width:100%;
        }
        .ea-search input::placeholder { color:#9aab9f; }

        .ea-sel-wrap { position:relative; }
        .ea-sel-wrap .chev {
          position:absolute; right:10px; top:50%;
          transform:translateY(-50%); pointer-events:none; color:#9aab9f;
        }
        .ea-sel {
          appearance:none; border:.5px solid rgba(29,53,40,.12);
          border-radius:11px; padding:10px 32px 10px 14px;
          font-size:12px; font-weight:600; color:#1d3528;
          background:#fff; cursor:pointer; outline:none;
          font-family:'Plus Jakarta Sans',sans-serif;
        }

        .ea-list {
          display:flex; flex-direction:column; gap:10px;
          animation:fadeUp .3s .1s ease both;
        }

        .ea-card {
          background:#fff; border-radius:14px;
          border:.5px solid rgba(29,53,40,.07);
          padding:16px 20px;
          display:flex; align-items:center; gap:16px;
          transition:box-shadow .2s;
        }
        .ea-card:hover { box-shadow:0 4px 16px rgba(29,53,40,.08); }

        .ea-card-ico {
          width:42px; height:42px; border-radius:11px;
          display:flex; align-items:center; justify-content:center;
          flex-shrink:0;
        }

        .ea-card-title   { font-size:14px; font-weight:700; color:#1d3528; }
        .ea-card-subject { font-size:12px; color:#6b8070; margin-top:2px; }
        .ea-card-due {
          font-size:11px; margin-top:4px; font-weight:600;
          display:flex; align-items:center; gap:4px;
        }

        .ea-badge {
          display:inline-flex; align-items:center; gap:5px;
          padding:4px 10px; border-radius:20px;
          font-size:11px; font-weight:700; flex-shrink:0;
        }

        .ea-score {
          font-size:18px; font-weight:800; text-align:right;
          flex-shrink:0; min-width:50px;
        }

        .ea-empty {
          padding:60px 20px; text-align:center;
          color:#9aab9f; font-size:13px;
          background:#fff; border-radius:16px;
          border:.5px solid rgba(29,53,40,.07);
          display:flex; flex-direction:column; align-items:center; gap:10px;
        }
      `}</style>

      <div className="ea">
        <div className="ea-header">
          <div className="ea-title">{t('title')}</div>
          <div className="ea-sub">{t('subtitle')}</div>
        </div>

        <div className="ea-stats">
          {[
            { label: t('total'), val: counts.total,   color: '#6b8070', bg: 'rgba(29,53,40,.06)', icon: ClipboardList },
            { label: t('pending'), val: counts.pending, color: '#f59e0b', bg: '#fffbeb',            icon: Clock        },
            { label: t('gradedPlural'), val: counts.graded,  color: '#22c55e', bg: '#f0fdf4',            icon: CheckCircle  },
            { label: t('status.MISSING'),val: counts.missing, color: '#ef4444', bg: '#fef2f2',            icon: XCircle      },
          ].map(s => (
            <div key={s.label} className="ea-stat">
              <div className="ea-stat-ico" style={{ background: s.bg }}>
                <s.icon size={17} color={s.color} />
              </div>
              <div>
                {loading ? <div className="sk" style={{ width: 30, height: 22 }} /> :
                  <div className="ea-stat-val">{s.val}</div>}
                <div className="ea-stat-label">{s.label}</div>
              </div>
            </div>
          ))}
        </div>

        <div className="ea-toolbar">
          <div className="ea-search">
            <Search size={14} color="#9aab9f" />
            <input placeholder={t('search')}
              value={search} onChange={e => setSearch(e.target.value)} />
          </div>
          <div className="ea-sel-wrap">
            <select className="ea-sel" value={filterStatus}
              onChange={e => setFilterStatus(e.target.value)}>
              <option value="">{t('allStatuses')}</option>
              {Object.keys(STATUS_INFO).map(k => (
                <option key={k} value={k}>{t(`status.${k}`)}</option>
              ))}
            </select>
            <ChevronDown size={13} className="chev" />
          </div>
        </div>

        {loading ? (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
            {[1,2,3,4].map(i => <div key={i} className="sk" style={{ height: 76 }} />)}
          </div>
        ) : filtered.length === 0 ? (
          <div className="ea-empty">
            <ClipboardList size={40} color="#d1d9d4" />
            <div>{failed ? t('failed') : search || filterStatus ? t('noResults') : t('empty')}</div>
          </div>
        ) : (
          <div className="ea-list">
            {filtered.map(r => {
              const st = r.status ? STATUS_INFO[r.status] : { color: '#6b8070', bg: 'rgba(29,53,40,.06)', icon: MessageSquare }
              const overdue = r.status === 'PENDING' && isOverdue(r.closes)
              const score = r.submission?.score
              return (
                <button key={r.id} type="button" className="ea-card" disabled={!r.activity}
                  onClick={() => setOpenId(r.id)}
                  style={{ borderLeft: `3px solid ${st.color}`, textAlign: 'left', width: '100%', cursor: r.activity ? 'pointer' : 'default' }}>
                  <div className="ea-card-ico" style={{ background: st.bg }}>
                    <st.icon size={18} color={st.color} />
                  </div>
                  <div style={{ flex: 1, minWidth: 0 }}>
                    <div className="ea-card-title">{r.title}</div>
                    <div className="ea-card-subject">{r.course}</div>
                    <div className="ea-card-due" style={{ color: overdue ? '#ef4444' : '#9aab9f' }}>
                      <Clock size={11} />
                      {t('due', { date: new Date(r.closes).toLocaleDateString(locale) })}
                      {overdue && ` · ${t('overdue')}`}
                    </div>
                  </div>
                  <span className="ea-badge" style={{ color: st.color, background: st.bg }}>
                    <st.icon size={11} />
                    {r.status ? t(`status.${r.status}`) : t('forum')}
                  </span>
                  {r.status === 'GRADED' && score !== null && score !== undefined && (
                    <div className="ea-score" style={{ color: Number(score) >= gradeScale(institution).pass ? '#22c55e' : '#ef4444' }}>
                      {Number(score).toFixed(1)}
                    </div>
                  )}
                </button>
              )
            })}
          </div>
        )}
      </div>
      {open?.activity && (
        <ActivityPanel key={open.id} activity={open.activity} submission={open.submission}
          onClose={() => setOpenId(null)} onChange={load} />
      )}
    </>
  )
}