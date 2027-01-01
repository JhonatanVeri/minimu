'use client'

import { useState } from 'react'
import { Pencil, Trash2 } from 'lucide-react'

interface Field {
  key: string
  label: string
  value: string
  options?: { value: string; label: string }[]
}

const button = { padding: '6px 10px', borderRadius: 8, border: '1px solid #d5e0d1', background: '#fff', color: '#1d3528', fontSize: 12, fontWeight: 700, cursor: 'pointer' }

/** Editar en la misma fila y, si se pasa `onDelete`, borrar con confirmación. */
export function RowEditor({ label, fields, onSave, onDelete }: {
  label: string
  fields: Field[]
  onSave: (values: Record<string, string>) => Promise<void>
  onDelete?: () => Promise<void>
}) {
  const [values, setValues] = useState<Record<string, string> | null>(null)
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)

  const run = async (action: () => Promise<void>) => {
    setBusy(true); setError('')
    try {
      await action()
      setValues(null)
    } catch (err) {
      const data = (err as { response?: { data?: { error?: string } } }).response?.data
      setError(data?.error ?? 'No se pudo guardar')
    } finally { setBusy(false) }
  }

  return (
    <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6, justifyContent: 'flex-end', alignItems: 'center' }}>
      {error && <span role="alert" style={{ color: '#a01d12', fontSize: 12 }}>{error}</span>}
      {values ? (
        <form style={{ display: 'contents' }} onSubmit={(e) => { e.preventDefault(); void run(() => onSave(values)) }}>
          {fields.map((f) => f.options ? (
            <select key={f.key} aria-label={f.label} value={values[f.key]} style={button}
              onChange={(e) => setValues({ ...values, [f.key]: e.target.value })}>
              <option value="">Sin cambios: {f.label.toLowerCase()}</option>
              {f.options.map((o) => <option key={o.value} value={o.value}>{o.label}</option>)}
            </select>
          ) : (
            <input key={f.key} aria-label={f.label} value={values[f.key]} required style={{ ...button, fontWeight: 400, cursor: 'text' }}
              onChange={(e) => setValues({ ...values, [f.key]: e.target.value })} />
          ))}
          <button type="submit" disabled={busy} style={button}>Guardar</button>
          <button type="button" onClick={() => { setValues(null); setError('') }} style={button}>Cancelar</button>
        </form>
      ) : (
        <>
          <button type="button" aria-label={`Editar ${label}`} style={button}
            onClick={() => setValues(Object.fromEntries(fields.map((f) => [f.key, f.value])))}>
            <Pencil size={13} aria-hidden />
          </button>
          {onDelete && (
            <button type="button" aria-label={`Borrar ${label}`} disabled={busy} style={{ ...button, color: '#a01d12' }}
              onClick={() => { if (window.confirm(`¿Borrar ${label}?`)) void run(onDelete) }}>
              <Trash2 size={13} aria-hidden />
            </button>
          )}
        </>
      )}
    </div>
  )
}
