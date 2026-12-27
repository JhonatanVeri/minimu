"""
Tests unitarios — LoginView
Cubre: credenciales válidas, credenciales inválidas, usuario inactivo,
cuenta bloqueada, usuario inexistente, flujo 2FA.
"""

import pytest
import bcrypt
from datetime import timedelta
from unittest.mock import patch
from django.utils import timezone
from rest_framework.test import APIClient

from accounts.tests.factories import UserFactory


URL = '/api/auth/login/'


# ── Helpers ──────────────────────────────────────────────────────────────────

def _make_password(plain: str) -> str:
    return bcrypt.hashpw(plain.encode(), bcrypt.gensalt(4)).decode()


# ── Tests sin 2FA ─────────────────────────────────────────────────────────────

@pytest.mark.django_db
class TestLoginView:

    def setup_method(self):
        self.client = APIClient()

    @patch('accounts.views._send_otp_email')
    def test_login_exitoso_pide_2fa(self, mock_email):
        """El 2FA por correo es obligatorio: el login no devuelve tokens, envía el OTP."""
        user = UserFactory(password=_make_password('Test1234!'), requires_2fa=False)
        resp = self.client.post(URL, {'email': user.email, 'password': 'Test1234!'}, format='json')
        assert resp.status_code == 200
        data = resp.json()
        assert data['requires_2fa'] is True
        assert 'access' not in data
        assert data['user_id'] == str(user.id)
        mock_email.assert_called_once()
        assert mock_email.call_args.args[3] == user.language  # el correo sale en su idioma

    def test_login_password_incorrecto(self):
        user = UserFactory(password=_make_password('Test1234!'))
        resp = self.client.post(URL, {'email': user.email, 'password': 'Mal123!'}, format='json')
        assert resp.status_code == 401
        assert 'error' in resp.json()

    def test_login_usuario_inexistente(self):
        resp = self.client.post(URL, {'email': 'noexiste@test.com', 'password': 'Test1234!'}, format='json')
        assert resp.status_code == 401

    def test_login_usuario_inactivo(self):
        user = UserFactory(password=_make_password('Test1234!'), is_active=False)
        resp = self.client.post(URL, {'email': user.email, 'password': 'Test1234!'}, format='json')
        assert resp.status_code == 403
        assert 'inactivo' in resp.json()['error'].lower()

    def test_login_cuenta_bloqueada(self):
        locked = timezone.now() + timedelta(minutes=10)
        user = UserFactory(password=_make_password('Test1234!'), locked_until=locked)
        resp = self.client.post(URL, {'email': user.email, 'password': 'Test1234!'}, format='json')
        assert resp.status_code == 403
        data = resp.json()
        assert 'bloqueada' in data['error'].lower()
        assert data['code'] == 'ACCOUNT_LOCKED'
        assert 0 < data['retry_after'] <= 600
        assert 'locked_until' in data

    def test_login_payload_vacio(self):
        resp = self.client.post(URL, {}, format='json')
        assert resp.status_code == 400

    def test_login_email_invalido(self):
        resp = self.client.post(URL, {'email': 'noesunemail', 'password': 'Test1234!'}, format='json')
        assert resp.status_code == 400

    def test_login_incrementa_failed_attempts(self):
        user = UserFactory(password=_make_password('Test1234!'), failed_attempts=0)
        self.client.post(URL, {'email': user.email, 'password': 'MalPassw0rd!'}, format='json')
        user.refresh_from_db()
        assert user.failed_attempts == 1

    @patch('accounts.views._send_otp_email')
    def test_la_contrasena_sola_no_reinicia_los_intentos(self, mock_email):
        user = UserFactory(password=_make_password('Test1234!'), failed_attempts=3)
        self.client.post(URL, {'email': user.email, 'password': 'Test1234!'}, format='json')
        user.refresh_from_db()
        assert user.failed_attempts == 3

    def test_un_bloqueo_vencido_reinicia_la_cuenta(self):
        user = UserFactory(
            password=_make_password('Test1234!'), failed_attempts=5,
            locked_until=timezone.now() - timedelta(minutes=1),
        )
        resp = self.client.post(URL, {'email': user.email, 'password': 'Mal!'}, format='json')
        assert resp.json()['attempts_left'] == 4
        user.refresh_from_db()
        assert user.failed_attempts == 1
        assert user.locked_until is None

    @patch('accounts.views._send_otp_email')
    def test_el_correo_no_distingue_mayusculas(self, mock_email):
        nueva = UserFactory(email='Maria.Perez@Test.com', password=_make_password('Test1234!'))
        assert nueva.email == 'maria.perez@test.com'
        antigua = UserFactory(password=_make_password('Test1234!'))
        type(antigua).objects.filter(pk=antigua.pk).update(email='Juan.Ruiz@Test.com')
        for email in ('MARIA.PEREZ@test.com', 'juan.ruiz@test.com'):
            resp = self.client.post(URL, {'email': email, 'password': 'Test1234!'}, format='json')
            assert resp.status_code == 200, email

    def test_login_cinco_intentos_bloquea_cuenta(self):
        user = UserFactory(password=_make_password('Test1234!'), failed_attempts=4)
        resp = self.client.post(URL, {'email': user.email, 'password': 'Mal!'}, format='json')
        assert resp.status_code == 401
        data = resp.json()
        assert data['attempts_left'] == 0
        assert data['lockout_minutes'] == 15
        user.refresh_from_db()
        assert user.locked_until is not None

    def test_login_incorrecto_informa_intentos_restantes(self):
        user = UserFactory(password=_make_password('Test1234!'), failed_attempts=1)
        resp = self.client.post(URL, {'email': user.email, 'password': 'Mal!'}, format='json')
        data = resp.json()
        assert data['code'] == 'INVALID_CREDENTIALS'
        assert data['attempts_left'] == 3
        assert 'lockout_minutes' not in data

    def test_login_usuario_inexistente_devuelve_codigo(self):
        resp = self.client.post(URL, {'email': 'nadie@test.com', 'password': 'x'}, format='json')
        assert resp.status_code == 401
        assert resp.json()['code'] == 'INVALID_CREDENTIALS'
        assert 'attempts_left' not in resp.json()


# ── Tests con 2FA ─────────────────────────────────────────────────────────────

@pytest.mark.django_db
class TestLogin2FA:

    def setup_method(self):
        self.client = APIClient()

    @patch('accounts.views._send_otp_email')
    def test_login_2fa_retorna_requires_2fa(self, mock_email):
        user = UserFactory(password=_make_password('Test1234!'), requires_2fa=True)
        resp = self.client.post(URL, {'email': user.email, 'password': 'Test1234!'}, format='json')
        assert resp.status_code == 200
        data = resp.json()
        assert data.get('requires_2fa') is True
        assert 'user_id' in data
        assert 'email_hint' in data
        mock_email.assert_called_once()

    @patch('accounts.views._send_otp_email')
    def test_login_2fa_email_hint_enmascarado(self, mock_email):
        user = UserFactory(
            email='rector@minimu.com',
            password=_make_password('Test1234!'),
            requires_2fa=True,
        )
        resp = self.client.post(URL, {'email': user.email, 'password': 'Test1234!'}, format='json')
        hint = resp.json()['email_hint']
        assert '***' in hint
        assert hint.startswith('rec')
