"""Aislamiento entre colegios: nadie de un colegio puede ver ni tocar los datos de otro."""
import json
from datetime import date, timedelta
from types import SimpleNamespace

import pytest
from django.utils import timezone
from rest_framework.test import APIClient

from academic.models import AcademicPeriod, Course, Grade, Group, Subject
from accounts.tests.factories import UserFactory
from calendar_app.models import CalendarEvent
from conftest import make_jwt
from grades.models import GradeRecord
from institutions.models import AcademicConfig, Institution, StaffMembership
from lms.models import Activity, CourseWeek, Form, FormOption, FormQuestion, Forum, Submission
from notifications.models import NotificationLog
from students.models import Parent, Student

pytestmark = pytest.mark.django_db


def _client(user):
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f'Bearer {make_jwt(user)}')
    return client


def _school(tag):
    institution = Institution.objects.create(name=f'Colegio {tag}', nit=f'900-tenant-{tag}')
    AcademicConfig.objects.create(institution=institution)
    rector = UserFactory(role='RECTOR', requires_2fa=True)
    teacher = UserFactory(role='TEACHER')
    StaffMembership.objects.create(user=rector, institution=institution, role='RECTOR')
    StaffMembership.objects.create(user=teacher, institution=institution, role='TEACHER')

    period = AcademicPeriod.objects.create(
        institution=institution, year=2026, number=1, name=f'{tag}-2026', is_active=True,
        start_date=date(2026, 1, 1), end_date=date(2026, 6, 30),
    )
    grade = Grade.objects.create(institution=institution, name='Sexto')
    group = Group.objects.create(institution=institution, grade=grade, name='A')
    subject = Subject.objects.create(institution=institution, grade=grade, name='Historia')
    course = Course.objects.create(
        institution=institution, academic_period=period, teacher=teacher, group=group, subject=subject,
    )

    parent = Parent.objects.create(user=UserFactory(role='PARENT'))
    student = Student.objects.create(
        user=UserFactory(role='STUDENT'), parent=parent, institution=institution,
        grade=grade, group=group, document_number=f'doc-{tag}',
    )

    now = timezone.now()
    week = CourseWeek.objects.create(course=course, institution=institution, week_number=1, is_enabled=True)

    def activity(kind):
        return Activity.objects.create(
            course_week=week, course=course, institution=institution, created_by=teacher, title=f'{kind} {tag}',
            type=kind, opens_at=now - timedelta(days=1), closes_at=now + timedelta(days=1),
        )

    form_activity, forum_activity, task = activity('FORM'), activity('FORUM'), activity('PDF')
    form = Form.objects.get_or_create(activity=form_activity)[0]
    question = FormQuestion.objects.create(form=form, question='¿?', type='MULTIPLE', order_index=1)
    option = FormOption.objects.create(question=question, text='sí', is_correct=True, order_index=1)
    Forum.objects.get_or_create(activity=forum_activity)
    submission = Submission.objects.create(
        activity=task, student=student, institution=institution, status='SUBMITTED', submitted_at=now,
    )
    record = GradeRecord.objects.create(
        student=student, course=course, academic_period=period, institution=institution, score=4, created_by=teacher,
    )
    event = CalendarEvent.objects.create(
        institution=institution, created_by=rector, title=f'Evento {tag}', type='INSTITUTIONAL', starts_at=now,
    )
    notification = NotificationLog.objects.create(institution=institution, recipient=rector, type='USER_CREATED')

    return SimpleNamespace(
        institution=institution, rector=rector, teacher=teacher, period=period, grade=grade, group=group,
        subject=subject, course=course, parent=parent, student=student, week=week, form_activity=form_activity,
        forum_activity=forum_activity, task=task, question=question, option=option, submission=submission,
        record=record, event=event, notification=notification,
    )


@pytest.fixture
def schools():
    return _school('a'), _school('b')


def _foreign_urls(b):
    return [
        f'/api/institutions/{b.institution.id}/',
        f'/api/institutions/{b.institution.id}/config/',
        f'/api/academic/periods/{b.period.id}/',
        f'/api/academic/grades/{b.grade.id}/',
        f'/api/academic/groups/{b.group.id}/',
        f'/api/students/{b.student.user_id}/',
        f'/api/grades/{b.record.id}/',
        f'/api/calendar/{b.event.id}/',
        f'/api/lms/weeks/{b.week.id}/',
        f'/api/lms/activities/{b.task.id}/',
        f'/api/lms/activities/{b.form_activity.id}/form/',
        f'/api/lms/activities/{b.form_activity.id}/form/student/',
        f'/api/lms/activities/{b.form_activity.id}/form/questions/',
        f'/api/lms/questions/{b.question.id}/options/',
        f'/api/lms/activities/{b.forum_activity.id}/forum/',
        f'/api/lms/submissions/{b.submission.id}/',
    ]


