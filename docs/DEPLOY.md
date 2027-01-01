# Desplegar MINIMU

API en Render, web en Vercel, base en Neon y correo con Brevo. Las claves se pegan en el panel
de cada servicio; nunca se guardan en el repositorio. Los comandos son para Git Bash y
necesitan Docker.

## 1. Base de datos (Neon)

1. Crea un proyecto en la región **AWS US East (Ohio)**.
2. Carga el esquema **una sola vez**, con la base vacía. En la raíz del repositorio:

```bash
read -rs -p "Cadena de Neon: " NEON; echo
docker run --rm -i postgres:16 psql "$NEON" -v ON_ERROR_STOP=1 < backend/schema.sql
```

En una base que ya exista no repitas esto: aplica en orden los scripts nuevos de `backend/sql/`.

## 2. Correo (Brevo)

El código para iniciar sesión llega por correo. Crea la cuenta, verifica el remitente y genera
una clave SMTP.

Render gratuito [bloquea los puertos 25, 465 y 587](https://render.com/changelog/free-web-services-will-no-longer-allow-outbound-traffic-to-smtp-ports);
por eso se usa el 2525. Render no documenta ese puerto: si el correo no sale, revisa los
registros del servicio y considera un plan de pago.

## 3. API (Render)

1. *New > Blueprint* y elige este repositorio; Render lee `render.yaml`.
2. Completa:

| Variable | Valor |
|---|---|
| `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` | Los datos de conexión de Neon |
| `ALLOWED_HOSTS` | El nombre del servicio, `....onrender.com`, sin `https://` |
| `FRONTEND_URL` | La dirección de la web, `https://....vercel.app`, sin `/` final |
| `EMAIL_HOST_USER`, `EMAIL_HOST_PASSWORD` | Usuario y clave SMTP de Brevo |
| `DEFAULT_FROM_EMAIL` | `MINIMU <tu remitente verificado>` |

## 4. Superadministrador

El plan gratuito no tiene consola, así que se crea desde tu equipo contra la base de Neon:

```bash
docker build -t minimu-api backend
read -r  -p "Servidor de Neon: " DB_HOST
read -r  -p "Base: " DB_NAME
read -r  -p "Usuario: " DB_USER
read -rs -p "Clave: " DB_PASSWORD; echo
export DB_HOST DB_NAME DB_USER DB_PASSWORD
docker run --rm -it -e DB_HOST -e DB_NAME -e DB_USER -e DB_PASSWORD \
  -e SECRET_KEY=solo-para-este-comando -e FRONTEND_URL=https://localhost \
  -e EMAIL_HOST_USER=nadie@example.com -e EMAIL_HOST_PASSWORD=no-se-usa \
  minimu-api python manage.py createsuperuser
```

Usa un correo que puedas leer.

## 5. Web (Vercel)

1. Importa el repositorio y elige `frontend-web` como *Root Directory*.
2. Define `NEXT_PUBLIC_API_URL` con la dirección de Render **terminada en `/api`**.
3. Si la dirección final no es la que pusiste en `FRONTEND_URL`, corrígela en Render.

## 6. App móvil (opcional)

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://<api>/api
```

Para publicarla, genera antes una clave de firma y declárala en `frontend-app/android/key.properties`
(`storeFile`, `storePassword`, `keyAlias`, `keyPassword`). Ese archivo no se sube al repositorio.

## 7. Comprobar

- `https://<api>/api/schema/` responde 200.
- Inicias sesión en la web con el superadministrador y llega el código.
- Creas una institución y un usuario.

## Limitaciones

- La API se duerme sin visitas; la primera carga tarda cerca de un minuto.

## Sesión de la web

Las peticiones a `/api/auth/` pasan por la propia web (reescritura de Next.js hacia `NEXT_PUBLIC_API_URL`) para que
el token de refresco quede en una cookie `HttpOnly`. La variable se lee al compilar: si cambia la dirección de la
API, vuelve a desplegar la web.
