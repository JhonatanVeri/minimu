"""Gestión de cuentas y personal, colegios suspendidos y enlaces de los correos."""
from unittest.mock import patch

import pytest
from django.test import override_settings
from rest_framework.test import APIClient

from accounts.models import User
from accounts.tests.factories import UserFactory
from accounts.views import _build_tokens
from institutions.models import Institution, StaffMembership
from institutions.test_tenant_isolation import _client, schools  # noqa: F401

pytestmark = pytest.mark.django_db


def test_el_rector_desactiva_a_un_docente_pero_no_a_si_mismo(schools):  # noqa: F811
    a, b = schools
    rector = _client(a.rector)
    docente = StaffMembership.objects.get(user=a.teacher)
    propio = StaffMembership.objects.get(user=a.rector)
    ajeno = StaffMembership.objects.get(user=b.teacher)

    ruta = '/api/institutions/staff/{}/'
    assert rector.patch(ruta.format(docente.id), {'is_active': False}, format='json').status_code == 200
    docente.refresh_from_db()
    assert docente.is_active is False
    assert rector.patch(ruta.format(propio.id), {'is_active': False}, format='json').status_code == 403
    assert rector.patch(ruta.format(ajeno.id), {'is_active': False}, format='json').status_code == 403


@patch('accounts.views._send_reset_email')
def test_solo_el_superadmin_gestiona_usuarios(correo, schools):  # noqa: F811
    a, _ = schools
    ruta = f'/api/auth/users/{a.teacher.id}/'
    assert _client(a.rector).patch(ruta, {'is_active': False}, format='json').status_code == 403

    superadmin = _client(UserFactory(role='SUPERADMIN'))
    User.objects.filter(pk=a.teacher.pk).update(failed_attempts=5)
    assert superadmin.patch(ruta, {'locked_until': None, 'failed_attempts': 0}, format='json').status_code == 200
    assert superadmin.patch(ruta, {'is_active': False}, format='json').status_code == 200
    a.teacher.refresh_from_db()
    assert a.teacher.failed_attempts == 0 and a.teacher.is_active is False

    with override_settings(FRONTEND_URL='https://web.test/'):
        assert superadmin.post(ruta + 'reset-password/').status_code == 200
    assert correo.call_args.args[2].startswith('https://web.test/reset-password?token=')


def test_un_colegio_suspendido_no_entra(schools):  # noqa: F811
    a, b = schools
    User.objects.filter(pk=a.teacher.pk).update(password=UserFactory().password)
    tokens = _build_tokens(a.teacher)
    Institution.objects.filter(pk=a.institution.pk).update(status='SUSPENDED')

    cliente = APIClient()
    cliente.credentials(HTTP_AUTHORIZATION=f"Bearer {tokens['access']}")
    assert cliente.get('/api/auth/me/').status_code == 401
    assert APIClient().post('/api/auth/refresh/', {'refresh': tokens['refresh']}, format='json').status_code == 401
    respuesta = APIClient().post(
        '/api/auth/login/', {'email': a.teacher.email, 'password': 'Test1234!'}, format='json')
    assert respuesta.json()['code'] == 'INSTITUTION_SUSPENDED'
    assert _client(b.teacher).get('/api/auth/me/').status_code == 200


def test_las_notas_viajan_como_numeros(schools):  # noqa: F811
    a, _ = schools
    assert isinstance(_client(a.rector).get(f'/api/grades/{a.record.id}/').json()['score'], float)


def test_el_rector_crea_un_evento_con_solo_la_fecha(schools):  # noqa: F811
    a, _ = schools
    respuesta = _client(a.rector).post('/api/calendar/', {
        'title': 'Izada', 'type': 'PROGRAM', 'starts_at': '2027-02-01', 'ends_at': None,
        'institution': str(a.institution.id), 'audience': 'ALL'}, format='json')
    assert respuesta.status_code == 201, respuesta.content
