# MINIMU — Frontend Web

> Cliente web para la plataforma MINIMU.  
> Construido con Next.js 16, React 19 y TypeScript.

## Tecnologías

| Capa | Tecnología |
|---|---|
| Framework | Next.js 16.2 (App Router) |
| UI | React 19 + TypeScript |
| Estilos | Tailwind CSS 4 + shadcn/ui |
| Estado | Zustand 5 + TanStack Query 5 |
| HTTP | Axios 1.14 |
| Gráficas | Recharts 3 |

## Inicio rápido

```bash
npm install
npm run dev        # http://localhost:3000
npm run build      # build de producción
npm run lint       # ESLint
```

## Variables de entorno

```
NEXT_PUBLIC_API_URL=http://localhost:8000/api
```

## Estructura

```
app/
├── (auth)/          # Login, OTP, reset de contraseña
├── (dashboard)/     # Layout con sidebar compartido
├── (superadmin)/    # Módulos del superadmin
├── (rector)/        # Módulos del rector/admin/director
├── (docente)/       # Módulos del docente
├── (estudiante)/    # Módulos del estudiante
├── (padre)/         # Módulos del padre
└── registro/        # Onboarding de nuevas instituciones
components/          # Componentes UI reutilizables
lib/                 # Clientes API, utilidades
stores/              # Estado global Zustand
types/               # Tipos TypeScript compartidos
```

## Autor

**Jhonatan Felipe Vera Rico** — jhonatanfelipeverarico@gmail.com
