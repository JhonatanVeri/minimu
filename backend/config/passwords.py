"""
Archivo      : config/passwords.py
Descripción  : Generación de contraseñas temporales para cuentas creadas por terceros.
"""

import secrets


def generate_temp_password() -> str:
    """Contraseña temporal aleatoria de 16 caracteres, imposible de deducir de los datos del usuario."""
    return secrets.token_urlsafe(12)
