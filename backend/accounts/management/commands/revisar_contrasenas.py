"""
Archivo      : accounts/management/commands/revisar_contrasenas.py
Descripción  : Busca cuentas que aún usan las contraseñas predecibles que el sistema
               asignaba antes de generar contraseñas temporales aleatorias.
"""

import bcrypt
from django.core.management.base import BaseCommand

from accounts.models import User
from config.passwords import generate_temp_password

_PREFIJOS = {'TEACHER': 'Teacher', 'STUDENT': 'Student', 'PARENT': 'Parent'}


def _predecibles(user):
    """Contraseñas que el sistema pudo haber puesto a esta cuenta."""
    prefijo = _PREFIJOS.get(user.role)
    if not prefijo:
        return []
    candidatas = [f"{prefijo}{user.email.split('@')[0]}123!"]
    if user.role == 'PARENT':
        candidatas.append('Parent123!')
    return candidatas


def _la_usa(user):
    for clave in _predecibles(user):
        try:
            if bcrypt.checkpw(clave.encode(), user.password.encode()):
                return True
        except ValueError:  # el hash guardado no es de bcrypt
            return False
    return False


class Command(BaseCommand):
    help = 'Lista las cuentas con contraseña predecible; con --aplicar las invalida.'

    def add_arguments(self, parser):
        parser.add_argument('--aplicar', action='store_true',
                            help='reemplaza esas contraseñas por una aleatoria que nadie conoce')

    def handle(self, *args, **options):
        afectadas = [u for u in User.objects.filter(role__in=_PREFIJOS).iterator() if _la_usa(u)]
        for user in afectadas:
            self.stdout.write(f'{user.role:8} {user.email}')
            if options['aplicar']:
                nueva = bcrypt.hashpw(generate_temp_password().encode(), bcrypt.gensalt(12))
                User.objects.filter(pk=user.pk).update(password=nueva.decode())
        self.stdout.write(f'{len(afectadas)} cuenta(s) con contraseña predecible.')
        if afectadas and not options['aplicar']:
            self.stdout.write('No se cambió nada. Ejecuta con --aplicar para invalidarlas.')
        elif afectadas:
            self.stdout.write('Invalidadas: cada persona debe usar "Olvidé mi contraseña".')
