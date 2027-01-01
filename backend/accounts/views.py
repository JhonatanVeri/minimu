"""
Archivo      : accounts/views.py
Descripción  : Vistas de autenticación — login con 2FA, OTP por correo,
               recuperación de contraseña, gestión de usuarios y TOTP.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, simplejwt, bcrypt, drf-spectacular
"""

from django.conf import settings
from django.utils import timezone
from django.db.models import Q
from django.db import connection, transaction, ProgrammingError, OperationalError
from django.utils.crypto import constant_time_compare, salted_hmac
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from rest_framework.permissions import AllowAny
from drf_spectacular.utils import extend_schema
from drf_spectacular.types import OpenApiTypes
import bcrypt as bcrypt_lib
import secrets
import string
import math
import logging
from datetime import timedelta

from .authentication import is_suspended
from .tokens import COOKIE, drop_refresh_cookie, move_refresh_to_cookie, wants_cookie
from .models import User
from .emails import (
    send_otp_email as _send_otp_email, send_reset_email as _send_reset_email,
    send_activation_email as _send_activation_email,
    SUPPORTED_LANGUAGES, SUPPORTED_THEMES,
)
from .serializers import LoginSerializer, TOTPVerifySerializer
from config.permissions import IsSuperAdmin
from config.passwords_check import password_error

logger = logging.getLogger(__name__)


def _build_tokens(user):
    """Genera los tokens JWT de acceso y refresco, con rol, nombre y correo como claims."""
    from rest_framework_simplejwt.tokens import RefreshToken
    refresh = RefreshToken.for_user(user)
    refresh['role']  = user.role
    refresh['name']  = user.name
    refresh['email'] = user.email
    return {
        'access':  str(refresh.access_token),
        'refresh': str(refresh),
    }


def _hash_otp(code):
    """En la base solo queda la huella: un volcado no sirve para completar un inicio de sesión."""
    return salted_hmac('email_otp', code, algorithm='sha256').hexdigest()


def _generate_otp():
    """Devuelve un código numérico de 6 dígitos para la verificación en dos pasos."""
    return ''.join(secrets.choice(string.digits) for _ in range(6))


MAX_FAILED_ATTEMPTS = 5
LOCKOUT_MINUTES     = 15


def _is_locked(user):
    """Indica si la cuenta tiene un bloqueo vigente."""
    return bool(user.locked_until and user.locked_until > timezone.now())


def _locked_response(user):
    """403 con el tiempo que falta para que termine el bloqueo."""
    return Response(
        {
            'error': 'Cuenta bloqueada temporalmente',
            'code': 'ACCOUNT_LOCKED',
            'locked_until': user.locked_until.isoformat(),
            'retry_after': max(1, math.ceil((user.locked_until - timezone.now()).total_seconds())),
        },
        status=status.HTTP_403_FORBIDDEN,
    )


def _register_failure(user):
    """
    Suma un intento fallido, bloquea la cuenta al llegar al máximo y devuelve lo que se le informa
    al cliente. Un bloqueo ya vencido reinicia la cuenta.
    """
    attempts = 1 if user.locked_until else user.failed_attempts + 1
    locked_until = None
    if attempts >= MAX_FAILED_ATTEMPTS:
        locked_until = timezone.now() + timedelta(minutes=LOCKOUT_MINUTES)
    User.objects.filter(pk=user.pk).update(failed_attempts=attempts, locked_until=locked_until)
    result = {'attempts_left': max(0, MAX_FAILED_ATTEMPTS - attempts)}
    if locked_until:
        result['lockout_minutes'] = LOCKOUT_MINUTES
        result['locked_until'] = locked_until.isoformat()
    return result


def _discard_codes(user_id):
    """Invalida los códigos pendientes del usuario."""
    with connection.cursor() as cursor:
        cursor.execute("UPDATE email_otp SET used = TRUE WHERE user_id = %s AND used = FALSE", [str(user_id)])


