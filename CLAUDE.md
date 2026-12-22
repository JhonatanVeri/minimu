# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

MINIMU is a multi-tenant SaaS for Colombian schools (each institution = one tenant). Monorepo with three independent clients/servers that share one REST contract:

| Dir | Stack |
|---|---|
| `backend/` | Django 5 + DRF, PostgreSQL 16, SimpleJWT. Has its own `backend/CLAUDE.md` (auth flow, multi-tenancy, error handling, URL map) — read it before backend work. |
| `frontend-web/` | Next.js 16 (App Router) + React 19 + TypeScript, Tailwind, shadcn/base-ui, Zustand (`stores/auth.store.ts`), TanStack Query, axios (`lib/api`) |
| `frontend-app/` | Flutter 3.41.7 / Dart 3.11, flutter_bloc (Cubit, `features/auth/domain/auth_cubit.dart`), GoRouter, Dio — no Riverpod in this copy |
| `prototypes/` | Static HTML/CSS design prototypes (reference only) |

Role hierarchy (used by all three): `SUPERADMIN > RECTOR > ADMIN > DIRECTOR > TEACHER > STUDENT / PARENT`. The web app has one route group per role under `frontend-web/app/` (`(rector)`, `(docente)`, `(estudiante)`, `(padre)`, `(superadmin)`) plus a shared `(dashboard)` layout and `(auth)`; the Flutter router uses a `ShellRoute` per role.

Note: `C:\Users\USUARIO\Desktop\minimu_app` is a separate copy of the Flutter app whose CLAUDE.md describes Riverpod/build_runner; that does not match `frontend-app/` here (flutter_bloc).

## Commands

Backend (`cd backend`, Windows venv):
```bash
venv\Scripts\activate
pip install -r requirements.txt
psql -U minimu_user -d minimu_db -f schema.sql   # schema is applied by hand
python manage.py runserver                       # docs at /api/docs/
flake8 . --max-line-length=120 --exclude=venv,migrations,__pycache__,.git
pip install -r requirements-dev.txt                 # pytest, factory-boy, flake8…
pytest                                                # all tests (pytest.ini sets config.test_settings)
pytest accounts/tests/test_login.py::TestLoginView::test_login_password_incorrecto   # single test
```
Tests need a PostgreSQL DB with `schema.sql` already applied (`conftest.py` reuses it instead of creating one) plus env vars `SECRET_KEY`, `DB_*`, `EMAIL_HOST_USER`, `EMAIL_HOST_PASSWORD` (CI uses db `minimu_test`, user `minimu_user`). `schema.sql` must contain every table/column the models use — `sql/*.sql` are idempotent scripts for already-created databases.

Frontend web (`cd frontend-web`):
```bash
npm install
npm run dev        # http://localhost:3000
npm run lint       # ESLint
npx tsc --noEmit   # type check (CI step)
npm test           # vitest (all)  |  npx vitest run path/to/file.test.ts
npm run i18n:check # every messages/*.json must have the same keys as es.json
npm run build
```

Flutter (`cd frontend-app`):
```bash
flutter pub get
flutter run -d chrome        # API defaults to http://localhost:8000/api
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api   # Android emulator
flutter analyze
flutter test                 # or: flutter test test/path/file_test.dart
```

## Language & theme (es / en / fr / pt, light / dark / system)

- Stored per user in the backend (`user.language`, `user.theme`; read/written via `GET/PATCH /api/auth/me/`, also returned in the `user` object of `/auth/2fa/verify/`) and cached on the device. OTP/reset emails are sent in the user's language (`backend/accounts/emails.py`). DBs created before this need `backend/sql/2026-10-09_user_preferences.sql`.
- Web: `next-intl` without locale routes — `i18n/request.ts` picks cookie `NEXT_LOCALE` → `Accept-Language` → `es`. Strings live in `messages/*.json` (use `useTranslations`); theme via `next-themes` (`.dark` class). Selector: `components/layout/preferences-menu.tsx`.
- App: `lib/core/preferences/preferences_cubit.dart` + ARB files in `lib/l10n/` (`flutter gen-l10n` runs on `pub get`/`analyze`; use `AppLocalizations.of(context)`). Selector: `shared/widgets/preferences_button.dart`.
- New user-facing text goes into the message files in all 4 languages (Spanish is the source); never hard-code it.