@pytest.mark.parametrize('role', ['rector', 'teacher'])
def test_el_personal_no_abre_recursos_de_otro_colegio(schools, role):
    a, b = schools
    client = _client(getattr(a, role))
    for url in _foreign_urls(b):
        assert client.get(url).status_code in (403, 404), url


def test_el_estudiante_no_abre_recursos_de_otro_colegio(schools):
    a, b = schools
    client = _client(a.student.user)
    for url in _foreign_urls(b):
        assert client.get(url).status_code in (403, 404), url


def test_cada_usuario_si_abre_lo_de_su_colegio(schools):
    a, _ = schools
    rector = _client(a.rector)
    for url in _foreign_urls(a):
        assert rector.get(url).status_code == 200, url


LISTS = [
    '/api/institutions/', '/api/institutions/staff/', '/api/academic/periods/', '/api/academic/grades/',
    '/api/academic/groups/', '/api/academic/subjects/', '/api/academic/courses/', '/api/students/',
    '/api/students/parents/', '/api/students/imports/', '/api/grades/', '/api/calendar/', '/api/lms/weeks/',
    '/api/lms/activities/', '/api/lms/submissions/', '/api/lms/course-status/',
    '/api/analytics/student-avg/', '/api/analytics/group-avg/', '/api/analytics/teacher-avg/', '/api/analytics/ranking/',
]


def _ids(school):
    values = vars(school).values()
    return {str(value.pk) for value in values}


@pytest.mark.parametrize('url', LISTS)
def test_los_listados_no_muestran_otro_colegio(schools, url):
    a, b = schools
    for query in ('', f'?institution_id={b.institution.id}'):
        response = _client(a.rector).get(url + query)
        assert response.status_code in (200, 403), url
        body = json.dumps(response.json())
        assert not [pk for pk in _ids(b) if pk in body], url + query


@pytest.mark.parametrize('url', ['/api/academic/courses/', '/api/students/', '/api/grades/', '/api/lms/activities/'])
def test_los_listados_si_muestran_el_colegio_propio(schools, url):
    a, _ = schools
    assert len(_client(a.rector).get(url).json()) >= 1, url


def test_no_se_puede_modificar_ni_borrar_lo_ajeno(schools):
    a, b = schools
    rector = _client(a.rector)
    patches = [
        (f'/api/institutions/{b.institution.id}/', {'status': 'SUSPENDED'}),
        (f'/api/institutions/{b.institution.id}/config/', {'weeks_per_period': 1}),
        (f'/api/academic/grades/{b.grade.id}/', {'name': 'x'}),
        (f'/api/grades/{b.record.id}/', {'score': 1}),
        (f'/api/calendar/{b.event.id}/', {'title': 'x'}),
        (f'/api/lms/weeks/{b.week.id}/', {'title': 'x'}),
        (f'/api/lms/activities/{b.task.id}/', {'title': 'x'}),
        (f'/api/lms/questions/{b.question.id}/', {'question': 'x'}),
        (f'/api/lms/options/{b.option.id}/', {'text': 'x'}),
        (f'/api/lms/submissions/{b.submission.id}/', {'score': 1}),
    ]
    for url, data in patches:
        assert rector.patch(url, data, format='json').status_code in (403, 404), url
    for url in (f'/api/grades/{b.record.id}/', f'/api/calendar/{b.event.id}/', f'/api/lms/activities/{b.task.id}/',
                f'/api/lms/weeks/{b.week.id}/', f'/api/lms/options/{b.option.id}/'):
        assert rector.delete(url).status_code == 404, url
    b.institution.refresh_from_db()
    assert b.institution.status == 'ACTIVE'
    assert GradeRecord.objects.get(pk=b.record.pk).score == 4


def test_no_se_puede_crear_dentro_de_otro_colegio(schools):
    a, b = schools
    rector = _client(a.rector)
    other = str(b.institution.id)
    now = timezone.now().isoformat()
    posts = [
        ('/api/institutions/teachers/', {'name': 'Intruso', 'email': 'i1@test.com', 'institution_id': other}),
        ('/api/institutions/staff/', {'name': 'Intruso', 'email': 'i2@test.com', 'password': 'Clave1234!',
                                      'institution': other}),
        ('/api/students/', {'name': 'Intruso', 'email': 'i3@test.com', 'institution_id': other}),
        ('/api/academic/grades/', {'name': 'Intruso', 'institution': other}),
        ('/api/academic/courses/', {'institution': other, 'grade': str(b.grade.id), 'subject_name': 'x',
                                    'group_name': 'x', 'academic_period': str(b.period.id)}),
        ('/api/calendar/', {'institution': other, 'title': 'x', 'type': 'INSTITUTIONAL', 'starts_at': now}),
        ('/api/lms/weeks/', {'course': str(b.course.id), 'institution': other, 'week_number': 9}),
        ('/api/lms/activities/', {'course': str(b.course.id), 'institution': other, 'title': 'x', 'type': 'PDF',
                                  'opens_at': now, 'closes_at': (timezone.now() + timedelta(days=1)).isoformat()}),
        ('/api/notifications/', {'institution': other, 'recipient': str(b.rector.id), 'type': 'USER_CREATED'}),
    ]
    for url, data in posts:
        response = rector.post(url, data, format='json')
        assert response.status_code == 403, (url, response.status_code, response.content)


