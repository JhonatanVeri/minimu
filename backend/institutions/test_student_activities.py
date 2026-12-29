"""Lo que un estudiante hace con sus actividades desde la web."""
from datetime import timedelta

import pytest
from django.utils import timezone

from institutions.test_tenant_isolation import _client, schools  # noqa: F401
from lms.models import Activity, FormOption, FormQuestion, Submission

pytestmark = pytest.mark.django_db


@pytest.fixture
def quiz(schools):  # noqa: F811
    a, b = schools
    activity = a.form_activity
    FormQuestion.objects.filter(form__activity=activity).delete()
    Submission.objects.filter(activity=activity).delete()
    choice = FormQuestion.objects.create(form=activity.form, question='¿2+2?', type='MULTIPLE', points=1, order_index=1)
    good = FormOption.objects.create(question=choice, text='4', is_correct=True, order_index=1)
    FormOption.objects.create(question=choice, text='5', is_correct=False, order_index=2)
    essay = FormQuestion.objects.create(form=activity.form, question='Explica', type='OPEN', points=1, order_index=2)
    Activity.objects.filter(pk=activity.pk).update(
        opens_at=timezone.now() - timedelta(days=1), closes_at=timezone.now() + timedelta(days=1))
    answers = [{'question': str(choice.id), 'selected_option': str(good.id)},
               {'question': str(essay.id), 'text_answer': 'porque sí'}]
    return a, b, activity, f'/api/lms/activities/{activity.id}/form/submit/', answers


def test_el_cuestionario_se_envia_completo_una_sola_vez(quiz):
    a, b, activity, url, answers = quiz
    alumno = _client(a.student.user)
    assert alumno.post(url, {'answers': answers[:1]}, format='json').status_code == 400
    respuesta = alumno.post(url, {'answers': answers}, format='json')
    assert respuesta.status_code == 201, respuesta.content
    assert respuesta.json()['auto_score'] == 2.5
    assert alumno.post(url, {'answers': answers}, format='json').status_code == 400
    assert _client(b.student.user).post(url, {'answers': answers}, format='json').status_code == 404
    assert _client(a.teacher).post(url, {'answers': answers}, format='json').status_code == 403


def test_una_respuesta_invalida_no_deja_la_entrega_a_medias(quiz):
    a, _, activity, url, answers = quiz
    malas = [answers[0], {'question': answers[1]['question']}]
    assert _client(a.student.user).post(url, {'answers': malas}, format='json').status_code == 400
    assert not Submission.objects.filter(activity=activity).exists()


def test_el_enlace_de_la_entrega_debe_ser_web(schools):  # noqa: F811
    a, _ = schools
    Submission.objects.filter(activity=a.task).delete()
    datos = {'activity': str(a.task.id), 'file_url': 'javascript:alert(1)'}
    assert _client(a.student.user).post('/api/lms/submissions/', datos, format='json').status_code == 400
    actividades = _client(a.student.user).get('/api/lms/activities/').json()
    assert all(x['course_name'] for x in actividades)
