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
| Frontend web | Next.js 16.5 · React 19 · TypeScript · Tailwind CSS |
| App multiplataforma | Flutter 3.41.7 · Dart 3.11.5 · Riverpod · GoRouter |
| CI/CD | GitHub Actions (por proyecto, paths-filter) |

---

## Jerarquía de roles

```
SUPERADMIN > RECTOR > ADMIN > DIRECTOR > TEACHER > STUDENT / PARENT
```

---

## Arquitectura de alto nivel

```mermaid
flowchart LR
    W["Web<br/>Next.js"] -->|"REST + JWT"| API["API<br/>Django REST Framework"]
    M["App<br/>Flutter"] -->|"REST + JWT"| API
    API --> DB[("PostgreSQL<br/>multi-institución")]
    API -->|"códigos OTP"| S["SMTP de Gmail"]
```

## Modelo entidad-relación

Solo se muestran las claves primarias y foráneas.

<details>
<summary>Instituciones, usuarios y acceso (10 tablas)</summary>

```mermaid
erDiagram
    institution {
        uuid id PK
    }
    institution_request {
        uuid id PK
        uuid reviewed_by FK
    }
    user {
        uuid id PK
    }
    staff_membership {
        uuid id PK
        uuid user_id FK
        uuid institution_id FK
    }
    totp_device {
        uuid id PK
        uuid user_id FK
    }
    email_otp {
        uuid id PK
        uuid user_id FK
    }
    password_reset_token {
        uuid id PK
        uuid user_id FK
    }
    parent {
        uuid user_id PK, FK
    }
    student {
        uuid user_id PK, FK
        uuid parent_id FK
        uuid group_id FK
        uuid grade_id FK
        uuid institution_id FK
    }
    student_import {
        uuid id PK
        uuid institution_id FK
        uuid uploaded_by FK
    }
    grade ||--o{ student : "grade_id"
    group ||--o{ student : "group_id"
    institution ||--o{ staff_membership : "institution_id"
    institution ||--o{ student : "institution_id"
    institution ||--o{ student_import : "institution_id"
    parent ||--o{ student : "parent_id"
    user |o--o{ institution_request : "reviewed_by"
    user ||--o{ email_otp : "user_id"
    user ||--o{ password_reset_token : "user_id"
    user ||--o{ staff_membership : "user_id"
    user ||--o{ student_import : "uploaded_by"
    user ||--o| parent : "user_id"
    user ||--o| student : "user_id"
    user ||--o| totp_device : "user_id"
```

</details>

<details>
<summary>Estructura académica y notas (7 tablas)</summary>

```mermaid
erDiagram
    academic_period {
        uuid id PK
        uuid institution_id FK
    }
    grade {
        uuid id PK
        uuid institution_id FK
    }
    group {
        uuid id PK
        uuid grade_id FK
        uuid institution_id FK
    }
    subject {
        uuid id PK
        uuid grade_id FK
        uuid institution_id FK
    }
    course {
        uuid id PK
        uuid subject_id FK
        uuid group_id FK
        uuid teacher_id FK
        uuid institution_id FK
        uuid academic_period_id FK
    }
    grade_record {
        uuid id PK
        uuid student_id FK
        uuid course_id FK
        uuid academic_period_id FK
        uuid institution_id FK
        uuid created_by FK
    }
    academic_config {
        uuid id PK
        uuid institution_id FK
    }
    academic_period ||--o{ course : "academic_period_id"
    academic_period ||--o{ grade_record : "academic_period_id"
    course ||--o{ grade_record : "course_id"
    grade ||--o{ group : "grade_id"
    grade ||--o{ subject : "grade_id"
    group ||--o{ course : "group_id"
    institution ||--o{ academic_period : "institution_id"
    institution ||--o{ course : "institution_id"
    institution ||--o{ grade : "institution_id"
    institution ||--o{ grade_record : "institution_id"
    institution ||--o{ group : "institution_id"
    institution ||--o{ subject : "institution_id"
    institution ||--o| academic_config : "institution_id"
    student ||--o{ grade_record : "student_id"
    subject ||--o{ course : "subject_id"
    user ||--o{ course : "teacher_id"
    user ||--o{ grade_record : "created_by"
```

</details>

<details>
<summary>Chat y notificaciones (10 tablas)</summary>

