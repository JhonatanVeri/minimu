# MINIMU — Backend API

> Sistema de Gestión Académica Multi-Tenant para instituciones educativas colombianas.  
> Construido con Django REST Framework; cada institución es un tenant aislado.

---

## ¿Qué es?

MINIMU permite a múltiples instituciones educativas gestionar sus procesos académicos
(matrículas, períodos, calificaciones, LMS, chat, calendario y notificaciones) desde
una sola plataforma SaaS. El aislamiento de datos se garantiza a nivel de aplicación:
cada recurso lleva una FK `institution` y las vistas filtran por ella.

## Tecnologías principales

| Capa | Tecnología |
|---|---|
| Lenguaje | Python 3.12 |
| Framework web | Django 5.x + Django REST Framework |
| Autenticación | SimpleJWT (tokens Bearer) + OTP por correo |
| Hash de contraseñas | BCrypt (bcrypt + PBKDF2 como fallback) |
| Base de datos | PostgreSQL 16 |
| Esquema de DB | `schema.sql` (sin migraciones Django) |
| Documentación API | drf-spectacular (Swagger + ReDoc) |
| CORS | django-cors-headers |
| Variables de entorno | django-environ |
| Servidor producción | Gunicorn (2 workers × 2 threads) |

## Estructura del proyecto

```
academic_system/
├── config/               # Ajustes globales: settings, urls, permisos, exception handler
├── accounts/             # Usuarios, autenticación JWT, OTP 2FA, recuperación de contraseña
├── institutions/         # Modelo Institution, AcademicConfig, StaffMembership
├── academic/             # Períodos, grados, grupos, materias, cursos
├── students/             # Matrícula de estudiantes, relación padre-hijo
├── grades/               # Registro de calificaciones por actividad
├── lms/                  # Módulo de aprendizaje: actividades, entregas, recursos
├── chat/                 # Mensajería interna entre usuarios
├── calendar_app/         # Eventos institucionales y académicos
├── analytics/            # Reportes de rendimiento por grupo/período
├── notifications/        # Notificaciones en tiempo real
├── requests_app/         # Solicitudes de registro de nuevas instituciones
├── support/              # Tickets de soporte
├── schema.sql            # Definición completa de tablas, triggers y constraints
└── .env                  # Variables de entorno (no versionar en producción)
```

## Requisitos previos

- Python 3.11+
- PostgreSQL 16+
- pip / virtualenv

## Instalación

```bash
# 1. Clonar y entrar al proyecto
cd academic_system

# 2. Crear y activar entorno virtual (Windows)
python -m venv venv
venv\Scripts\activate

# 3. Instalar dependencias
pip install -r requirements.txt

# 4. Crear la base de datos en PostgreSQL
psql -U postgres -c "CREATE USER minimu_user WITH PASSWORD '123456';"
psql -U postgres -c "CREATE DATABASE minimu_db OWNER minimu_user;"

# 5. Aplicar el esquema
psql -U minimu_user -d minimu_db -f schema.sql

# 6. Copiar variables de entorno
cp .env.example .env   # editar con tus valores

# 7. Crear las tablas propias de Django (sesiones y lista negra de tokens)
python manage.py migrate --fake-initial

# 8. Crear superusuario
python manage.py createsuperuser

# 9. Levantar el servidor
python manage.py runserver
```

> **⚠️ Importante:** Este proyecto NO usa migraciones de Django. Todos los modelos tienen
> `managed = False`. El esquema de la base de datos vive en `schema.sql`; los cambios sobre una
> base ya creada están en `sql/`. `migrate` solo crea las tablas propias de Django. Nunca ejecutes
> `makemigrations` para alterar las del proyecto.

## Variables de entorno

| Variable | Descripción | Requerida |
|---|---|---|
| `SECRET_KEY` | Clave secreta de Django | ✅ |
| `DEBUG` | Modo debug (`True` / `False`) | ✅ |
| `ALLOWED_HOSTS` | Hosts permitidos separados por coma | ✅ |
| `DB_NAME` | Nombre de la base de datos | ✅ |
| `DB_USER` | Usuario de PostgreSQL | ✅ |
| `DB_PASSWORD` | Contraseña del usuario | ✅ |
| `DB_HOST` | Host de PostgreSQL (default: `localhost`) | ❌ |
| `DB_PORT` | Puerto de PostgreSQL (default: `5432`) | ❌ |
| `JWT_ACCESS_TOKEN_LIFETIME_MINUTES` | Vida del access token en minutos (default: 60) | ❌ |
| `JWT_REFRESH_TOKEN_LIFETIME_DAYS` | Vida del refresh token en días (default: 7) | ❌ |
| `FRONTEND_URL` | URL de la web para los enlaces de los correos (default: `http://localhost:3000`; obligatoria en producción) | ❌ |
| `CORS_ALLOWED_ORIGINS` | Orígenes web permitidos, separados por coma (default: `FRONTEND_URL`; con `DEBUG=True` se permite cualquiera) | ❌ |
| `DJANGO_SETTINGS_MODULE` | `config.settings_prod` en producción (HTTPS obligatorio). El `Dockerfile` y el `Procfile` ya la definen | ❌ |
| `NUM_PROXIES` | Proxies delante de la API, para limitar peticiones por la IP real | ❌ |
| `THROTTLE_ANON`, `THROTTLE_USER`, `THROTTLE_LOGIN`, `THROTTLE_PASSWORD_RESET`, `THROTTLE_PUBLIC_FORM` | Límites de peticiones, p. ej. `40/min` | ❌ |

