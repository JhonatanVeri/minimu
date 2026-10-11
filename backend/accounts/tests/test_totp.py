"""
Tests unitarios — TOTPVerifyView (verificación de OTP por email)
"""

import pytest
import uuid
from datetime import timedelta
from django.utils import timezone
from django.db import connection
from rest_framework.test import APIClient

from accounts.tests.factories import UserFactory


URL = '/api/auth/2fa/verify/'


def _insert_otp(user_id: str, code: str, minutes_ahead: int = 10, used: bool = False):
    expires = timezone.now() + timedelta(minutes=minutes_ahead)
    with connection.cursor() as cur:
        cur.execute(
            "INSERT INTO email_otp (user_id, code, expires_at, used) VALUES (%s, %s, %s, %s)",
            [user_id, code, expires, used],
        )


@pytest.mark.django_db
class TestTOTPVerifyView:

    def setup_method(self):
        self.client = APIClient()

    def test_verificacion_exitosa(self):
        user = UserFactory(requires_2fa=True)
        code = '123456'
        _insert_otp(str(user.id), code)
        resp = self.client.post(URL, {'user_id': str(user.id), 'code': code}, format='json')
        assert resp.status_code == 200
        data = resp.json()
        assert 'access' in data
        assert 'refresh' in data
        assert data['user']['email'] == user.email
        assert data['user']['language'] == 'es'
        assert data['user']['theme'] == 'system'

    def test_codigo_incorrecto(self):
        user = UserFactory(requires_2fa=True)
        _insert_otp(str(user.id), '999999')
        resp = self.client.post(URL, {'user_id': str(user.id), 'code': '000000'}, format='json')
        assert resp.status_code == 401
        assert resp.json()['code'] == 'INVALID_OTP'
        assert 'inválido' in resp.json()['error'].lower() or 'invalido' in resp.json()['error'].lower()

    def test_codigo_expirado(self):
        user = UserFactory(requires_2fa=True)
        _insert_otp(str(user.id), '654321', minutes_ahead=-5)  # ya expiró
        resp = self.client.post(URL, {'user_id': str(user.id), 'code': '654321'}, format='json')
        assert resp.status_code == 401

    def test_codigo_ya_usado(self):
        user = UserFactory(requires_2fa=True)
        _insert_otp(str(user.id), '111111', used=True)
        resp = self.client.post(URL, {'user_id': str(user.id), 'code': '111111'}, format='json')
        assert resp.status_code == 401

    def test_usuario_inexistente(self):
        resp = self.client.post(
            URL,
            {'user_id': str(uuid.uuid4()), 'code': '000000'},
            format='json',
        )
        assert resp.status_code == 404

    def test_payload_vacio(self):
        resp = self.client.post(URL, {}, format='json')
        assert resp.status_code == 400

    def test_codigo_invalida_marca_como_usado(self):
        """Tras verificar con éxito, el código queda marcado como usado."""
        user = UserFactory(requires_2fa=True)
        code = '777777'
        _insert_otp(str(user.id), code)
        self.client.post(URL, {'user_id': str(user.id), 'code': code}, format='json')

        with connection.cursor() as cur:
            cur.execute(
                "SELECT used FROM email_otp WHERE user_id = %s AND code = %s",
                [str(user.id), code],
            )
            row = cur.fetchone()
        assert row is not None
        assert row[0] is True  # marcado como usado
