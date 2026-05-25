# MINIMU — Sistema de Gestión Académica Multi-Tenant

> Plataforma Flutter para gestionar instituciones educativas: matrículas, notas, actividades, chat, calendario y soporte, con acceso diferenciado por rol.

---

## ¿Qué es?

MINIMU resuelve la fragmentación digital en colegios y universidades: rectores, docentes, estudiantes, padres y administradores operan desde una sola aplicación con vistas y permisos distintos según su rol. Cada institución tiene su propio espacio (multi-tenant) con logo, colores y configuración académica independiente.

**Usuarios objetivo:** instituciones educativas de habla hispana que necesitan gestionar de forma centralizada su operación académica, comunicación interna y seguimiento de aprendizaje.

---

## Tecnologías principales

| Categoría              | Tecnología / Librería                  | Versión  |
|------------------------|----------------------------------------|----------|
| Lenguaje               | Dart                                   | ^3.11.5  |
| Framework UI           | Flutter                                | 3.41.7   |
| Estado                 | flutter_riverpod + riverpod_annotation | ^2.6.1   |
| Navegación             | go_router                              | ^14.8.1  |
| HTTP                   | dio                                    | ^5.8.0   |
| Almacenamiento seguro  | flutter_secure_storage                 | ^9.2.4   |
| Persistencia local     | shared_preferences                     | ^2.5.3   |
| Calendario             | table_calendar                         | ^3.1.3   |
| Internacionalización   | intl                                   | ^0.20.2  |
| Backend (API)          | Django REST Framework (repo separado)  | —        |
| Base de datos          | PostgreSQL (gestionado por el backend) | —        |

---

## Estructura del proyecto

```
minimu_app/
├── lib/
│   ├── main.dart                        # Punto de entrada, ProviderScope, MaterialApp
│   ├── core/
│   │   ├── config/app_config.dart       # URL base de la API (--dart-define)
│   │   ├── constants/api_constants.dart # Todas las rutas de la API
│   │   ├── network/dio_client.dart      # Cliente HTTP con interceptor de refresh JWT
│   │   ├── router/app_router.dart       # GoRouter: rutas, guards y redirección por rol
│   │   ├── storage/secure_storage.dart  # Lectura/escritura de tokens JWT
│   │   └── theme/app_theme.dart         # Paleta de colores y tema Material
│   ├── features/
│   │   ├── auth/                        # Login, OTP, reset de contraseña, modelos de sesión
│   │   ├── home/                        # Landing page pública (antes del login)
│   │   ├── superadmin/                  # Dashboard global, instituciones, usuarios, soporte
│   │   ├── rector/                      # Staff, cursos, estudiantes, notas, analytics
│   │   ├── teacher/                     # Cursos con semanas, actividades, calificaciones
│   │   ├── student/                     # Notas, actividades, foro, dashboard personal
│   │   ├── parent/                      # Notas e actividades de hijos, calendario
│   │   ├── support/                     # Chat de soporte (pre y post login)
│   │   ├── chat/                        # Mensajería institucional en tiempo real
│   │   └── notifications/               # Pantalla de notificaciones (todos los roles)
│   └── shared/
│       └── widgets/                     # Shell de navegación, widgets de perfil, dashboard, chat y calendario
├── assets/
│   ├── logo.png                         # Logo de MINIMU
│   ├── escritorio.png                   # Imagen hero del landing y login
│   └── contraseña.png                   # Imagen para la pantalla de reset de contraseña
├── test/
│   └── features/                        # Tests unitarios de modelos y serialización
└── pubspec.yaml
```

---

## Roles del sistema

| Rol          | Ruta base | Accesos principales                                              |
|--------------|-----------|------------------------------------------------------------------|
| `superadmin` | `/sa/`    | Instituciones, solicitudes, usuarios globales, soporte           |
| `rector`     | `/r/`     | Staff, cursos, estudiantes, notas, analytics, calendario, chat  |
| `admin`      | `/r/`     | Igual que rector (misma shell)                                   |
| `director`   | `/r/`     | Igual que rector (misma shell)                                   |
| `teacher`    | `/t/`     | Cursos (semanas + actividades), calificaciones, foro, chat      |
| `student`    | `/e/`     | Notas, actividades, entregas, foro, calendario, chat            |
| `parent`     | `/p/`     | Notas e actividades de hijos, calendario, chat                  |

---

## Requisitos previos

| Herramienta             | Versión mínima | Notas                                  |
|-------------------------|----------------|----------------------------------------|
| Flutter SDK             | 3.41.7         | `flutter upgrade` para actualizar      |
| Dart SDK                | 3.11.5         | Incluido con Flutter                   |
| Android Studio / Xcode  | Reciente       | Para emuladores nativos                |
| Chrome                  | Cualquiera     | Para correr en web (`-d chrome`)       |
| Backend MINIMU          | —              | Repositorio `academic_system` (Django) |

---

## Instalación

```bash
# 1. Clonar el repositorio
git clone <url-del-repo>
cd minimu_app

# 2. Instalar dependencias
flutter pub get

# 3. (Opcional) Regenerar providers de Riverpod si se modificaron anotaciones @riverpod
dart run build_runner build --delete-conflicting-outputs
```

