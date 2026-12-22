"""
Configuración compartida de pytest.

Los modelos son managed=False: la estructura de la base vive en schema.sql, que
se aplica ANTES de correr pytest (ver .github/workflows/backend.yml). Por eso
no se crea ni se destruye la base de pruebas; cada test corre dentro de una
transacción que se revierte al terminar (marca django_db).
"""

import pytest


@pytest.fixture(scope='session')
def django_db_setup():
    """Usa la base ya creada con schema.sql en lugar de crear una nueva."""


def make_jwt(user) -> str:
    """Access token JWT de `user` con los claims que emite el login."""
    from rest_framework_simplejwt.tokens import RefreshToken

    refresh = RefreshToken.for_user(user)
    refresh['role'] = user.role
    refresh['name'] = user.name
    refresh['email'] = user.email
    return str(refresh.access_token)
