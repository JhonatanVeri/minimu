# MINIMU — Plataforma de Gestión Académica Multi-Tenant

> Sistema SaaS para instituciones educativas colombianas.  
> Monorepo con backend Django, frontend web Next.js y app móvil Flutter.

---

## ¿Qué es?

MINIMU permite a múltiples instituciones educativas gestionar sus procesos académicos
desde una sola plataforma. Cada institución es un tenant aislado con su propio espacio
de datos. Rectores, docentes, estudiantes y padres acceden a módulos diferenciados
según su rol.

---

## Estructura del monorepo

```
minimu/
├── backend/           # API REST — Django 5 + DRF + PostgreSQL
├── frontend-web/      # Cliente web — Next.js 16 + React 19 + TypeScript
├── frontend-app/      # App móvil y web — Flutter 3.41 + Dart 3.11
├── prototypes/        # Prototipos HTML/CSS iniciales del diseño
└── .github/
    └── workflows/
        ├── backend.yml        # CI: lint + tests Django
        ├── frontend-web.yml   # CI: lint + type-check + build Next.js
        ├── frontend-app.yml   # CI: analyze + test + build Flutter
        └── monorepo.yml       # CI: status unificado del monorepo
```

---

## Stack tecnológico

| Capa | Tecnología |
|---|---|
| API REST | Python 3.12 · Django 5 · Django REST Framework |
| Autenticación | SimpleJWT · OTP por correo · BCrypt |
| Base de datos | PostgreSQL 16 (esquema en `schema.sql`; migraciones de Django solo en `accounts` y `support`) |
| Frontend web | Next.js 16.2 · React 19 · TypeScript · Tailwind CSS |
| App multiplataforma | Flutter 3.41.7 · Dart 3.11.5 · Riverpod · GoRouter |
| CI/CD | GitHub Actions (por proyecto, paths-filter) |

---

## Jerarquía de roles

```
SUPERADMIN > RECTOR > ADMIN > DIRECTOR > TEACHER > STUDENT / PARENT
```

---

## Inicio rápido

### Backend

```bash
cd backend
python -m venv venv
venv\Scripts\activate          # Windows
pip install -r requirements.txt
# Aplicar schema en PostgreSQL:
psql -U minimu_user -d minimu_db -f schema.sql
cp .env.example .env           # editar con tus valores (en Windows: copy)
python manage.py runserver
```

> API docs: `http://localhost:8000/api/docs/`

### Frontend Web

```bash
cd frontend-web
npm install
npm run dev
```

> App: `http://localhost:3000`

### App Flutter

```bash
cd frontend-app
flutter pub get
flutter run -d chrome
```

> Por defecto apunta a `http://localhost:8000/api`.  
> Para Android Emulator: `--dart-define=API_BASE_URL=http://10.0.2.2:8000/api`

---

## CI/CD — GitHub Actions

Cada workflow se activa **solo** cuando hay cambios en su carpeta (`paths` filter):

| Workflow | Carpeta | Jobs |
|---|---|---|
| `backend.yml` | `backend/**` | flake8 → pytest (con PostgreSQL) |
| `frontend-web.yml` | `frontend-web/**` | eslint → tsc → next build |
| `frontend-app.yml` | `frontend-app/**` | flutter analyze → test → build web |
| `monorepo.yml` | `**` | resumen de estado de los 3 proyectos |

---

## Módulos principales

| Módulo | Backend | Web | App |
|---|---|---|---|
| Autenticación + 2FA | ✅ | ✅ | ✅ |
| Gestión de instituciones | ✅ | ✅ | ✅ |
| Onboarding de colegios | ✅ | ✅ | ✅ |
| Módulo académico | ✅ | ✅ | ✅ |
| Matrícula de estudiantes | ✅ | ✅ | ✅ |
| Calificaciones | ✅ | ✅ | ✅ |
| LMS (actividades y entregas) | ✅ | ✅ | ✅ |
| Chat institucional | ✅ | ✅ | ✅ |
| Calendario | ✅ | ✅ | ✅ |
| Analytics y reportes | ✅ | ✅ | ✅ |
| Notificaciones | ✅ | ✅ | ✅ |
| Soporte técnico | ✅ | ✅ | ✅ |

---

## Autor y contacto

**Jhonatan Felipe Vera Rico**  
Correo: jhonatanfelipeverarico@gmail.com  
Creado: 2026-05-25
