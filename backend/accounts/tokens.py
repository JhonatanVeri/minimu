"""
Renovación de tokens que respeta la revocación: simplejwt solo la comprueba en el token de acceso.
"""
from rest_framework_simplejwt.exceptions import AuthenticationFailed
from rest_framework_simplejwt.serializers import TokenRefreshSerializer
from rest_framework_simplejwt.settings import api_settings
from rest_framework_simplejwt.utils import get_md5_hash_password
from rest_framework_simplejwt.views import TokenRefreshView

from .authentication import is_suspended
from .models import User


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
