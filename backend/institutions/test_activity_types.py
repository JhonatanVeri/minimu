"""Todos los valores que admiten los modelos deben existir en los tipos de la base."""
from datetime import timedelta

import pytest
from django.utils import timezone

from institutions.test_tenant_isolation import _client, schools  # noqa: F401
from lms.models import ActivityType

pytestmark = pytest.mark.django_db


@pytest.mark.parametrize('tipo', ActivityType.values)
def test_el_docente_crea_cada_tipo_de_actividad(schools, tipo):  # noqa: F811
    a, _ = schools
    respuesta = _client(a.teacher).post('/api/lms/activities/', {
        'course_week': str(a.week.id), 'course': str(a.course.id), 'institution': str(a.institution.id),
        'title': 'Nueva', 'type': tipo, 'opens_at': timezone.now(),
        'closes_at': timezone.now() + timedelta(days=1)}, format='json')
    assert respuesta.status_code == 201, respuesta.content
