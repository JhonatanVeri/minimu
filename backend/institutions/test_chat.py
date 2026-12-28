"""Contactos permitidos por rol, chat de padres y canales de curso."""
import pytest

from institutions.test_tenant_isolation import _client, schools  # noqa: F401

pytestmark = pytest.mark.django_db


def _contacts(user):
    respuesta = _client(user).get('/api/chat/contacts/')
    assert respuesta.status_code == 200, respuesta.content
    return {c['id'] for c in respuesta.json()}


def test_cada_rol_ve_solo_sus_contactos(schools):  # noqa: F811
    a, b = schools
    alumno, padre, docente = a.student.user, a.parent.user, a.teacher
    assert _contacts(alumno) == {str(a.rector.id), str(docente.id)}
    assert _contacts(padre) == {str(a.rector.id), str(docente.id)}
    assert _contacts(docente) == {str(a.rector.id), str(alumno.id), str(padre.id)}
    assert str(b.teacher.id) not in _contacts(a.rector)


def test_un_padre_escribe_al_docente_de_su_hijo(schools):  # noqa: F811
    a, b = schools
    padre = _client(a.parent.user)
    datos = {'user_a': str(a.parent.user.id), 'user_b': str(a.teacher.id), 'institution': str(a.institution.id)}
    creada = padre.post('/api/chat/conversations/', datos, format='json')
    assert creada.status_code == 201, creada.content
    ruta = f"/api/chat/conversations/{creada.json()['id']}/messages/"
    assert padre.post(ruta, {'body': 'Buenas tardes'}, format='json').status_code == 201
    assert padre.get(ruta).json()[0]['body'] == 'Buenas tardes'
    assert padre.get(f'/api/institutions/{a.institution.id}/').status_code == 200

    ajeno = {**datos, 'user_b': str(b.teacher.id), 'institution': str(b.institution.id)}
    assert padre.post('/api/chat/conversations/', ajeno, format='json').status_code == 403


def test_solo_el_docente_del_curso_crea_su_canal(schools):  # noqa: F811
    a, _ = schools
    datos = {'course': str(a.course.id), 'institution': str(a.institution.id), 'name': 'Avisos'}
    assert _client(a.rector).post('/api/chat/channels/', datos, format='json').status_code == 403
    assert _client(a.teacher).post('/api/chat/channels/', datos, format='json').status_code == 201
