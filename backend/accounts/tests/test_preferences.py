"""
Tests unitarios — preferencias de idioma y tema (GET/PATCH /api/auth/me/)
y correos transaccionales traducidos.
"""

import pytest
from django.core import mail
from rest_framework.test import APIClient

from accounts.emails import send_otp_email, send_reset_email, normalize_language
from accounts.tests.factories import UserFactory
from conftest import make_jwt

URL = '/api/auth/me/'


def _client(user) -> APIClient:
    c = APIClient()
    c.credentials(HTTP_AUTHORIZATION=f'Bearer {make_jwt(user)}')
    return c


@pytest.mark.django_db
class TestMePreferences:

    def test_valores_por_defecto(self):
        user = UserFactory()
        data = _client(user).get(URL).json()
        assert data['language'] == 'es'
        assert data['theme'] == 'system'

    @pytest.mark.parametrize('lang', ['es', 'en', 'fr', 'pt'])
    def test_cambiar_idioma(self, lang):
        user = UserFactory()
        resp = _client(user).patch(URL, {'language': lang}, format='json')
        assert resp.status_code == 200
        assert resp.json()['language'] == lang
        user.refresh_from_db()
        assert user.language == lang

    @pytest.mark.parametrize('theme', ['light', 'dark', 'system'])
    def test_cambiar_tema(self, theme):
        user = UserFactory()
        resp = _client(user).patch(URL, {'theme': theme}, format='json')
        assert resp.status_code == 200
        assert resp.json()['theme'] == theme

    def test_idioma_invalido(self):
        user = UserFactory()
        resp = _client(user).patch(URL, {'language': 'de'}, format='json')
        assert resp.status_code == 400
        user.refresh_from_db()
        assert user.language == 'es'

    def test_tema_invalido(self):
        user = UserFactory()
        resp = _client(user).patch(URL, {'theme': 'sepia'}, format='json')
        assert resp.status_code == 400

    def test_patch_idioma_no_altera_nombre(self):
        user = UserFactory(name='Ana Pérez')
        _client(user).patch(URL, {'language': 'fr'}, format='json')
        user.refresh_from_db()
        assert user.name == 'Ana Pérez'

    def test_requiere_autenticacion(self):
        assert APIClient().patch(URL, {'language': 'en'}, format='json').status_code == 401


class TestEmails:

    def test_normalize_language(self):
        assert normalize_language('en') == 'en'
        assert normalize_language('de') == 'es'
        assert normalize_language(None) == 'es'

    @pytest.mark.parametrize('lang,subject', [
        ('es', 'Tu código de verificación MINIMU'),
        ('en', 'Your MINIMU verification code'),
        ('fr', 'Votre code de vérification MINIMU'),
        ('pt', 'Seu código de verificação MINIMU'),
    ])
    def test_otp_por_idioma(self, lang, subject):
        send_otp_email('a@test.com', '123456', 'Ana', lang)
        msg = mail.outbox[-1]
        assert msg.subject == subject
        assert '123456' in msg.body
        assert f'lang="{lang}"' in msg.alternatives[0][0]

    @pytest.mark.parametrize('lang,subject', [
        ('es', 'Restablece tu contraseña en MINIMU'),
        ('en', 'Reset your MINIMU password'),
        ('fr', 'Réinitialisez votre mot de passe MINIMU'),
        ('pt', 'Redefina sua senha no MINIMU'),
    ])
    def test_reset_por_idioma(self, lang, subject):
        send_reset_email('a@test.com', 'Ana', 'https://x.test/r?t=1', lang)
        msg = mail.outbox[-1]
        assert msg.subject == subject
        assert 'https://x.test/r?t=1' in msg.body

    def test_idioma_desconocido_cae_en_espanol(self):
        send_otp_email('a@test.com', '654321', 'Ana', 'zz')
        assert mail.outbox[-1].subject == 'Tu código de verificación MINIMU'