def test_no_se_mezclan_referencias_de_dos_colegios(schools):
    a, b = schools
    teacher = _client(a.teacher)
    response = teacher.post('/api/grades/', {
        'student': str(b.student.user_id), 'course': str(a.course.id), 'academic_period': str(a.period.id),
        'institution': str(a.institution.id), 'score': 3,
    }, format='json')
    assert response.status_code == 403
    response = teacher.post('/api/lms/weeks/', {
        'course': str(b.course.id), 'institution': str(a.institution.id), 'week_number': 7,
    }, format='json')
    assert response.status_code == 403
    response = _client(a.rector).post('/api/academic/groups/', {
        'grade': str(b.grade.id), 'institution': str(a.institution.id), 'name': 'Z',
    }, format='json')
    assert response.status_code == 403


def test_estudiante_no_entrega_ni_publica_en_otro_colegio(schools):
    a, b = schools
    student = _client(a.student.user)
    response = student.post('/api/lms/submissions/', {'activity': str(b.task.id)}, format='json')
    assert response.status_code == 404
    response = student.post(f'/api/lms/activities/{b.forum_activity.id}/forum/', {'body': 'hola'}, format='json')
    assert response.status_code == 404
    response = student.post('/api/lms/form-responses/', {
        'submission': str(b.submission.id), 'question': str(b.question.id), 'selected_option': str(b.option.id),
    }, format='json')
    assert response.status_code == 403


def test_el_padre_solo_ve_a_sus_hijos(schools):
    a, b = schools
    parent = _client(a.parent.user)
    assert parent.get(f'/api/students/{a.student.user_id}/').status_code == 200
    assert parent.get(f'/api/students/{b.student.user_id}/').status_code == 404
    assert parent.get(f'/api/grades/{a.record.id}/').status_code == 200
    assert parent.get(f'/api/grades/{b.record.id}/').status_code == 404


def test_no_se_leen_las_notificaciones_de_otro_colegio(schools):
    a, b = schools
    response = _client(a.rector).get(f'/api/notifications/?recipient_id={b.rector.id}')
    assert response.json() == []


def test_vincular_padre_exige_estudiante_propio_y_cuenta_de_padre(schools):
    a, b = schools
    rector = _client(a.rector)
    data = {'parent_name': 'X', 'parent_email': 'nuevo@test.com'}
    assert rector.post(f'/api/students/{b.student.user_id}/parent/', data, format='json').status_code == 404
    data['parent_email'] = b.rector.email
    assert rector.post(f'/api/students/{a.student.user_id}/parent/', data, format='json').status_code == 400
    assert not Parent.objects.filter(user=b.rector).exists()


@pytest.mark.parametrize('url', [
    '/api/academic/subjects/', '/api/analytics/student-avg/', '/api/analytics/group-avg/',
    '/api/analytics/teacher-avg/', '/api/analytics/ranking/',
])
def test_materias_y_promedios_responden_con_datos(schools, url):
    a, _ = schools
    response = _client(a.rector).get(url)
    assert response.status_code == 200
    assert len(response.json()) == 1


def test_crear_materia_con_grade_o_grade_id(schools):
    a, _ = schools
    rector = _client(a.rector)
    for field, name in (('grade', 'Arte'), ('grade_id', 'Música')):
        data = {field: str(a.grade.id), 'institution': str(a.institution.id), 'name': name}
        response = rector.post('/api/academic/subjects/', data, format='json')
        assert response.status_code == 201, response.content
        assert str(response.json()['grade']) == str(a.grade.id)
    data = {'institution': str(a.institution.id), 'name': 'Sin grado'}
    assert rector.post('/api/academic/subjects/', data, format='json').status_code == 400


def _colleague(school):
    teacher = UserFactory(role='TEACHER')
    StaffMembership.objects.create(user=teacher, institution=school.institution, role='TEACHER')
    return _client(teacher)


