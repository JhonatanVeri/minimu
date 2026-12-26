"""Pruebas de acceso al chat: nadie ajeno a una conversación puede leerla ni escribir en ella."""

from datetime import date

import pytest
from rest_framework.test import APIClient

from academic.models import AcademicPeriod, Course, Grade, Group, Subject
from accounts.tests.factories import UserFactory
from chat.models import Channel, Conversation, DirectMessage, MessageEditHistory
from config.passwords import generate_temp_password
from conftest import make_jwt
from institutions.models import Institution, StaffMembership

pytestmark = pytest.mark.django_db


def _client(user):
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f'Bearer {make_jwt(user)}')
    return client


@pytest.fixture
def chat():
    """Dos docentes con una conversación y un tercero de la misma institución."""
    institution = Institution.objects.create(name='Colegio de prueba', nit='900-chat-1')
    ana, beto, intruso = UserFactory(), UserFactory(), UserFactory()
    for user in (ana, beto, intruso):
        StaffMembership.objects.create(user=user, institution=institution, role='TEACHER')
    a, b = sorted([ana, beto], key=lambda u: str(u.id))
    conversation = Conversation.objects.create(institution=institution, user_a=a, user_b=b)
    return institution, ana, beto, intruso, conversation


def _url(conversation):
    return f'/api/chat/conversations/{conversation.id}/messages/'


def test_participante_puede_listar(chat):
    _, ana, _, _, conversation = chat
    assert _client(ana).get(_url(conversation)).status_code == 200


def test_ajeno_no_puede_listar_ni_escribir(chat):
    _, _, _, intruso, conversation = chat
    client = _client(intruso)
    assert client.get(_url(conversation)).status_code == 404
    assert client.post(_url(conversation), {'body': 'hola'}, format='json').status_code == 404


def test_ajeno_no_puede_abrir_la_conversacion_de_otros(chat):
    institution, _, _, intruso, conversation = chat
    response = _client(intruso).post('/api/chat/conversations/', {
        'user_a': str(conversation.user_a_id),
        'user_b': str(conversation.user_b_id),
        'institution': str(institution.id),
    }, format='json')
    assert response.status_code == 403


def test_participante_recupera_su_conversacion(chat):
    institution, ana, _, _, conversation = chat
    response = _client(ana).post('/api/chat/conversations/', {
        'user_a': str(conversation.user_a_id),
        'user_b': str(conversation.user_b_id),
        'institution': str(institution.id),
    }, format='json')
    assert response.status_code == 200
    assert response.data['id'] == str(conversation.id)


def test_participante_puede_escribir(chat):
    _, ana, _, _, conversation = chat
    response = _client(ana).post(_url(conversation), {'body': 'hola'}, format='json')
    assert response.status_code == 201


@pytest.fixture
def channel(chat):
    """Canal real de un curso cuyo docente es la primera persona de la conversación."""
    institution, ana, _, intruso, _ = chat
    period = AcademicPeriod.objects.create(
        institution=institution, year=2026, number=1, name='2026-1',
        start_date=date(2026, 1, 1), end_date=date(2026, 6, 30),
    )
    grade = Grade.objects.create(institution=institution, name='Sexto')
    course = Course.objects.create(
        institution=institution, academic_period=period, teacher=ana,
        group=Group.objects.create(institution=institution, grade=grade, name='A'),
        subject=Subject.objects.create(institution=institution, grade=grade, name='Historia'),
    )
    created = Channel.objects.create(course=course, institution=institution, created_by=ana, name='6A')
    return created, ana, intruso


def test_miembro_puede_leer_el_canal(channel):
    created, ana, _ = channel
    assert _client(ana).get(f'/api/chat/channels/{created.id}/messages/').status_code == 200


def test_ajeno_no_puede_leer_ni_escribir_en_el_canal(channel):
    created, _, intruso = channel
    url = f'/api/chat/channels/{created.id}/messages/'
    client = _client(intruso)
    assert client.get(url).status_code == 404
    assert client.post(url, {'body': 'hola'}, format='json').status_code == 404


def test_contrasenas_temporales_distintas_y_largas():
    passwords = {generate_temp_password() for _ in range(50)}
    assert len(passwords) == 50
    assert all(len(p) >= 16 for p in passwords)


def _mensaje(chat):
    _, ana, _, _, conversation = chat
    return DirectMessage.objects.create(conversation=conversation, sender=ana, body='hola')


def test_personal_de_otra_institucion_no_puede_borrar(chat):
    mensaje = _mensaje(chat)
    otra = Institution.objects.create(name='Otro colegio', nit='900-chat-2')
    ajeno = UserFactory()
    StaffMembership.objects.create(user=ajeno, institution=otra, role='TEACHER')
    assert _client(ajeno).delete(f'/api/chat/messages/{mensaje.id}/').status_code == 403


def test_el_autor_puede_borrar_su_mensaje(chat):
    mensaje = _mensaje(chat)
    assert _client(chat[1]).delete(f'/api/chat/messages/{mensaje.id}/').status_code == 204


def test_un_borrado_que_la_base_rechaza_no_queda_en_el_historial(chat):
    mensaje = _mensaje(chat)
    colega = chat[3]
    # La base solo deja borrar un mensaje directo a su autor.
    assert _client(colega).delete(f'/api/chat/messages/{mensaje.id}/').status_code == 400
    assert not MessageEditHistory.objects.filter(message_id=mensaje.id).exists()
