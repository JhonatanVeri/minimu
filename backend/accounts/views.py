"""
Archivo      : accounts/views.py
Descripción  : Vistas de autenticación — login con 2FA, OTP por correo,
               recuperación de contraseña, gestión de usuarios y TOTP.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, simplejwt, bcrypt, drf-spectacular
"""

from django.utils import timezone
from django.core.mail import EmailMultiAlternatives
from django.db import connection, ProgrammingError, OperationalError
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from rest_framework.permissions import AllowAny
from drf_spectacular.utils import extend_schema
from drf_spectacular.types import OpenApiTypes
import bcrypt as bcrypt_lib
import random
import string
import math
import secrets
import logging
from datetime import timedelta

logger = logging.getLogger(__name__)

from .models import User, TOTPDevice
from .serializers import LoginSerializer, TOTPSetupSerializer, TOTPVerifySerializer
from config.permissions import IsSuperAdmin


def _build_tokens(user):
    from rest_framework_simplejwt.tokens import RefreshToken
    refresh = RefreshToken.for_user(user)
    refresh['role']  = user.role
    refresh['name']  = user.name
    refresh['email'] = user.email
    return {
        'access':  str(refresh.access_token),
        'refresh': str(refresh),
    }


def _generate_otp():
    return ''.join(random.choices(string.digits, k=6))


def _send_otp_email(email, code, name):
    html = f"""<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"></head>
<body style="margin:0;padding:0;background:#f0f7eb;font-family:'Segoe UI',Arial,sans-serif;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background:#f0f7eb;padding:40px 20px;">
    <tr><td align="center">
      <table width="480" cellpadding="0" cellspacing="0" style="background:#ffffff;border-radius:20px;overflow:hidden;box-shadow:0 4px 24px rgba(29,53,40,0.10);">
        <tr><td style="background:linear-gradient(135deg,#1d3528,#2a4a36);padding:36px 40px;text-align:center;">
          <div style="font-size:28px;font-weight:900;color:#ffffff;letter-spacing:3px;margin-bottom:4px;">MINIMU</div>
          <div style="font-size:11px;color:rgba(255,255,255,0.5);letter-spacing:2px;text-transform:uppercase;">Plataforma Académica Institucional</div>
        </td></tr>
        <tr><td style="padding:40px 40px 32px;">
          <p style="margin:0 0 8px;font-size:15px;color:#6b8070;">Hola, <strong style="color:#1d3528;">{name}</strong></p>
          <p style="margin:0 0 32px;font-size:14px;color:#6b8070;line-height:1.6;">Recibimos una solicitud de acceso a tu cuenta. Usa el siguiente código para completar tu inicio de sesión.</p>
          <div style="background:#f0f7eb;border:2px dashed #C9A84C;border-radius:14px;padding:28px;text-align:center;margin-bottom:32px;">
            <div style="font-size:11px;font-weight:700;color:#6b8070;letter-spacing:2px;text-transform:uppercase;margin-bottom:12px;">Tu código de acceso</div>
            <div style="font-size:42px;font-weight:900;color:#1d3528;letter-spacing:12px;font-family:'Courier New',monospace;">{code}</div>
            <div style="font-size:11px;color:#9aab9f;margin-top:12px;">⏱ Válido por <strong style="color:#C9A84C;">10 minutos</strong></div>
          </div>
          <p style="margin:0 0 12px;font-size:12px;color:#9aab9f;line-height:1.6;">Si no solicitaste este código, puedes ignorar este mensaje.</p>
          <p style="margin:0;font-size:12px;color:#ef4444;font-weight:600;">⚠️ Nunca compartas este código con nadie.</p>
        </td></tr>
        <tr><td style="background:#f7faf7;padding:20px 40px;border-top:1px solid #e5ede5;">
          <p style="margin:0;font-size:11px;color:#9aab9f;text-align:center;">© 2026 MINIMU · Sistema de Gestión Académica</p>
        </td></tr>
      </table>
    </td></tr>
  </table>
</body>
</html>"""
    msg = EmailMultiAlternatives(
        subject='Tu código de verificación MINIMU',
        body=f'Hola {name},\n\nTu código: {code}\n\nExpira en 10 minutos.\n\n— Equipo MINIMU',
        from_email=None,
        to=[email],
    )
    msg.attach_alternative(html, "text/html")
    msg.send(fail_silently=False)