def _course_urls(school):
    skip = ('/api/institutions/', '/api/academic/', '/api/calendar/')
    return [url for url in _foreign_urls(school) if not url.startswith(skip)]


def test_un_docente_no_abre_los_cursos_de_un_colega(schools):
    a, _ = schools
    colleague = _colleague(a)
    for url in _course_urls(a):
        assert colleague.get(url).status_code == 404, url
    for url in ('/api/academic/courses/', '/api/students/', '/api/grades/', '/api/lms/weeks/',
                '/api/lms/activities/', '/api/lms/submissions/', '/api/lms/course-status/'):
        assert colleague.get(url).json() == [], url


def test_el_docente_si_abre_sus_cursos(schools):
    a, _ = schools
    teacher = _client(a.teacher)
    for url in _course_urls(a):
        assert teacher.get(url).status_code == 200, url
    for url in ('/api/academic/courses/', '/api/students/', '/api/grades/', '/api/lms/activities/'):
        assert len(teacher.get(url).json()) >= 1, url
    assert teacher.patch(f'/api/grades/{a.record.id}/', {'score': 3}, format='json').status_code == 200


def test_un_docente_no_escribe_en_los_cursos_de_un_colega(schools):
    a, _ = schools
    colleague = _colleague(a)
    now = timezone.now()
    response = colleague.patch(f'/api/grades/{a.record.id}/', {'score': 1}, format='json')
    assert response.status_code == 404
    posts = [
        ('/api/lms/weeks/', {'course': str(a.course.id), 'institution': str(a.institution.id), 'week_number': 8}),
        ('/api/lms/activities/', {
            'course': str(a.course.id), 'institution': str(a.institution.id), 'title': 'x', 'type': 'PDF',
            'opens_at': now.isoformat(), 'closes_at': (now + timedelta(days=1)).isoformat(),
        }),
    ]
    for url, data in posts:
        assert colleague.post(url, data, format='json').status_code == 403, url
    assert CourseWeek.objects.filter(course=a.course).count() == 1


@pytest.mark.parametrize('role', ['student', 'parent'])
def test_estudiante_y_padre_leen_lo_suyo_y_nada_de_otro_colegio(schools, role):
    a, b = schools
    client = _client(getattr(a, role).user)
    urls = ['/api/grades/', '/api/academic/periods/', '/api/calendar/', '/api/lms/activities/']
    for url in urls:
        body = json.dumps(client.get(url).json())
        assert client.get(url).status_code == 200, url
        assert client.get(url).json(), url
        assert not [pk for pk in _ids(b) if pk in body], url
    assert client.get(f'/api/institutions/{a.institution.id}/').status_code == 200
    assert client.get(f'/api/institutions/{b.institution.id}/').status_code == 404


def test_el_calendario_del_padre_respeta_la_audiencia(schools):
    a, _ = schools
    group = Group.objects.create(institution=a.institution, grade=a.grade, name='B')
    for title, extra in (('Otro grupo', {'audience': 'GROUP', 'audience_group': group}),
                         ('Solo docentes', {'audience': 'ROLE', 'audience_role': 'TEACHER'}),
                         ('Para padres', {'audience': 'ROLE', 'audience_role': 'PARENT'})):
        CalendarEvent.objects.create(institution=a.institution, title=title, type='INSTITUTIONAL',
                                     starts_at=timezone.now(), **extra)
    titles = {event['title'] for event in _client(a.parent.user).get('/api/calendar/').json()}
    assert titles == {'Evento a', 'Para padres'}


def test_la_api_envia_los_campos_que_leen_las_pantallas(schools):
    a, _ = schools
    teacher = _client(a.teacher)
    assert teacher.get('/api/academic/courses/').json()[0]['period_is_active'] is True
    assert teacher.get('/api/lms/activities/').json()[0]['week_number'] == 1
    submission = _client(a.student.user).get('/api/lms/submissions/').json()[0]
    assert submission['course_name'] == 'Historia'
    assert submission['activity_closes_at']


def test_crear_semana_y_actividad_como_lo_hace_la_web(schools):
    a, _ = schools
    teacher = _client(a.teacher)
    ids = {'course': str(a.course.id), 'institution': str(a.institution.id)}
    week = teacher.post('/api/lms/weeks/', {**ids, 'week_number': 3, 'title': 'Semana 3', 'is_enabled': True},
                        format='json')
    assert week.status_code == 201, week.content
    now = timezone.now()
    response = teacher.post('/api/lms/activities/', {
        **ids, 'course_week': week.json()['id'], 'title': 'Taller', 'type': 'PDF', 'is_graded': True,
        'opens_at': now.isoformat(), 'closes_at': (now + timedelta(days=1)).isoformat(), 'instructions': None,
    }, format='json')
    assert response.status_code == 201, response.content
