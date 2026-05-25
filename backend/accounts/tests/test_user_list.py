"""
Tests unitarios — UserListView (GET /api/auth/users/)
Cubre: acceso superadmin, acceso denegado a otros roles, estructura de respuesta.
"""

import pytest
from rest_framework.test import APIClient

from accounts.tests.factories import UserFactory
from conftest import make_jwt


URL = '/api/auth/users/'


@pytest.mark.django_db
class TestUserListView:

    def _client_for(self, role: str) -> APIClient:
        user = UserFactory(role=role)
        c = APIClient()
        c.credentials(HTTP_AUTHORIZATION=f'Bearer {make_jwt(user)}')
        return c

    def test_superadmin_puede_listar(self):
        UserFactory.create_batch(3)
        client = self._client_for('SUPERADMIN')
        resp = client.get(URL)
        assert resp.status_code == 200
        assert isinstance(resp.json(), list)

    def test_rector_no_puede_listar(self):
        resp = self._client_for('RECTOR').get(URL)
        assert resp.status_code == 403

    def test_teacher_no_puede_listar(self):
        resp = self._client_for('TEACHER').get(URL)
        assert resp.status_code == 403

    def test_student_no_puede_listar(self):
        resp = self._client_for('STUDENT').get(URL)
        assert resp.status_code == 403

    def test_anonimo_no_puede_listar(self):
        resp = APIClient().get(URL)
        assert resp.status_code == 401

    def test_estructura_de_respuesta(self):
        UserFactory(role='TEACHER')
        client = self._client_for('SUPERADMIN')
        resp = client.get(URL)
        assert resp.status_code == 200
        items = resp.json()
        assert len(items) >= 1
        keys = {'id', 'name', 'email', 'role', 'is_active', 'requires_2fa', 'created_at'}
        assert keys.issubset(set(items[0].keys()))

    def test_respuesta_es_lista_ordenada_por_fecha(self):
        UserFactory.create_batch(5)
        client = self._client_for('SUPERADMIN')
        resp = client.get(URL)
        items = resp.json()
        # El más reciente aparece primero (order_by('-created_at'))
        dates = [i['created_at'] for i in items if i['created_at']]
        assert dates == sorted(dates, reverse=True)