def _send_reset_email(email, name, reset_url):
    html = f"""<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"></head>
<body style="margin:0;padding:0;background:#f0f7eb;font-family:'Segoe UI',Arial,sans-serif;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background:#f0f7eb;padding:40px 20px;">
    <tr><td align="center">
      <table width="480" cellpadding="0" cellspacing="0" style="background:#ffffff;border-radius:20px;overflow:hidden;box-shadow:0 4px 24px rgba(29,53,40,0.10);">
        <tr><td style="background:linear-gradient(135deg,#1d3528,#2a4a36);padding:36px 40px;text-align:center;">
          <div style="font-size:28px;font-weight:900;color:#ffffff;letter-spacing:3px;margin-bottom:4px;">MINIMU</div>
          <div style="font-size:11px;color:rgba(255,255,255,0.5);letter-spacing:2px;text-transform:uppercase;">Plataforma Académica Institucional</div>
        </td></tr>
        <tr><td style="padding:40px 40px 32px;">
          <p style="margin:0 0 8px;font-size:15px;color:#6b8070;">Hola, <strong style="color:#1d3528;">{name}</strong></p>
          <p style="margin:0 0 32px;font-size:14px;color:#6b8070;line-height:1.6;">Recibimos una solicitud para restablecer la contraseña de tu cuenta en MINIMU. Haz clic en el botón para crear una nueva contraseña.</p>
          <div style="text-align:center;margin-bottom:32px;">
            <a href="{reset_url}" style="display:inline-block;padding:16px 40px;background:linear-gradient(135deg,#2E5E1E,#3d7a25);color:#ffffff;font-size:14px;font-weight:700;text-decoration:none;border-radius:30px;box-shadow:0 6px 20px rgba(46,94,30,0.30);letter-spacing:1px;">
              RESTABLECER CONTRASEÑA
            </a>
          </div>
          <div style="background:#f0f7eb;border:2px dashed #C9A84C;border-radius:14px;padding:16px 20px;margin-bottom:24px;">
            <div style="font-size:10px;font-weight:700;color:#6b8070;letter-spacing:2px;text-transform:uppercase;margin-bottom:6px;">O copia este enlace</div>
            <div style="font-size:11px;color:#1d3528;word-break:break-all;font-family:'Courier New',monospace;">{reset_url}</div>
          </div>
          <p style="margin:0 0 8px;font-size:12px;color:#9aab9f;line-height:1.6;">Este enlace expira en <strong style="color:#C9A84C;">1 hora</strong>.</p>
          <p style="margin:0;font-size:12px;color:#9aab9f;line-height:1.6;">Si no solicitaste este cambio, puedes ignorar este correo. Tu cuenta permanece segura.</p>
        </td></tr>
        <tr><td style="background:#f7faf7;padding:20px 40px;border-top:1px solid #e5ede5;">
          <p style="margin:0;font-size:11px;color:#9aab9f;text-align:center;">© 2026 MINIMU · Sistema de Gestión Académica</p>
        </td></tr>
      </table>
    </td></tr>
  </table>
</body>
</html>"""
    msg = EmailMultiAlternatives(
        subject='Restablece tu contraseña en MINIMU',
        body=f'Hola {name},\n\nEnlace: {reset_url}\n\nExpira en 1 hora.\n\n— Equipo MINIMU',
        from_email=None,
        to=[email],
    )
    msg.attach_alternative(html, "text/html")
    msg.send(fail_silently=False)


MAX_FAILED_ATTEMPTS = 5
LOCKOUT_MINUTES     = 15


