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
from accounts.views import _hash_otp


URL = '/api/auth/2fa/verify/'


def _insert_otp(user_id: str, code: str, minutes_ahead: int = 10, used: bool = False):
    expires = timezone.now() + timedelta(minutes=minutes_ahead)
    with connection.cursor() as cur:
        cur.execute(
            "INSERT INTO email_otp (user_id, code, expires_at, used) VALUES (%s, %s, %s, %s)",
            [user_id, _hash_otp(code), expires, used],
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
                [str(user.id), _hash_otp(code)],
            )
            row = cur.fetchone()
        assert row is not None
        assert row[0] is True  # marcado como usado

    def _guess(self, user, code):
        return self.client.post(URL, {'user_id': str(user.id), 'code': code}, format='json')

    def test_cinco_codigos_errados_bloquean_y_anulan_el_codigo(self):
        user = UserFactory()
        _insert_otp(str(user.id), '123456')
        for left in (4, 3, 2, 1, 0):
            assert self._guess(user, '000000').json()['attempts_left'] == left
        resp = self._guess(user, '123456')
        assert resp.status_code == 403
        assert resp.json()['code'] == 'ACCOUNT_LOCKED'
        type(user).objects.filter(pk=user.pk).update(locked_until=timezone.now() - timedelta(seconds=1))
        assert self._guess(user, '123456').status_code == 401

    def test_sin_codigo_vigente_no_se_cuentan_intentos(self):
        user = UserFactory()
        for _ in range(8):
            assert self._guess(user, '000000').status_code == 401
        user.refresh_from_db()
        assert user.failed_attempts == 0

    def test_al_verificar_se_reinician_los_intentos(self):
        user = UserFactory(failed_attempts=4)
        _insert_otp(str(user.id), '123456')
        assert self._guess(user, '123456').status_code == 200
        user.refresh_from_db()
        assert user.failed_attempts == 0

    def test_usuario_inactivo_no_obtiene_tokens(self):
        user = UserFactory(is_active=False)
        _insert_otp(str(user.id), '123456')
        assert self._guess(user, '123456').status_code == 403
