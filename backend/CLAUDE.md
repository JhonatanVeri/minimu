# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project: MINIMU

Multi-tenant academic management system (Sistema de Gestión Académica Multi-Tenant) built with Django REST Framework. Each **institution** is a tenant; users belong to institutions via `StaffMembership`.

## Commands

```bash
# Activate virtualenv (Windows)
venv\Scripts\activate

# Run development server
python manage.py runserver

# Create superuser
python manage.py createsuperuser

# Apply DB schema (schema is NOT managed by Django — apply schema.sql directly in PostgreSQL)
psql -U minimu_user -d minimu_db -f schema.sql
```

**There are no Django migrations.** All models use `managed = False`. The database schema lives in `schema.sql`. Never run `makemigrations` or `migrate` to create/alter tables — use `schema.sql` directly.

## Environment

Copy `.env` and fill in:
```
SECRET_KEY=...
DEBUG=True
DB_NAME=minimu_db
DB_USER=minimu_user
DB_PASSWORD=...
DB_HOST=localhost
DB_PORT=5432
```

## API Docs

- Swagger UI: `http://localhost:8000/api/docs/`
- ReDoc: `http://localhost:8000/api/redoc/`

## Architecture

### Authentication Flow

1. `POST /api/auth/login/` — validates email/password (bcrypt), checks account lock (5 failed attempts → 15 min lockout)
2. If `requires_2fa=True`: sends a 6-digit OTP via email, returns `{requires_2fa: true, user_id, ...}`
3. `POST /api/auth/2fa/verify/` — validates OTP from `email_otp` table, returns JWT tokens
4. JWT tokens carry `role`, `name`, and `email` claims
5. RECTOR accounts are always created with `requires_2fa=True`

`email_otp` and `password_reset_token` tables are not mapped as Django models — they are accessed via raw SQL in `accounts/views.py`.

### Role Hierarchy

Defined in `accounts/models.py` (`UserRole`) and enforced via `config/permissions.py`:

```
SUPERADMIN > RECTOR > ADMIN > DIRECTOR > TEACHER > STUDENT / PARENT
```

Permission classes (`IsSuperAdmin`, `IsRector`, `IsAdmin`, `IsDirector`, `IsTeacher`, `IsStaff`, `IsStudent`, `IsParent`, `BelongsToInstitution`) are all in `config/permissions.py` and imported per-view.

### Multi-Tenancy

Every resource model carries an `institution` FK. Data isolation is enforced at the view layer, not at the DB level, through `config/tenancy.py`: every view that reads or writes school data must use `scope(qs, user)` for querysets, `require_institution(user, id)` for an institution taken from the URL or body, and `check_tenant(user, serializer.validated_data, instance)` before saving. SUPERADMIN is unrestricted. Staff belong through active `StaffMembership`, students through `Student`, parents through their children. Teachers are further limited to the courses they teach (`taught_only`, `taught_students`). New endpoints need a case in `institutions/test_tenant_isolation.py`.

### Institution Onboarding Flow

1. Public endpoint: `POST /api/solicitudes/` — creates an `InstitutionRequest` (no auth required)
2. SUPERADMIN reviews: `PATCH /api/solicitudes/<id>/review/` — on approval, atomically creates `Institution`, `AcademicConfig`, a RECTOR `User`, and a `StaffMembership`

### Error Handling

`config/exception_handler.py` intercepts PostgreSQL-specific errors surfaced through psycopg2:
- `RAISE EXCEPTION` from PG triggers → 400 with the trigger's message
- `UniqueViolation` → 409
- `ForeignKeyViolation`, `NotNullViolation`, `CheckViolation` → 400
- `OperationalError` → 503

Business logic lives in PostgreSQL triggers/constraints defined in `schema.sql`; Django views don't duplicate those checks.

### Key Model Patterns

- All PKs are UUID (`default=uuid.uuid4`)
- All models have `managed = False` with an explicit `db_table`
- Password is stored in column `password_hash` but mapped to Django's `password` field via `db_column='password_hash'`
- All timestamps use `auto_now_add`/`auto_now`; timezone is `America/Bogota`

### URL Structure

| Prefix | App |
|---|---|
| `/api/auth/` | accounts |
| `/api/institutions/` | institutions |
| `/api/academic/` | academic |
| `/api/students/` | students |
| `/api/grades/` | grades |
| `/api/lms/` | lms |
| `/api/chat/` | chat |
| `/api/calendar/` | calendar_app |
| `/api/analytics/` | analytics |
| `/api/notifications/` | notifications |
| `/api/solicitudes/` | requests_app |

### Production

`Procfile` runs gunicorn with 2 workers × 2 threads. Static files are collected on release. `.env.prod` holds production secrets.