class LoginView(APIView):
    permission_classes = [AllowAny]

    @extend_schema(
        summary='Login de usuario',
        request=LoginSerializer,
        responses={200: OpenApiTypes.OBJECT, 401: OpenApiTypes.OBJECT, 403: OpenApiTypes.OBJECT},
        tags=['auth'],
    )
    def post(self, request):
        serializer = LoginSerializer(data=request.data)
        if not serializer.is_valid():
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

        email    = serializer.validated_data['email']
        password = serializer.validated_data['password']

        try:
            user = User.objects.get(email=email)
        except User.DoesNotExist:
            return Response({'error': 'Credenciales inválidas'}, status=status.HTTP_401_UNAUTHORIZED)

        if not user.is_active:
            return Response({'error': 'Usuario inactivo'}, status=status.HTTP_403_FORBIDDEN)

        if user.locked_until and user.locked_until > timezone.now():
            return Response({'error': 'Cuenta bloqueada temporalmente'}, status=status.HTTP_403_FORBIDDEN)

        if not bcrypt_lib.checkpw(password.encode('utf-8'), user.password.encode('utf-8')):
            new_attempts = user.failed_attempts + 1
            locked_until = None
            if new_attempts >= MAX_FAILED_ATTEMPTS:
                locked_until = timezone.now() + timedelta(minutes=LOCKOUT_MINUTES)
            User.objects.filter(pk=user.pk).update(
                failed_attempts=new_attempts, locked_until=locked_until
            )
            return Response({'error': 'Credenciales inválidas'}, status=status.HTTP_401_UNAUTHORIZED)

        User.objects.filter(pk=user.pk).update(
            failed_attempts=0, locked_until=None, last_login=timezone.now()
        )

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
                [str(user.id), code, expires_at]
            )

        try:
            _send_otp_email(user.email, code, user.name)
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
    @extend_schema(summary='Logout', request=None, responses={200: OpenApiTypes.OBJECT}, tags=['auth'])
    def post(self, request):
        from rest_framework_simplejwt.tokens import RefreshToken, TokenError
        refresh_token = request.data.get('refresh')
        if refresh_token:
            try:
                token = RefreshToken(refresh_token)
                token.blacklist()
            except TokenError:
                return Response({'error': 'Token inválido'}, status=status.HTTP_400_BAD_REQUEST)
        return Response({'message': 'Sesión cerrada'})


class TOTPSetupView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        return Response(
            {'error': 'El código se envía por correo automáticamente al hacer login.'},
            status=status.HTTP_410_GONE
        )


