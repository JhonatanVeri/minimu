export default function AuthLayout({
  children,
}: {
  children: React.ReactNode
}) {
  // El fondo (mesh glass) viene del body; cada pantalla usa <AuthShell>.
  return <>{children}</>
}
