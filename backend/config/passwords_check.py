"""Aplica AUTH_PASSWORD_VALIDATORS a las contraseñas que escribe una persona."""
from django.contrib.auth.password_validation import validate_password
from django.core.exceptions import ValidationError


def password_error(password, user=None):
    """Primer motivo de rechazo, o None si la contraseña sirve."""
    try:
        validate_password(password, user)
    except ValidationError as exc:
        return exc.messages[0]
    return None