---

## Variables de entorno

MINIMU no usa un archivo `.env` en Flutter. La única variable de configuración se pasa en tiempo de compilación vía `--dart-define`:

| Variable       | Descripción                           | Requerida | Valor por defecto           |
|----------------|---------------------------------------|-----------|-----------------------------|
| `API_BASE_URL` | URL base del backend Django (sin `/`) | No        | `http://127.0.0.1:8000/api` |

---

## Cómo correr el proyecto

### Desarrollo local (backend en `localhost`)

```bash
# Navegador web
flutter run -d chrome

# Escritorio Windows
flutter run -d windows

# Emulador Android (10.0.2.2 apunta al host desde dentro del emulador)
flutter run -d emulator-xxxx --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
```

### Apuntando a un servidor remoto

```bash
flutter run -d chrome --dart-define=API_BASE_URL=https://api.miservidor.com/api
```

### Build de producción

```bash
# APK Android
flutter build apk --dart-define=API_BASE_URL=https://api.miservidor.com/api

# Web
flutter build web --dart-define=API_BASE_URL=https://api.miservidor.com/api
```

### Tests

```bash
flutter test                  # Todos los tests
flutter test test/features/   # Solo tests de features
flutter analyze               # Lint estático
```

---

## Flujo de autenticación

```
/login  →  [email + contraseña]  →  /otp  →  [código 2FA]
                                          ↓ éxito
                          tokens guardados en SecureStorage
                          SessionState populado (UserModel + InstitutionModel)
                          GoRouter redirige a /<rol>/dashboard
```

- El refresh de token es automático vía interceptor Dio (`lib/core/network/dio_client.dart`).
- Al expirar el refresh token, se limpia la sesión y se redirige a `/login`.

---

## API / Endpoints principales

El backend expone su API bajo el prefijo `/api/`. Todos los endpoints requieren `Authorization: Bearer <token>` salvo los indicados.

| Método     | Ruta                                | Descripción                             | Auth            |
|------------|-------------------------------------|-----------------------------------------|-----------------|
| `POST`     | `/auth/login/`                      | Login con email y contraseña            | No              |
| `POST`     | `/auth/2fa/verify/`                 | Verificar OTP y obtener tokens          | No              |
| `POST`     | `/auth/refresh/`                    | Refrescar access token                  | No              |
| `POST`     | `/auth/password/reset/`             | Solicitar reset de contraseña           | No              |
| `POST`     | `/auth/password/confirm/`           | Confirmar nuevo password con token      | No              |
| `GET`      | `/institutions/`                    | Listar instituciones                    | Superadmin      |
| `GET`      | `/academic/periods/`                | Períodos académicos                     | Si              |
| `GET`      | `/academic/courses/`                | Cursos de la institución                | Si              |
| `GET`      | `/lms/weeks/`                       | Semanas de un curso                     | Si              |
| `GET`      | `/lms/activities/`                  | Actividades (filtrables por `group_id`) | Si              |
| `GET`      | `/lms/submissions/`                 | Entregas del estudiante                 | Si              |
| `GET`      | `/students/`                        | Estudiantes (paginado, 20/página)       | Si              |
| `GET`      | `/grades/`                          | Registros de notas                      | Si              |
| `GET`      | `/solicitudes/`                     | Solicitudes de instituciones            | Superadmin      |
| `GET/POST` | `/support/tickets/`                 | Listar (superadmin) / crear ticket      | No              |
| `GET/PATCH`| `/support/tickets/<uuid>/`          | Detalle / cambiar estado                | No / Superadmin |
| `POST`     | `/support/tickets/<uuid>/messages/` | Enviar mensaje en un ticket             | No              |
| `GET`      | `/analytics/`                       | Métricas académicas de la institución   | Si              |
| `GET`      | `/notifications/`                   | Notificaciones del usuario              | Si              |

> Para la documentación completa de la API, levantar el backend y abrir `/api/docs/` (Swagger UI).

---

## Arquitectura interna

### Estado y providers
Riverpod con anotación `@riverpod` para providers complejos. Los providers simples (`FutureProvider`, `FutureProvider.family`) se definen directamente en las pantallas o en archivos `*_provider.dart`. Después de modificar cualquier anotación `@riverpod`, regenerar:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Navegación
GoRouter con `ShellRoute` por rol. El guard en `redirect` lee `SessionState` del `authProvider` y redirige según:
- No autenticado → `/` (home) o `/login`
- Autenticado en ruta pública → `/<rol>/dashboard`

### Multi-tenancy
`InstitutionModel` en `SessionState` lleva config por institución (colores, escala de notas, modo de período). El superadmin puede cambiar de institución sin re-login.

### Responsive
`MinimulShell` renderiza sidebar (≥ 720 px) o bottom navigation bar (< 720 px).

---

## Autor y contacto

**Jhonatan Vera**
Desarrollo full-stack — Flutter (frontend) · Django REST Framework (backend)
