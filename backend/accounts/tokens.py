"""
Renovación de tokens que respeta la revocación: simplejwt solo la comprueba en el token de acceso.
"""
from django.conf import settings
from rest_framework_simplejwt.exceptions import AuthenticationFailed, InvalidToken, TokenError
from rest_framework_simplejwt.serializers import TokenRefreshSerializer
from rest_framework.response import Response
from rest_framework_simplejwt.settings import api_settings
from rest_framework_simplejwt.utils import get_md5_hash_password
from rest_framework_simplejwt.views import TokenRefreshView

from .authentication import is_suspended
from .models import User


COOKIE = 'minimu_refresh'
_COOKIE_PATH = '/api/auth/'


def wants_cookie(request):
    """La web pide la sesión en cookie; la cabecera propia impide que otro sitio la use."""
    return request.headers.get('X-Session') == 'cookie'


def move_refresh_to_cookie(request, response):
    """Saca el refresh del cuerpo, donde un script podría leerlo."""
    if wants_cookie(request) and 'refresh' in response.data:
        response.set_cookie(
            COOKIE, response.data.pop('refresh'), path=_COOKIE_PATH, httponly=True, samesite='Strict',
            secure=settings.SESSION_COOKIE_SECURE_REFRESH,
            max_age=int(api_settings.REFRESH_TOKEN_LIFETIME.total_seconds()),
        )
    return response


def drop_refresh_cookie(response):
    response.delete_cookie(COOKIE, path=_COOKIE_PATH, samesite='Strict')
    return response


class _RefreshSerializer(TokenRefreshSerializer):
    def validate(self, attrs):
        token = self.token_class(attrs['refresh'])
        user = User.objects.filter(pk=token.payload.get(api_settings.USER_ID_CLAIM)).first()
        if user is None or token.payload.get(api_settings.REVOKE_TOKEN_CLAIM) != get_md5_hash_password(user.password):
            raise AuthenticationFailed('La sesión ya no es válida.', 'password_changed')
        if is_suspended(user):
            raise AuthenticationFailed('La institución está suspendida.', 'institution_suspended')
        return super().validate(attrs)


class RefreshView(TokenRefreshView):
    serializer_class = _RefreshSerializer

    def post(self, request, *args, **kwargs):
        if not wants_cookie(request):
            return super().post(request, *args, **kwargs)
        serializer = self.get_serializer(data={'refresh': request.COOKIES.get(COOKIE) or ''})
        try:
            serializer.is_valid(raise_exception=True)
        except TokenError as exc:
            raise InvalidToken(exc.args[0]) from exc
        return move_refresh_to_cookie(request, Response(dict(serializer.validated_data)))
