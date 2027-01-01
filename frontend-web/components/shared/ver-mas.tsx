export const PAGE = 50

/** Aparece mientras la página venga llena: puede haber más en el servidor. */
export function VerMas({ count, limit, onMore }: { count: number; limit: number; onMore: () => void }) {
  if (count < limit) return null
  return (
    <div style={{ display: 'flex', justifyContent: 'center', padding: 12 }}>
      <button type="button" onClick={onMore} style={{ padding: '8px 18px', borderRadius: 10, border: '1px solid #d5e0d1', background: '#fff', color: '#1d3528', fontWeight: 700, fontSize: 13, cursor: 'pointer' }}>
        Ver más
      </button>
    </div>
  )
}
