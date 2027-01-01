"""Enlaces de activación, sesión en cookie, listados por páginas y borrado de materias."""
import re

import pytest
from django.core import mail

from academic.models import Grade, Subject
from accounts.models import User
from accounts.tests.factories import UserFactory
from accounts.views import _hash_otp
from conftest import make_jwt
from institutions.models import Institution, StaffMembership

pytestmark = pytest.mark.django_db


def _auth(user):
    return {'HTTP_AUTHORIZATION': f'Bearer {make_jwt(user)}'}


@pytest.fixture
def colegio():
    institution = Institution.objects.create(name='Colegio de prueba', nit='900-activa')
    rector = UserFactory(role='RECTOR', requires_2fa=True)
    StaffMembership.objects.create(user=rector, institution=institution, role='RECTOR')
    return institution, rector


def test_el_alta_manda_un_enlace_y_no_entrega_contrasenas(client, colegio):
    institution, rector = colegio
    respuesta = client.post(
        '/api/institutions/teachers/', {'name': 'Ana Ruiz', 'email': 'ana@test.minimu.com',
                                        'institution_id': str(institution.pk)},
        content_type='application/json', **_auth(rector))
    assert respuesta.status_code == 201, respuesta.content
    assert respuesta.json()['activation_sent'] is True
    assert 'temp_password' not in respuesta.json()

    token = re.search(r'reset-password\?token=([\w-]+)', mail.outbox[-1].body).group(1)
    assert client.post('/api/auth/password/confirm/', {'token': token, 'password': 'Clave-larga-y-rara-42'},
                       content_type='application/json').status_code == 200
    assert client.post('/api/auth/password/confirm/', {'token': token, 'password': 'Otra-clave-larga-43'},
                       content_type='application/json').status_code == 400


def test_la_web_recibe_el_refresh_solo_en_una_cookie(client):
    user = UserFactory()
    from django.db import connection
    with connection.cursor() as cursor:
        cursor.execute("INSERT INTO email_otp (user_id, code, expires_at) "
                       "VALUES (%s, %s, NOW() + INTERVAL '10 minutes')", [str(user.pk), _hash_otp('123456')])
    entrada = client.post('/api/auth/2fa/verify/', {'user_id': str(user.pk), 'code': '123456'},
                          content_type='application/json', HTTP_X_SESSION='cookie')
    assert entrada.status_code == 200, entrada.content
    assert 'refresh' not in entrada.json()
    cookie = entrada.cookies['minimu_refresh']
    assert cookie['httponly'] and cookie['samesite'] == 'Strict' and cookie['path'] == '/api/auth/'

    # Sin la cabecera propia la cookie no sirve
    assert client.post('/api/auth/refresh/', {}, content_type='application/json').status_code == 400
    renovada = client.post('/api/auth/refresh/', {}, content_type='application/json', HTTP_X_SESSION='cookie')
    assert renovada.status_code == 200 and renovada.json()['access'] and 'refresh' not in renovada.json()

    salida = client.post('/api/auth/logout/', {}, content_type='application/json', HTTP_X_SESSION='cookie',
                         HTTP_AUTHORIZATION=f"Bearer {renovada.json()['access']}")
    assert salida.status_code == 200 and salida.cookies['minimu_refresh'].value == ''


def test_los_listados_aceptan_paginas_y_busqueda(client):
    jefe = UserFactory(role='SUPERADMIN')
    for nombre in ('Zoila Vera', 'Amparo Diaz'):
        UserFactory(name=nombre)
    pagina = client.get('/api/auth/users/?page_size=1', **_auth(jefe))
    assert len(pagina.json()) == 1
    assert int(pagina['X-Total-Count']) == User.objects.count()
    assert [u['name'] for u in client.get('/api/auth/users/?search=zoila', **_auth(jefe)).json()] == ['Zoila Vera']


def test_una_materia_se_edita_y_se_borra(client, colegio):
    institution, rector = colegio
    grade = Grade.objects.create(institution=institution, name='Décimo')
    subject = Subject.objects.create(institution=institution, grade=grade, name='Fisica')
    ruta = f'/api/academic/subjects/{subject.pk}/'
    assert client.patch(ruta, {'name': 'Física'}, content_type='application/json',
                        **_auth(rector)).json()['name'] == 'Física'
    ajeno = UserFactory(role='RECTOR')
    assert client.delete(ruta, **_auth(ajeno)).status_code == 404
    assert client.delete(ruta, **_auth(rector)).status_code == 204