class LoginView(APIView):
    """Inicio de sesión con correo y contraseña, con bloqueo por intentos fallidos y código por correo."""

    throttle_scope = 'login'

    permission_classes = [AllowAny]

    @extend_schema(
        summary='Login de usuario',
        request=LoginSerializer,
        responses={200: OpenApiTypes.OBJECT, 401: OpenApiTypes.OBJECT, 403: OpenApiTypes.OBJECT},
        tags=['auth'],
    )
    def post(self, request):
        """
        Valida las credenciales y envía un código de verificación; los tokens se entregan al
        confirmarlo. Cada contraseña errada suma un intento y puede bloquear la cuenta. Si ya hay un
        código vigente no se envía otro.
        """
        serializer = LoginSerializer(data=request.data)
        if not serializer.is_valid():
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

        email    = serializer.validated_data['email']
        password = serializer.validated_data['password']

        user = User.objects.find_by_email(email)
        if user is None:
            return Response(
                {'error': 'Credenciales inválidas', 'code': 'INVALID_CREDENTIALS'},
                status=status.HTTP_401_UNAUTHORIZED,
            )

        if _is_locked(user):
            return _locked_response(user)

        if not bcrypt_lib.checkpw(password.encode('utf-8'), user.password.encode('utf-8')):
            payload = {'error': 'Credenciales inválidas', 'code': 'INVALID_CREDENTIALS', **_register_failure(user)}
            return Response(payload, status=status.HTTP_401_UNAUTHORIZED)

        # Que la cuenta está inactiva solo se le dice a quien sabe la contraseña
        if not user.is_active:
            return Response(
                {'error': 'Usuario inactivo', 'code': 'ACCOUNT_INACTIVE'},
                status=status.HTTP_403_FORBIDDEN,
            )

        if is_suspended(user):
            return Response(
                {'error': 'La institución está suspendida', 'code': 'INSTITUTION_SUSPENDED'},
                status=status.HTTP_403_FORBIDDEN,
            )

        # El contador de fallos solo vuelve a cero al confirmar el código: si bastara con la
        # contraseña, quien la conozca podría probar códigos sin límite.
        User.objects.filter(pk=user.pk).update(last_login=timezone.now())

        # 2FA is mandatory for all users
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT expires_at FROM email_otp
                WHERE user_id = %s AND used = FALSE AND expires_at > NOW()
                ORDER BY created_at DESC LIMIT 1
                """,
                [str(user.id)]
            )
            active = cursor.fetchone()

        if active:
            seconds_left = math.ceil((active[0] - timezone.now()).total_seconds())
            return Response({
                'requires_2fa': True,
                'user_id':      str(user.id),
                'email_hint':   user.email[:3] + '***' + user.email[user.email.index('@'):],
                'retry_after':  seconds_left,
            })

        code       = _generate_otp()
        expires_at = timezone.now() + timedelta(minutes=10)

        with connection.cursor() as cursor:
            cursor.execute(
                "UPDATE email_otp SET used = TRUE WHERE user_id = %s AND used = FALSE",
                [str(user.id)]
            )
            cursor.execute(
                "INSERT INTO email_otp (user_id, code, expires_at) VALUES (%s, %s, %s)",
                [str(user.id), _hash_otp(code), expires_at]
            )

        try:
            _send_otp_email(user.email, code, user.name, user.language)
        except Exception as exc:
            logger.error('Error enviando OTP a %s: %s', user.email, exc)
            return Response(
                {'error': 'No se pudo enviar el correo de verificación. Intenta de nuevo.'},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR,
            )

        return Response({
            'requires_2fa': True,
            'user_id':      str(user.id),
            'email_hint':   user.email[:3] + '***' + user.email[user.email.index('@'):],
            'retry_after':  600,
        })


class LogoutView(APIView):
    """Cierre de sesión."""

    # Quien presenta el refresh puede revocarlo, aunque su token de acceso ya no esté
    permission_classes = [AllowAny]

    @extend_schema(summary='Logout', request=None, responses={200: OpenApiTypes.OBJECT}, tags=['auth'])
    def post(self, request):
        """Invalida el token de refresco recibido, si viene en la petición."""
        from rest_framework_simplejwt.tokens import RefreshToken, TokenError
        refresh_token = request.data.get('refresh') or (wants_cookie(request) and request.COOKIES.get(COOKIE))
        if refresh_token:
            try:
                token = RefreshToken(refresh_token)
                token.blacklist()
            except TokenError:
                return drop_refresh_cookie(Response({'error': 'Token inválido'}, status=status.HTTP_400_BAD_REQUEST))
        return drop_refresh_cookie(Response({'message': 'Sesión cerrada'}))


class TOTPSetupView(APIView):
    """Endpoint retirado de configuración TOTP."""

    permission_classes = [AllowAny]

    def post(self, request):
        """Responde 410: el código ahora se envía por correo al iniciar sesión."""
        return Response(
            {'error': 'El código se envía por correo automáticamente al hacer login.'},
            status=status.HTTP_410_GONE
        )


class TOTPVerifyView(APIView):
    """Segundo paso del inicio de sesión."""

    throttle_scope = 'login'

    permission_classes = [AllowAny]

    @extend_schema(
        summary='Verificar código 2FA por correo',
        request=TOTPVerifySerializer,
        responses={200: OpenApiTypes.OBJECT, 401: OpenApiTypes.OBJECT},
        tags=['auth'],
    )
    def post(self, request):
        """
        Comprueba el código enviado por correo, lo marca como usado y entrega los tokens y datos del
        usuario.
        """
        serializer = TOTPVerifySerializer(data=request.data)
        if not serializer.is_valid():
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

        user_id = serializer.validated_data['user_id']
        code    = serializer.validated_data['code']

        # La fila del usuario queda bloqueada para que los intentos simultáneos se cuenten de uno en uno
        with transaction.atomic():
            user = User.objects.select_for_update().filter(pk=user_id).first()
            if user is None:
                return Response({'error': 'Usuario no encontrado'}, status=status.HTTP_404_NOT_FOUND)
            if not user.is_active:
                return Response(
                    {'error': 'Usuario inactivo', 'code': 'ACCOUNT_INACTIVE'},
                    status=status.HTTP_403_FORBIDDEN,
                )
            if _is_locked(user):
                return _locked_response(user)

            with connection.cursor() as cursor:
                cursor.execute(
                    """
                    SELECT id, code FROM email_otp
                    WHERE user_id = %s AND used = FALSE AND expires_at > NOW()
                    ORDER BY created_at DESC LIMIT 1
                    """,
                    [str(user_id)]
                )
                row = cursor.fetchone()

            if not row or not constant_time_compare(row[1], _hash_otp(str(code))):
                payload = {'error': 'Código inválido o expirado', 'code': 'INVALID_OTP'}
                # Sin un código vigente no hay nada que adivinar, así que no cuenta como intento
                if row:
                    failure = _register_failure(user)
                    payload.update(failure)
                    if 'locked_until' in failure:
                        _discard_codes(user_id)
                return Response(payload, status=status.HTTP_401_UNAUTHORIZED)

            _discard_codes(user_id)
            User.objects.filter(pk=user.pk).update(failed_attempts=0, locked_until=None)

        return move_refresh_to_cookie(request, Response({
            **_build_tokens(user),
            'user': {
                'id': str(user.id), 'name': user.name, 'email': user.email, 'role': user.role,
                'language': user.language, 'theme': user.theme,
            }
        }))


class UserListView(APIView):
    """Administración global de usuarios, solo para SUPERADMIN."""

    permission_classes = [IsSuperAdmin]

    def get(self, request):
        """Lista todos los usuarios, del más reciente al más antiguo."""
        users = User.objects.all().order_by('-created_at', 'pk')
        search = request.query_params.get('search', '').strip()
        if search:
            users = users.filter(Q(name__icontains=search) | Q(email__icontains=search))
        if request.query_params.get('role'):
            users = users.filter(role=request.query_params['role'])
        total = users.count()
        if 'page_size' in request.query_params:
            try:
                size = min(max(1, int(request.query_params['page_size'])), 200)
                start = (max(1, int(request.query_params.get('page', 1))) - 1) * size
            except ValueError:
                size, start = 20, 0
            users = users[start:start + size]
        data = [
            {
                'id':           str(u.id),
                'name':         u.name,
                'email':        u.email,
                'role':         u.role,
                'is_active':    u.is_active,
                'requires_2fa': u.requires_2fa,
                'failed_attempts': u.failed_attempts,
                'locked_until': u.locked_until.isoformat() if u.locked_until else None,
                'last_login':   u.last_login.isoformat() if u.last_login else None,
                'created_at':   u.created_at.isoformat() if u.created_at else None,
            }
            for u in users
        ]
        return Response(data, headers={'X-Total-Count': str(total)})

    def post(self, request):
        """Crea un usuario con cualquier rol; exige correo único y contraseña de al menos 8 caracteres."""
        name     = (request.data.get('name') or '').strip()
        email    = (request.data.get('email') or '').strip().lower()
        password = request.data.get('password') or ''
        role     = (request.data.get('role') or '').strip().upper()

        if not name or not email or not password or not role:
            return Response(
                {'error': 'name, email, password y role son requeridos'},
                status=status.HTTP_400_BAD_REQUEST,
            )

        if len(password) < 8:
            return Response(
                {'error': 'La contraseña debe tener al menos 8 caracteres'},
                status=status.HTTP_400_BAD_REQUEST,
            )

        error = password_error(password, User(email=email, name=name))
        if error:
            return Response({'error': error}, status=status.HTTP_400_BAD_REQUEST)

        valid_roles = {'SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER', 'STUDENT', 'PARENT'}
        if role not in valid_roles:
            return Response(
                {'error': f'Rol inválido. Opciones: {", ".join(sorted(valid_roles))}'},
                status=status.HTTP_400_BAD_REQUEST,
            )

        if User.objects.find_by_email(email):
            return Response(
                {'error': 'Ya existe un usuario registrado con ese correo'},
                status=status.HTTP_400_BAD_REQUEST,
            )

        hashed = bcrypt_lib.hashpw(password.encode('utf-8'), bcrypt_lib.gensalt(12)).decode('utf-8')

        user = User.objects.create(
            name=name,
            email=email,
            password=hashed,
            role=role,
            is_active=True,
            requires_2fa=True,
        )

        return Response(
            {
                'id':           str(user.id),
                'name':         user.name,
                'email':        user.email,
                'role':         user.role,
                'is_active':    user.is_active,
                'requires_2fa': user.requires_2fa,
                'created_at':   user.created_at.isoformat() if user.created_at else None,
            },
            status=status.HTTP_201_CREATED,
        )


def _validate_avatar(avatar_b64: str):
    """Returns an error string, or None if the image is acceptable."""
    import base64
    MAX_BYTES = 2 * 1024 * 1024  # 2 MB

    raw_b64 = avatar_b64.split(',', 1)[1] if ',' in avatar_b64 else avatar_b64
    try:
        raw = base64.b64decode(raw_b64)
    except Exception:
        return 'Imagen inválida (base64 corrupto).'

    if len(raw) > MAX_BYTES:
        return 'La imagen no puede superar 2 MB.'

    # Accept only JPEG or PNG by magic bytes
    if not (raw[:3] == b'\xff\xd8\xff' or raw[:8] == b'\x89PNG\r\n\x1a\n'):
        return 'Solo se aceptan imágenes JPEG o PNG.'

    return None


class UserMeView(APIView):
    """GET / PATCH del usuario autenticado (perfil + avatar)."""

    def get(self, request):
        """Devuelve el perfil del usuario autenticado."""
        u = request.user
        return Response({
            'id':     str(u.id),
            'name':   u.name,
            'email':  u.email,
            'role':   u.role,
            'avatar': u.avatar,
            'language': u.language,
            'theme':    u.theme,
        })

    def patch(self, request):
        """Actualiza nombre, avatar, idioma o tema del usuario autenticado."""
        u      = request.user
        fields = {}
        if 'name' in request.data:
            name = request.data['name'].strip()
            if name:
                fields['name'] = name
        if 'avatar' in request.data:
            avatar = request.data['avatar']
            if avatar:
                err = _validate_avatar(avatar)
                if err:
                    return Response({'error': err}, status=status.HTTP_400_BAD_REQUEST)
            fields['avatar'] = avatar
        for key, allowed in (('language', SUPPORTED_LANGUAGES), ('theme', SUPPORTED_THEMES)):
            if key in request.data:
                if request.data[key] not in allowed:
                    return Response({'error': f'{key} inválido'}, status=status.HTTP_400_BAD_REQUEST)
                fields[key] = request.data[key]
        if fields:
            User.objects.filter(pk=u.pk).update(**fields)
            u.refresh_from_db()
        return Response({
            'id':     str(u.id),
            'name':   u.name,
            'email':  u.email,
            'role':   u.role,
            'avatar': u.avatar,
            'language': u.language,
            'theme':    u.theme,
        })


class PasswordChangeView(APIView):
    """PATCH /auth/me/password/ — cambia la contraseña del usuario autenticado."""

    def post(self, request):
        """Cambia la contraseña del usuario autenticado tras verificar la actual."""
        user             = request.user
        current_password = request.data.get('current_password', '')
        new_password     = request.data.get('new_password', '')

        if not current_password or not new_password:
            return Response(
                {'error': 'current_password y new_password son requeridos'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        if len(new_password) < 8:
            return Response(
                {'error': 'La nueva contraseña debe tener al menos 8 caracteres'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        if not bcrypt_lib.checkpw(current_password.encode('utf-8'), user.password.encode('utf-8')):
            return Response(
                {'error': 'La contraseña actual es incorrecta'},
                status=status.HTTP_400_BAD_REQUEST,
            )

        error = password_error(new_password, user)
        if error:
            return Response({'error': error}, status=status.HTTP_400_BAD_REQUEST)

        hashed = bcrypt_lib.hashpw(new_password.encode('utf-8'), bcrypt_lib.gensalt(12)).decode('utf-8')
        User.objects.filter(pk=user.pk).update(password=hashed)
        user.password = hashed
        # Las demás sesiones quedan cerradas; esta sigue con los tokens nuevos
        return Response({'message': 'Contraseña actualizada correctamente', **_build_tokens(user)})


_RESET_GENERIC_MSG = {'message': 'Si el correo está registrado recibirás un enlace.'}


class UserDetailView(APIView):
    """Activar, desactivar o desbloquear una cuenta, solo para SUPERADMIN."""

    permission_classes = [IsSuperAdmin]

    def patch(self, request, pk):
        """Acepta `is_active`; `locked_until: null` o `failed_attempts: 0` desbloquean la cuenta."""
        user = User.objects.filter(pk=pk).first()
        if user is None:
            return Response({'error': 'Usuario no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        changes = {}
        if 'is_active' in request.data:
            active = request.data['is_active']
            if not isinstance(active, bool):
                return Response({'error': 'is_active debe ser true o false'}, status=status.HTTP_400_BAD_REQUEST)
            if not active and user.pk == request.user.pk:
                return Response({'error': 'No puedes desactivar tu propia cuenta'},
                                status=status.HTTP_400_BAD_REQUEST)
            changes['is_active'] = active
        if 'locked_until' in request.data or 'failed_attempts' in request.data:
            changes.update(locked_until=None, failed_attempts=0)
        if not changes:
            return Response({'error': 'Nada que actualizar'}, status=status.HTTP_400_BAD_REQUEST)
        User.objects.filter(pk=user.pk).update(**changes)
        return Response({'message': 'Usuario actualizado'})


class UserPasswordResetView(APIView):
    """Envía a un usuario el enlace para crear una contraseña nueva, solo para SUPERADMIN."""

    permission_classes = [IsSuperAdmin]

    def post(self, request, pk):
        """Invalida los enlaces anteriores y manda uno nuevo por correo."""
        user = User.objects.filter(pk=pk).first()
        if user is None:
            return Response({'error': 'Usuario no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        return _send_reset_link(user) or Response({'message': 'Enlace enviado'})


def unusable_password():
    """Huella de una clave que nadie conoce: la cuenta no sirve hasta que su dueño elija la suya."""
    return bcrypt_lib.hashpw(secrets.token_urlsafe(32).encode(), bcrypt_lib.gensalt(12)).decode()


def send_activation(user):
    """Manda el enlace de primer acceso. Indica si salió el correo."""
    return _send_reset_link(user, timedelta(days=3), _send_activation_email) is None


def _send_reset_link(user, duration=timedelta(hours=1), send=None):
    """Crea un enlace de un solo uso y lo envía. Devuelve la respuesta de error, o None si salió bien."""
    token      = secrets.token_urlsafe(32)
    expires_at = timezone.now() + duration

    try:
        with connection.cursor() as cursor:
            # Invalidar tokens anteriores
            cursor.execute(
                "UPDATE password_reset_token SET used = TRUE WHERE user_id = %s AND used = FALSE",
                [str(user.id)],
            )
            cursor.execute(
                "INSERT INTO password_reset_token (user_id, token, expires_at) VALUES (%s, %s, %s)",
                [str(user.id), token, expires_at],
            )
    except (ProgrammingError, OperationalError) as exc:
        logger.error('password_reset_token DB error: %s', exc)
        return Response(
            {'error': 'Error interno. Contacta al administrador.'},
            status=status.HTTP_500_INTERNAL_SERVER_ERROR,
        )

    reset_url = f"{settings.FRONTEND_URL.rstrip('/')}/reset-password?token={token}"

    try:
        (send or _send_reset_email)(user.email, user.name, reset_url, user.language)
    except Exception as exc:
        # Loguear internamente, nunca exponer detalles SMTP al cliente
        logger.error('Error enviando reset email a %s: %s', user.email, exc)
        return Response(
            {'error': 'No se pudo enviar el correo. Intenta de nuevo más tarde.'},
            status=status.HTTP_500_INTERNAL_SERVER_ERROR,
        )
    return None


class PasswordResetRequestView(APIView):
    """Solicitud pública de recuperación de contraseña."""

    throttle_scope = 'password-reset'

    permission_classes = [AllowAny]

    @extend_schema(
        summary='Solicitar enlace de recuperación de contraseña',
        request={'application/json': {'type': 'object', 'properties': {'email': {'type': 'string'}}}},
        responses={200: OpenApiTypes.OBJECT, 400: OpenApiTypes.OBJECT},
        tags=['auth'],
    )
    def post(self, request):
        """
        Envía un enlace de un solo uso válido por una hora. La respuesta es la misma exista o no el
        correo, para no revelar qué cuentas hay.
        """
        email = request.data.get('email', '').strip().lower()
        if not email:
            return Response({'error': 'Email requerido'}, status=status.HTTP_400_BAD_REQUEST)

        user = User.objects.find_by_email(email)
        if user is None:
            # No revelar si el email existe o no
            return Response(_RESET_GENERIC_MSG)

        # Un correo cada dos minutos como máximo: nadie puede llenarle la bandeja a otro
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT 1 FROM password_reset_token WHERE user_id = %s AND used = FALSE "
                "AND created_at > NOW() - INTERVAL '2 minutes'",
                [str(user.id)],
            )
            if cursor.fetchone():
                return Response(_RESET_GENERIC_MSG)

        error = _send_reset_link(user)
        if error:
            return error

        return Response(_RESET_GENERIC_MSG)


class PasswordResetConfirmView(APIView):
    """Confirmación pública de la nueva contraseña."""

    throttle_scope = 'password-reset'

    permission_classes = [AllowAny]

    @extend_schema(
        summary='Confirmar nueva contraseña con token de recuperación',
        request={'application/json': {'type': 'object', 'properties': {
            'token':    {'type': 'string'},
            'password': {'type': 'string', 'minLength': 8},
        }}},
        responses={200: OpenApiTypes.OBJECT, 400: OpenApiTypes.OBJECT},
        tags=['auth'],
    )
    def post(self, request):
        """
        Aplica la nueva contraseña si el token es válido, levanta el bloqueo de la cuenta y marca el
        token como usado.
        """
        token    = request.data.get('token', '').strip()
        # NO aplicar .strip() a la contraseña — puede tener espacios intencionales
        password = request.data.get('password', '')

        if not token or not password:
            return Response(
                {'error': 'Token y contraseña requeridos'},
                status=status.HTTP_400_BAD_REQUEST,
            )

        if len(password) < 8:
            return Response(
                {'error': 'La contraseña debe tener al menos 8 caracteres'},
                status=status.HTTP_400_BAD_REQUEST,
            )

        try:
            with connection.cursor() as cursor:
                cursor.execute(
                    """
                    SELECT user_id FROM password_reset_token
                    WHERE token = %s AND used = FALSE AND expires_at > NOW()
                    LIMIT 1
                    """,
                    [token],
                )
                row = cursor.fetchone()
        except (ProgrammingError, OperationalError) as exc:
            logger.error('password_reset_token DB error (confirm): %s', exc)
            return Response(
                {'error': 'Error interno. Contacta al administrador.'},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR,
            )

        if not row:
            return Response(
                {'error': 'El enlace es inválido o ya expiró. Solicita uno nuevo.'},
                status=status.HTTP_400_BAD_REQUEST,
            )

        user_id = row[0]

        try:
            user = User.objects.get(pk=user_id)
        except User.DoesNotExist:
            return Response(
                {'error': 'Usuario no encontrado.'},
                status=status.HTTP_404_NOT_FOUND,
            )

        error = password_error(password, user)
        if error:
            return Response({'error': error}, status=status.HTTP_400_BAD_REQUEST)

        hashed = bcrypt_lib.hashpw(password.encode('utf-8'), bcrypt_lib.gensalt(12)).decode('utf-8')

        # Actualizar contraseña y limpiar bloqueo de cuenta en una sola operación
        User.objects.filter(pk=user_id).update(
            password=hashed,
            failed_attempts=0,
            locked_until=None,
        )

        with connection.cursor() as cursor:
            cursor.execute(
                "UPDATE password_reset_token SET used = TRUE WHERE token = %s",
                [token],
            )

        return Response({'message': 'Contraseña actualizada correctamente.'})