```mermaid
erDiagram
    notification_log {
        uuid id PK
        uuid institution_id FK
        uuid recipient_id FK
    }
    chat_permission {
        varchar role_from PK
        varchar role_to PK
    }
    conversation {
        uuid id PK
        uuid institution_id FK
        uuid user_a FK
        uuid user_b FK
    }
    direct_message {
        uuid id PK
        uuid conversation_id FK
        uuid sender_id FK
        uuid deleted_by FK
        uuid edited_by FK
    }
    message_read_direct {
        uuid message_id PK, FK
        uuid user_id PK, FK
    }
    channel {
        uuid id PK
        uuid course_id FK
        uuid institution_id FK
        uuid created_by FK
    }
    channel_member {
        uuid channel_id PK, FK
        uuid user_id PK, FK
    }
    channel_message {
        uuid id PK
        uuid channel_id FK
        uuid sender_id FK
        uuid deleted_by FK
        uuid edited_by FK
    }
    message_read_channel {
        uuid message_id PK, FK
        uuid user_id PK, FK
    }
    message_edit_history {
        uuid id PK
        uuid acted_by FK
    }
    channel ||--o{ channel_member : "channel_id"
    channel ||--o{ channel_message : "channel_id"
    channel_message ||--o{ message_read_channel : "message_id"
    conversation ||--o{ direct_message : "conversation_id"
    course ||--o| channel : "course_id"
    direct_message ||--o{ message_read_direct : "message_id"
    institution ||--o{ channel : "institution_id"
    institution ||--o{ conversation : "institution_id"
    institution ||--o{ notification_log : "institution_id"
    user |o--o{ channel_message : "deleted_by"
    user |o--o{ channel_message : "edited_by"
    user |o--o{ direct_message : "deleted_by"
    user |o--o{ direct_message : "edited_by"
    user ||--o{ channel : "created_by"
    user ||--o{ channel_member : "user_id"
    user ||--o{ channel_message : "sender_id"
    user ||--o{ conversation : "user_a"
    user ||--o{ conversation : "user_b"
    user ||--o{ direct_message : "sender_id"
    user ||--o{ message_edit_history : "acted_by"
    user ||--o{ message_read_channel : "user_id"
    user ||--o{ message_read_direct : "user_id"
    user ||--o{ notification_log : "recipient_id"
```

</details>

<details>
<summary>LMS (11 tablas)</summary>

```mermaid
erDiagram
    course_week {
        uuid id PK
        uuid course_id FK
        uuid institution_id FK
    }
    activity {
        uuid id PK
        uuid course_week_id FK
        uuid course_id FK
        uuid institution_id FK
        uuid created_by FK
    }
    activity_resource {
        uuid id PK
        uuid activity_id FK
    }
    form {
        uuid id PK
        uuid activity_id FK
    }
    form_question {
        uuid id PK
        uuid form_id FK
    }
    form_option {
        uuid id PK
        uuid question_id FK
    }
    forum {
        uuid id PK
        uuid activity_id FK
    }
    forum_post {
        uuid id PK
        uuid forum_id FK
        uuid author_id FK
        uuid parent_id FK
    }
    submission {
        uuid id PK
        uuid activity_id FK
        uuid student_id FK
        uuid institution_id FK
        uuid graded_by FK
    }
    form_response {
        uuid id PK
        uuid submission_id FK
        uuid question_id FK
        uuid selected_option FK
    }
    student_course_status {
        uuid id PK
        uuid student_id FK
        uuid course_id FK
        uuid institution_id FK
    }
    activity ||--o{ activity_resource : "activity_id"
    activity ||--o{ submission : "activity_id"
    activity ||--o| form : "activity_id"
    activity ||--o| forum : "activity_id"
    course ||--o{ activity : "course_id"
    course ||--o{ course_week : "course_id"
    course ||--o{ student_course_status : "course_id"
    course_week ||--o{ activity : "course_week_id"
    form ||--o{ form_question : "form_id"
    form_option |o--o{ form_response : "selected_option"
    form_question ||--o{ form_option : "question_id"
    form_question ||--o{ form_response : "question_id"
    forum ||--o{ forum_post : "forum_id"
    forum_post |o--o{ forum_post : "parent_id"
    institution ||--o{ activity : "institution_id"
    institution ||--o{ course_week : "institution_id"
    institution ||--o{ student_course_status : "institution_id"
    institution ||--o{ submission : "institution_id"
    student ||--o{ student_course_status : "student_id"
    student ||--o{ submission : "student_id"
    submission ||--o{ form_response : "submission_id"
    user |o--o{ submission : "graded_by"
    user ||--o{ activity : "created_by"
    user ||--o{ forum_post : "author_id"
```

</details>

<details>
<summary>Calendario y soporte (3 tablas)</summary>

```mermaid
erDiagram
    calendar_event {
        uuid id PK
        uuid institution_id FK
        uuid created_by FK
        uuid audience_grade_id FK
        uuid audience_group_id FK
    }
    support_ticket {
        uuid id PK
        uuid user_id FK
    }
    support_message {
        uuid id PK
        uuid ticket_id FK
    }
    grade |o--o{ calendar_event : "audience_grade_id"
    group |o--o{ calendar_event : "audience_group_id"
    institution ||--o{ calendar_event : "institution_id"
    support_ticket ||--o{ support_message : "ticket_id"
    user |o--o{ calendar_event : "created_by"
    user |o--o{ support_ticket : "user_id"
```

</details>

## Inicio rápido con Docker

```bash
docker compose up --build -d
docker compose exec api python manage.py createsuperuser --role SUPERADMIN
```

Web en <http://localhost:3100> y documentación de la API en <http://localhost:8100/api/docs/>.

- La base de datos se crea sola a partir de `backend/schema.sql`. Para empezar de cero: `docker compose down -v`.
- El código de verificación del inicio de sesión aparece en `docker compose logs api`. Para enviarlo por correo, define `EMAIL_BACKEND=django.core.mail.backends.smtp.EmailBackend`, `EMAIL_HOST_USER` y `EMAIL_HOST_PASSWORD`.
- La app Flutter no va en Docker.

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
python manage.py migrate --fake-initial   # tablas propias de Django
python manage.py runserver
# En una base ya creada, aplica en orden los scripts nuevos de sql/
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
