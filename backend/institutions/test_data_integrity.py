"""Altas sin datos a medias, chat de padres y marcado de actividades no entregadas."""
from datetime import timedelta

import pytest
from django.core.management import call_command
from django.db import connection
from django.utils import timezone

from accounts.models import User
from accounts.tests.factories import UserFactory
from institutions.models import Institution, StaffMembership
from institutions.test_tenant_isolation import _client, schools  # noqa: F401
from lms.models import Activity, StudentCourseStatus, Submission
from requests_app.models import InstitutionRequest
from students.models import Student

pytestmark = pytest.mark.django_db


@pytest.mark.parametrize('rol', ['ADMIN', 'DIRECTOR', 'TEACHER'])
def test_se_crea_personal_de_cualquier_rol(schools, rol):  # noqa: F811
    a, _ = schools
    respuesta = _client(a.rector).post('/api/institutions/staff/', {
        'name': 'Nueva', 'email': f'{rol}@a.test', 'password': 'Clave-segura-1', 'role': rol,
        'institution': str(a.institution.id)}, format='json')
    assert respuesta.status_code == 201, respuesta.content


def test_matricular_sin_grupo_no_crea_cuentas(schools):  # noqa: F811
    a, _ = schools
    antes = User.objects.count()
    respuesta = _client(a.rector).post('/api/students/', {
        'name': 'Sol', 'email': 'sol@a.test', 'institution_id': str(a.institution.id)}, format='json')
    assert respuesta.status_code == 400 and User.objects.count() == antes


def test_matricular_no_inventa_un_padre(schools):  # noqa: F811
    a, _ = schools
    antes = User.objects.count()
    respuesta = _client(a.rector).post('/api/students/', {
        'name': 'Sol', 'email': 'sol@a.test', 'institution_id': str(a.institution.id),
        'grade_id': str(a.grade.id), 'group_id': str(a.group.id)}, format='json')
    assert respuesta.status_code == 201, respuesta.content
    assert User.objects.count() == antes + 1
    detalle = _client(a.rector).get(f"/api/students/{respuesta.json()['id']}/")
    assert detalle.status_code == 200 and detalle.json()['parent'] is None


def test_una_solicitud_con_correo_repetido_se_puede_reintentar():
    UserFactory(email='rector@nuevo.test')
    solicitud = InstitutionRequest.objects.create(
        institution_name='Nuevo', nit='999-1', rector_name='R', rector_email='rector@nuevo.test')
    cliente = _client(UserFactory(role='SUPERADMIN'))
    ruta = f'/api/solicitudes/{solicitud.id}/review/'
    assert cliente.patch(ruta, {'action': 'approve'}, format='json').status_code == 409
    assert not Institution.objects.filter(nit='999-1').exists()

    InstitutionRequest.objects.filter(pk=solicitud.pk).update(rector_email='otro@nuevo.test')
    assert cliente.patch(ruta, {'action': 'approve'}, format='json').status_code == 200
    assert StaffMembership.objects.filter(institution__nit='999-1', role='RECTOR').exists()


def test_un_padre_puede_tener_conversaciones(schools):  # noqa: F811
    a, _ = schools
    with connection.cursor() as cursor:
        cursor.execute('SELECT role FROM v_user_institutions WHERE user_id = %s AND institution_id = %s',
                       [str(a.parent.user_id), str(a.institution.id)])
        assert [fila[0] for fila in cursor.fetchall()] == ['PARENT']


def test_lo_no_entregado_activa_la_alerta_y_admite_entrega_tardia(schools):  # noqa: F811
    a, _ = schools
    Submission.objects.filter(activity=a.task).delete()
    Activity.objects.filter(pk=a.task.pk).update(
        is_graded=True, opens_at=timezone.now() - timedelta(days=3), closes_at=timezone.now() - timedelta(minutes=1))
    Student.objects.filter(pk=a.student.pk).update(enrolled_at=(timezone.now() - timedelta(days=30)).date())

    call_command('marcar_no_entregadas')
    call_command('marcar_no_entregadas')
    entrega = Submission.objects.get(activity=a.task, student=a.student)
    assert entrega.status == 'MISSING'
    assert StudentCourseStatus.objects.get(student=a.student, course=a.course).missing_count == 1

    respuesta = _client(a.student.user).post(
        '/api/lms/submissions/', {'activity': str(a.task.id), 'body_text': 'tarde'}, format='json')
    assert respuesta.status_code == 201, respuesta.content
    entrega.refresh_from_db()
    assert entrega.status == 'LATE' and entrega.body_text == 'tarde'
    assert StudentCourseStatus.objects.get(student=a.student, course=a.course).missing_count == 0