## Design system ("Glass Design Pro")

- One token table in two places that must stay in sync (`frontend-app/test/core/design_tokens_test.dart` reads `globals.css` and fails on drift): web `frontend-web/app/globals.css` (`@theme`, `:root`, `.dark`, `.glass*` classes) and app `lib/core/theme/{app_tokens,glass_theme}.dart`. Scales: radius 12/16/24/28, spacing 4/8/12/16/24/32, blur 8/16/24. Font: Plus Jakarta Sans (`next/font` on web, bundled TTFs in `frontend-app/assets/fonts`). Gold is an accent only (focus, active state, secondary CTA).
- Web: use `GlassCard`/`GlassPanel` (`components/ui/glass.tsx`) and the glass-styled shadcn components (`components/ui/*`, plus `tabs`, `tooltip`, `sheet`). Use `.glass-flat` (no blur) for repeated list items.
- App: use `shared/widgets/glass/glass.dart` (`GlassCard`, `GlassButton`, `GlassTextField`, `GlassAppBar`, `GlassBottomNav`, `showGlassDialog`, `showGlassBottomSheet`, `GlassBackground`) and read colors via `GlassTheme.of(context)`; pass `blur: false` for repeated list items.
- Navigation shell (one per platform, all roles): web `components/shell/` (`AppShell` + per-role config in `nav-config.ts`; each `app/(role)/layout.tsx` is just `<AppShell shell="…">`) and app `shared/widgets/minimu_shell.dart` (`MiniumShell`; role shells only list `NavItem(id, icon, route)` — ids resolve through `navLabel()`). To add a section: add the route/page, add its item to the role's list, and add its label under `nav` in `frontend-web/messages/*.json` (tests check pages exist and labels are translated). The `.tw-scope` reset is applied only to shell chrome, never to the page content area (legacy pages bring their own CSS).
- Dashboards/page building blocks: web `components/dashboard/primitives.tsx` + `useAsync` (loading/error/retry) and app `shared/widgets/dashboard_widgets.dart` (`DashboardPage`, `StatCard`/`StatGrid`, `StatGridSkeleton`, `DashboardErrorCard`). Migrated web pages wrap their content in `PageContainer` (applies `.tw-scope`). Shared UI strings live in `frontend-web/messages/*.json` and are turned into the app's ARB files by a generator (namespaces common, preferences, auth, nav, roles, shell, dashboard); keep keys identical on both platforms.
- When a page calls the API, check the path against `backend/*/urls.py` — a mismatch (e.g. the old web `/solicitudes/list/`) shows up as a silent 404.
- Contrast (WCAG AA) of every text/surface token pair is enforced by tests on both platforms (`lib/design/contrast.test.ts`, `design_tokens_test.dart`) — change a color and run them.

## Key gotchas

- **No Django migrations.** All models are `managed = False`; the DB schema and business rules (triggers/constraints) live in `backend/schema.sql`. Change the schema there, never via `makemigrations`/`migrate`. Django maps PG errors to HTTP codes in `config/exception_handler.py`.
- `frontend-web/app/globals.css` loads Tailwind **without preflight**: most pages still carry their own inline `<style>` CSS and are being migrated to the shared tokens/components. `@/components/ui/*` (shadcn) is not yet used by pages.
- Auth screens (web `components/auth/*`, app `features/auth/presentation/widgets/auth_kit.dart`) share one design and the same error-code mapping (`lib/auth/errors.ts` ↔ `domain/auth_error.dart`): the login API returns a stable `code` (`INVALID_CREDENTIALS`, `ACCOUNT_LOCKED`, `ACCOUNT_INACTIVE`, `INVALID_OTP`) plus `attempts_left`/`lockout_minutes`/`retry_after`; never show the server's raw text. The axios interceptor must not treat a 401 from `/auth/*` as an expired session.
- Tenant isolation is enforced in the view layer (`BelongsToInstitution` / `StaffMembership`), not the DB.
- CI (`.github/workflows/`) runs per-project workflows gated by `paths` filters; `monorepo.yml` aggregates a unified summary. Backend CI lints with flake8 (config in `backend/.flake8`) first, then pytest against a Postgres 16 service.
