/**
 * Layout de dos paneles para las pantallas de autenticación:
 * imagen original (con overlay verde y marco redondeado) + formulario glass.
 * En móvil la imagen pasa a ser una cabecera y el formulario se superpone.
 */
import Image from 'next/image'
import { cn } from '@/lib/utils'

interface AuthShellProps {
  /** Ruta en /public. La imagen original nunca se reemplaza, solo se enmarca. */
  image: string
  imageAlt: string
  caption?: string
  imageSide?: 'left' | 'right'
  /** Alto de la cabecera móvil. */
  children: React.ReactNode
  className?: string
}

function Overlay() {
  return (
    <>
      <div
        aria-hidden
        className="absolute inset-0 bg-gradient-to-t from-[#1D3528]/85 via-[#2E5E1E]/25 to-[#2E5E1E]/10"
      />
      <div
        aria-hidden
        className="absolute inset-0 bg-[radial-gradient(60%_40%_at_90%_0%,rgba(201,168,76,0.22),transparent_70%)]"
      />
    </>
  )
}

export function AuthShell({
  image,
  imageAlt,
  caption,
  imageSide = 'left',
  children,
  className,
}: AuthShellProps) {
  return (
    <main className={cn('tw-scope min-h-dvh lg:grid lg:grid-cols-2', className)}>
      {/* Cabecera móvil */}
      <div className="relative h-52 overflow-hidden rounded-b-xl sm:h-64 lg:hidden">
        <Image src={image} alt={imageAlt} fill priority sizes="(max-width: 1023px) 100vw, 1px" className="object-cover object-[50%_18%]" />
        <Overlay />
      </div>

      {/* Panel de imagen (escritorio) */}
      <aside
        className={cn(
          'relative hidden p-4 lg:block',
          imageSide === 'right' && 'lg:order-2'
        )}
      >
        <div className="sticky top-4 h-[calc(100dvh-2rem)]">
          <div className="relative size-full overflow-hidden rounded-xl shadow-[var(--glass-shadow)]">
            <Image
              src={image}
              alt={imageAlt}
              fill
              priority
              sizes="50vw"
              className="object-cover"
            />
            <Overlay />
            {caption && (
              <div className="absolute inset-x-6 bottom-6">
                <p className="glass-subtle rounded-lg px-5 py-4 text-base font-semibold leading-snug text-white [text-shadow:0_1px_2px_rgba(0,0,0,0.4)]">
                  {caption}
                </p>
              </div>
            )}
          </div>
        </div>
      </aside>

      {/* Panel del formulario */}
      <section className="relative z-10 -mt-16 flex items-start justify-center px-4 pb-10 sm:px-8 lg:mt-0 lg:items-center lg:p-10">
        <div className="glass-strong w-full max-w-md rounded-xl p-6 sm:p-8">{children}</div>
      </section>
    </main>
  )
}
