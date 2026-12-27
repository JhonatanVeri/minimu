"""Formularios: se crean con la actividad y la nota cuenta todas las preguntas."""
from datetime import timedelta

import pytest
from django.utils import timezone

from institutions.test_tenant_isolation import _client, _school
from lms.models import Activity, Form, FormOption, FormQuestion, Submission

pytestmark = pytest.mark.django_db


@pytest.fixture
def quiz():
    """Un formulario de cuatro preguntas, creado por el docente desde la API, y una entrega abierta."""
    school = _school('a')
    teacher, student = _client(school.teacher), _client(school.student.user)
    now = timezone.now()
    created = teacher.post('/api/lms/activities/', {
        'course': str(school.course.id), 'institution': str(school.institution.id), 'title': 'Quiz', 'type': 'FORM',
        'opens_at': (now - timedelta(days=1)).isoformat(), 'closes_at': (now + timedelta(days=1)).isoformat(),
    }, format='json')
    assert created.status_code == 201, created.content
    activity = Activity.objects.get(pk=created.json()['id'])

    questions = []
    for index in range(4):
        response = teacher.post(f'/api/lms/activities/{activity.id}/form/questions/',
                                {'question': f'P{index}', 'type': 'TRUE_FALSE', 'order_index': index}, format='json')
        assert response.status_code == 201, response.content
        questions.append(FormQuestion.objects.get(pk=response.json()['id']))

    response = student.post('/api/lms/submissions/', {'activity': str(activity.id)}, format='json')
    assert response.status_code == 201, response.content
    submission = Submission.objects.get(pk=response.json()['id'])

    def answer(question, correct=True):
        option = FormOption.objects.get(question=question, is_correct=correct)
        return student.post('/api/lms/form-responses/', {
            'submission': str(submission.id), 'question': str(question.id), 'selected_option': str(option.id),
        }, format='json')

    return school, activity, questions, submission, answer


def _score(submission):
    submission.refresh_from_db()
    return float(submission.score), submission.status


def test_lo_que_no_se_responde_cuenta_como_cero(quiz):
    _, _, questions, submission, answer = quiz
    assert answer(questions[0]).status_code == 201
    assert _score(submission) == (1.25, 'SUBMITTED')
    assert answer(questions[1], correct=False).status_code == 201
    assert _score(submission) == (1.25, 'SUBMITTED')
    assert answer(questions[2]).status_code == 201
    assert answer(questions[3]).status_code == 201
    assert _score(submission) == (3.75, 'SUBMITTED')
    assert float(submission.auto_score) == 3.75


def test_no_se_puntua_con_preguntas_de_otro_formulario(quiz):
    school, _, _, submission, answer = quiz
    foreign = FormQuestion.objects.create(form=Form.objects.get(activity=school.form_activity), question='x',
                                          type='TRUE_FALSE', order_index=9)
    assert answer(foreign).status_code == 400
    submission.refresh_from_db()
    assert submission.score is None


def test_despues_del_cierre_no_se_responde(quiz):
    _, activity, questions, _, answer = quiz
    Activity.objects.filter(pk=activity.pk).update(closes_at=timezone.now() - timedelta(minutes=1))
    assert answer(questions[0]).status_code == 400


def test_una_entrega_tardia_sigue_siendo_tardia(quiz):
    _, _, questions, submission, answer = quiz
    Submission.objects.filter(pk=submission.pk).update(status='LATE')
    assert answer(questions[0]).status_code == 201
    assert _score(submission) == (1.25, 'LATE')


def test_no_se_pisa_la_nota_del_docente(quiz):
    school, _, questions, submission, answer = quiz
    response = _client(school.teacher).patch(f'/api/lms/submissions/{submission.id}/', {'score': 4}, format='json')
    assert response.status_code == 200, response.content
    assert answer(questions[0]).status_code == 400
    assert _score(submission) == (4.0, 'GRADED')


def test_una_pregunta_abierta_se_puede_responder(quiz):
    school, activity, _, submission, _ = quiz
    open_question = FormQuestion.objects.create(form=Form.objects.get(activity=activity), question='¿Por qué?',
                                                type='OPEN', order_index=8)
    response = _client(school.student.user).post('/api/lms/form-responses/', {
        'submission': str(submission.id), 'question': str(open_question.id), 'text_answer': 'Porque sí',
    }, format='json')
    assert response.status_code == 201, response.content
