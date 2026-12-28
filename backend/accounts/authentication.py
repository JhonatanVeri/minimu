"""
Autenticación por token que además cierra el paso a los usuarios de instituciones suspendidas.
"""
from drf_spectacular.contrib.rest_framework_simplejwt import SimpleJWTScheme
from rest_framework_simplejwt.authentication import JWTAuthentication
from rest_framework_simplejwt.exceptions import AuthenticationFailed

from config.tenancy import institution_ids
from institutions.models import Institution


def is_suspended(user):
    """Indica si todas las instituciones del usuario están suspendidas."""
    ids = institution_ids(user)
    return bool(ids) and not Institution.objects.filter(pk__in=ids, status='ACTIVE').exists()


class Authentication(JWTAuthentication):
    def get_user(self, validated_token):
        user = super().get_user(validated_token)
        if is_suspended(user):
            raise AuthenticationFailed('La institución está suspendida.', 'institution_suspended')
        return user


class AuthenticationScheme(SimpleJWTScheme):
    target_class = 'accounts.authentication.Authentication'
