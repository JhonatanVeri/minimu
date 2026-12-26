"""Pruebas del código OTP y del comando que invalida contraseñas predecibles."""

from io import StringIO

import bcrypt
import pytest
from django.core.management import call_command

from accounts.tests.factories import UserFactory
from accounts.views import _generate_otp

pytestmark = pytest.mark.django_db


def test_otp_son_seis_digitos():
    codigo = _generate_otp()
    assert len(codigo) == 6 and codigo.isdigit()


def _cuenta(email, role, clave):
    hashed = bcrypt.hashpw(clave.encode(), bcrypt.gensalt(4)).decode()
    return UserFactory(email=email, role=role, password=hashed)


def _sirve(user, clave):
    user.refresh_from_db()
    return bcrypt.checkpw(clave.encode(), user.password.encode())


def test_solo_invalida_las_predecibles_y_solo_con_aplicar():
    docente = _cuenta('luz@colegio.co', 'TEACHER', 'Teacherluz123!')
    acudiente = _cuenta('papa@correo.co', 'PARENT', 'Parent123!')
    segura = _cuenta('sol@colegio.co', 'STUDENT', 'una-clave-propia')

    salida = StringIO()
    call_command('revisar_contrasenas', stdout=salida)
    assert '2 cuenta(s)' in salida.getvalue() and _sirve(docente, 'Teacherluz123!')

    call_command('revisar_contrasenas', '--aplicar', stdout=StringIO())
    assert not _sirve(docente, 'Teacherluz123!') and not _sirve(acudiente, 'Parent123!')
    assert _sirve(segura, 'una-clave-propia')
