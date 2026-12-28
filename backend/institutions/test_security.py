"""Límites de peticiones, sesiones revocables y permisos sobre notas, eventos y avisos."""
from datetime import timedelta
from unittest.mock import patch

import pytest
from django.core.cache import cache
from django.utils import timezone
from rest_framework.test import APIClient
from rest_framework.throttling import SimpleRateThrottle

from accounts.tests.factories import UserFactory
from institutions.test_tenant_isolation import _client, schools  # noqa: F401
from lms.models import Activity, CourseWeek, Submission

pytestmark = pytest.mark.django_db


def _ids(respuesta):
    datos = respuesta.json()
    return {str(x['id']) for x in (datos['results'] if isinstance(datos, dict) else datos)}


def test_el_estudiante_solo_ve_lo_habilitado_y_abierto(schools):  # noqa: F811
    a, _ = schools
    oculta = CourseWeek.objects.create(course=a.course, institution=a.institution, week_number=2, is_enabled=False)
    futura = Activity.objects.create(
        course_week=a.week, course=a.course, institution=a.institution, created_by=a.teacher, title='Futura',
        type='PDF', opens_at=timezone.now() + timedelta(days=1), closes_at=timezone.now() + timedelta(days=2),
    )
    alumno, docente = _client(a.student.user), _client(a.teacher)
    assert str(oculta.id) not in _ids(alumno.get('/api/lms/weeks/'))
    assert str(oculta.id) in _ids(docente.get('/api/lms/weeks/'))
    assert str(futura.id) not in _ids(alumno.get('/api/lms/activities/'))
    assert alumno.get(f'/api/lms/activities/{futura.id}/').status_code == 404
    assert str(futura.id) in _ids(docente.get('/api/lms/activities/'))


def test_el_estudiante_no_escribe_nota_ni_observaciones(schools):  # noqa: F811
    a, _ = schools
    Submission.objects.filter(pk=a.submission.pk).delete()
    respuesta = _client(a.student.user).post('/api/lms/submissions/', {
        'activity': str(a.task.id), 'body_text': 'hola', 'observations': 'Excelente', 'score': 5,
    }, format='json')
    assert respuesta.status_code == 201, respuesta.content
    entrega = Submission.objects.get(pk=respuesta.json()['id'])
    assert not entrega.observations and entrega.score is None


@pytest.mark.parametrize('nota, esperado', [(999, 400), (5.1, 400), (4.5, 200)])
def test_la_nota_debe_estar_en_la_escala_del_colegio(schools, nota, esperado):  # noqa: F811
    a, _ = schools
    respuesta = _client(a.teacher).patch(f'/api/lms/submissions/{a.submission.id}/', {'score': nota}, format='json')
    assert respuesta.status_code == esperado, respuesta.content


def test_un_docente_no_cambia_eventos_ajenos(schools):  # noqa: F811
    a, _ = schools
    ruta = f'/api/calendar/{a.event.id}/'
    assert _client(a.teacher).patch(ruta, {'title': 'otro'}, format='json').status_code == 404
    assert _client(a.teacher).delete(ruta).status_code == 404
    assert _client(a.rector).patch(ruta, {'title': 'otro'}, format='json').status_code == 200


def test_un_docente_no_lee_avisos_ajenos_ni_los_crea(schools):  # noqa: F811
    a, _ = schools
    docente = _client(a.teacher)
    assert _ids(docente.get(f'/api/notifications/?recipient_id={a.rector.id}')) == set()
    assert docente.post('/api/notifications/', {}, format='json').status_code == 403


def _login(email, password):
    return APIClient().post('/api/auth/login/', {'email': email, 'password': password}, format='json')


def test_una_cuenta_inactiva_no_se_delata_sin_la_contrasena():
    user = UserFactory(is_active=False)
    assert _login(user.email, 'otra-clave').json()['code'] == 'INVALID_CREDENTIALS'
    assert _login(user.email, 'Test1234!').json()['code'] == 'ACCOUNT_INACTIVE'


def test_cambiar_la_contrasena_cierra_las_otras_sesiones():
    from accounts.views import _build_tokens

    user = UserFactory()
    viejos = _build_tokens(user)
    cliente = APIClient()
    cliente.credentials(HTTP_AUTHORIZATION=f"Bearer {viejos['access']}")
    nuevos = cliente.post('/api/auth/me/password/', {
        'current_password': 'Test1234!', 'new_password': 'Otra-clave-9'}, format='json').json()

    assert cliente.get('/api/auth/me/').status_code == 401
    anonimo = APIClient()
    assert anonimo.post('/api/auth/refresh/', {'refresh': viejos['refresh']}, format='json').status_code == 401
    assert anonimo.post('/api/auth/refresh/', {'refresh': nuevos['refresh']}, format='json').status_code == 200
    cliente.credentials(HTTP_AUTHORIZATION=f"Bearer {nuevos['access']}")
    assert cliente.get('/api/auth/me/').status_code == 200


def test_el_inicio_de_sesion_tiene_limite():
    cache.clear()
    with patch.dict(SimpleRateThrottle.THROTTLE_RATES, {'login': '3/min'}):
        codigos = [_login('nadie@test.minimu.com', 'x').status_code for _ in range(5)]
    cache.clear()
    assert codigos == [401, 401, 401, 429, 429]


@patch('accounts.views._send_reset_email')
def test_no_se_puede_llenar_la_bandeja_de_otro(correo):
    user = UserFactory()
    for _ in range(3):
        assert APIClient().post('/api/auth/password/reset/', {'email': user.email}, format='json').status_code == 200
    assert correo.call_count == 1
