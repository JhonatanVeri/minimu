'use client'

// Reemplaza el layout raíz, así que no hay traducciones ni estilos cargados
export default function GlobalError({ reset }: { error: Error; reset: () => void }) {
  return (
    <html lang="es">
      <body style={{ fontFamily: 'system-ui', display: 'grid', placeItems: 'center', minHeight: '100vh' }}>
        <div role="alert" style={{ textAlign: 'center' }}>
          <h1>Algo salió mal</h1>
          <button onClick={reset}>Reintentar</button>
        </div>
      </body>
    </html>
  )
}
