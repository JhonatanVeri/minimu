"""Contraseñas, códigos, cierre de sesión, soporte, chat y períodos."""
import pytest

from accounts.views import _hash_otp
from config.passwords_check import password_error


def test_las_contrasenas_triviales_se_rechazan():
    assert password_error('12345678')
    assert password_error('Clave-larga-y-rara-42') is None


def test_el_codigo_no_se_guarda_legible():
    assert _hash_otp('123456') != '123456'
    assert len(_hash_otp('123456')) == 64


@pytest.mark.django_db
def test_el_esquema_de_la_api_se_genera(client):
    assert client.get('/api/schema/').status_code == 200


@pytest.mark.django_db
def test_el_panel_de_django_ya_no_esta(client):
    assert client.get('/admin/').status_code == 404


@pytest.mark.django_db
def test_un_ticket_con_nombre_enorme_da_400(client):
    datos = {'name': 'x' * 121, 'email': 'a@example.org', 'subject': 's', 'body': 'b'}
    assert client.post('/api/support/tickets/', datos).status_code == 400