## Tarea diaria

`python manage.py marcar_no_entregadas` marca las actividades calificables que cerraron sin entrega y
actualiza el riesgo académico. Prográmala una vez al día (cron o el programador de tu plataforma).

## Cómo correr el proyecto

```bash
# Desarrollo
python manage.py runserver

# Producción (Gunicorn)
gunicorn config.wsgi:application --workers 2 --threads 2 --bind 0.0.0.0:8000
```

## API / Endpoints principales

| Método | Ruta | Descripción | Auth |
|---|---|---|---|
| `POST` | `/api/auth/login/` | Login con email/contraseña | ❌ |
| `POST` | `/api/auth/2fa/verify/` | Verificar código OTP de 2FA | ❌ |
| `POST` | `/api/auth/refresh/` | Renovar access token | ❌ |
| `POST` | `/api/auth/logout/` | Cerrar sesión (blacklist token) | ✅ |
| `POST` | `/api/auth/password/reset/` | Solicitar enlace de recuperación | ❌ |
| `POST` | `/api/auth/password/confirm/` | Confirmar nueva contraseña con token | ❌ |
| `GET/POST` | `/api/institutions/` | Listar / crear instituciones | ✅ SUPERADMIN |
| `GET/PATCH` | `/api/institutions/<id>/` | Detalle / actualizar institución | ✅ |
| `GET/POST` | `/api/institutions/staff/` | Personal de la institución | ✅ |
| `GET/POST` | `/api/academic/periods/` | Períodos académicos | ✅ |
| `GET/POST` | `/api/academic/grades/` | Grados (niveles escolares) | ✅ |
| `GET/POST` | `/api/academic/groups/` | Grupos por grado | ✅ |
| `GET/POST` | `/api/academic/courses/` | Cursos (materia × grupo) | ✅ |
| `GET/POST` | `/api/students/` | Estudiantes matriculados | ✅ |
| `GET` | `/api/students/my-children/` | Hijos vinculados (rol PARENT) | ✅ PARENT |
| `GET/POST` | `/api/grades/` | Calificaciones | ✅ |
| `GET/POST` | `/api/lms/activities/` | Actividades del LMS | ✅ |
| `GET/POST` | `/api/calendar/events/` | Eventos del calendario | ✅ |
| `GET` | `/api/analytics/groups/` | Promedios por grupo | ✅ |
| `GET/POST` | `/api/notifications/` | Notificaciones del usuario | ✅ |
| `POST` | `/api/solicitudes/` | Solicitud de nueva institución | ❌ |
| `PATCH` | `/api/solicitudes/<id>/review/` | Aprobar / rechazar solicitud | ✅ SUPERADMIN |
| `GET` | `/api/docs/` | Swagger UI | ❌ |
| `GET` | `/api/redoc/` | ReDoc | ❌ |

## Flujo de autenticación

```
POST /api/auth/login/
  ├── Sin 2FA  → { access, refresh, user }
  └── Con 2FA  → { requires_2fa: true, user_id, email_hint, retry_after }
                      ↓
              POST /api/auth/2fa/verify/
                      ↓
              { access, refresh, user }
```

El RECTOR siempre tiene `requires_2fa = True`.  
Los tokens JWT incluyen claims adicionales: `role`, `name`, `email`.

## Jerarquía de roles

```
SUPERADMIN > RECTOR > ADMIN > DIRECTOR > TEACHER > STUDENT / PARENT
```

Las clases de permiso (`IsSuperAdmin`, `IsRector`, `IsTeacher`, etc.) están en
`config/permissions.py` y se aplican por vista.

## Autor y contacto

**Jhonatan Felipe Vera Rico**  
Correo: jhonatanfelipeverarico@gmail.com  
Creado: 2026-05-25