class TOTPVerifyView(APIView):
    permission_classes = [AllowAny]

    @extend_schema(
        summary='Verificar código 2FA por correo',
        request=TOTPVerifySerializer,
        responses={200: OpenApiTypes.OBJECT, 401: OpenApiTypes.OBJECT},
        tags=['auth'],
    )
    def post(self, request):
        serializer = TOTPVerifySerializer(data=request.data)
        if not serializer.is_valid():
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

        user_id = serializer.validated_data['user_id']
        code    = serializer.validated_data['code']

        try:
            user = User.objects.get(pk=user_id)
        except User.DoesNotExist:
            return Response({'error': 'Usuario no encontrado'}, status=status.HTTP_404_NOT_FOUND)

        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT id FROM email_otp
                WHERE user_id = %s AND code = %s AND used = FALSE AND expires_at > NOW()
                ORDER BY created_at DESC LIMIT 1
                """,
                [str(user_id), code]
            )
            row = cursor.fetchone()

        if not row:
            return Response({'error': 'Código inválido o expirado'}, status=status.HTTP_401_UNAUTHORIZED)

        with connection.cursor() as cursor:
            cursor.execute("UPDATE email_otp SET used = TRUE WHERE id = %s", [str(row[0])])

        return Response({
            **_build_tokens(user),
            'user': {'id': str(user.id), 'name': user.name, 'email': user.email, 'role': user.role}
        })


class UserListView(APIView):
    permission_classes = [IsSuperAdmin]

    def get(self, request):
        users = User.objects.all().order_by('-created_at')
        data = [
            {
                'id':           str(u.id),
                'name':         u.name,
                'email':        u.email,
                'role':         u.role,
                'is_active':    u.is_active,
                'requires_2fa': u.requires_2fa,
                'created_at':   u.created_at.isoformat() if u.created_at else None,
            }
            for u in users
        ]
        return Response(data)

    def post(self, request):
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

        valid_roles = {'SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER', 'STUDENT', 'PARENT'}
        if role not in valid_roles:
            return Response(
                {'error': f'Rol inválido. Opciones: {", ".join(sorted(valid_roles))}'},
                status=status.HTTP_400_BAD_REQUEST,
            )

        if User.objects.filter(email=email).exists():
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

    # NSFW detection — requires: pip install nudenet
    try:
        from nudenet import NudeDetector
        import tempfile, os
        detector = NudeDetector()
        suffix = '.jpg' if raw[:3] == b'\xff\xd8\xff' else '.png'
        with tempfile.NamedTemporaryFile(delete=False, suffix=suffix) as f:
            f.write(raw)
            tmp = f.name
        try:
            detections = detector.detect(tmp)
            nsfw = {
                'FEMALE_BREAST_EXPOSED', 'FEMALE_GENITALIA_EXPOSED',
                'MALE_GENITALIA_EXPOSED', 'BUTTOCKS_EXPOSED',
                'ANUS_EXPOSED',
            }
            for d in detections:
                if d.get('class') in nsfw and d.get('score', 0) > 0.45:
                    return 'La imagen contiene contenido inapropiado y no puede usarse como foto de perfil.'
        finally:
            os.unlink(tmp)
    except ImportError:
        pass  # nudenet no instalado — solo se aplican las validaciones básicas

    return None


class UserMeView(APIView):
    """GET / PATCH del usuario autenticado (perfil + avatar)."""

    def get(self, request):
        u = request.user
        return Response({
            'id':     str(u.id),
            'name':   u.name,
            'email':  u.email,
            'role':   u.role,
            'avatar': u.avatar,
        })

    def patch(self, request):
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
        if fields:
            User.objects.filter(pk=u.pk).update(**fields)
            u.refresh_from_db()
        return Response({
            'id':     str(u.id),
            'name':   u.name,
            'email':  u.email,
            'role':   u.role,
            'avatar': u.avatar,
        })


class PasswordChangeView(APIView):
    """PATCH /auth/me/password/ — cambia la contraseña del usuario autenticado."""

    def post(self, request):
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

        hashed = bcrypt_lib.hashpw(new_password.encode('utf-8'), bcrypt_lib.gensalt(12)).decode('utf-8')
        User.objects.filter(pk=user.pk).update(password=hashed)
        return Response({'message': 'Contraseña actualizada correctamente'})


_RESET_GENERIC_MSG = {'message': 'Si el correo está registrado recibirás un enlace.'}


class PasswordResetRequestView(APIView):
    permission_classes = [AllowAny]

    @extend_schema(
        summary='Solicitar enlace de recuperación de contraseña',
        request={'application/json': {'type': 'object', 'properties': {'email': {'type': 'string'}}}},
        responses={200: OpenApiTypes.OBJECT, 400: OpenApiTypes.OBJECT},
        tags=['auth'],
    )
    def post(self, request):
        email = request.data.get('email', '').strip().lower()
        if not email:
            return Response({'error': 'Email requerido'}, status=status.HTTP_400_BAD_REQUEST)

        try:
            user = User.objects.get(email=email)
        except User.DoesNotExist:
            # No revelar si el email existe o no
            return Response(_RESET_GENERIC_MSG)

        token      = secrets.token_urlsafe(32)
        expires_at = timezone.now() + timedelta(hours=1)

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

        from django.conf import settings as django_settings
        frontend_url = getattr(django_settings, 'FRONTEND_URL', 'http://localhost:8080')
        # Flutter web uses hash routing by default: /#/route
        reset_url    = f"{frontend_url}/#/reset-password?token={token}"

        try:
            _send_reset_email(user.email, user.name, reset_url)
        except Exception as exc:
            # Loguear internamente, nunca exponer detalles SMTP al cliente
            logger.error('Error enviando reset email a %s: %s', email, exc)
            return Response(
                {'error': 'No se pudo enviar el correo. Intenta de nuevo más tarde.'},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR,
            )

        return Response(_RESET_GENERIC_MSG)


class PasswordResetConfirmView(APIView):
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