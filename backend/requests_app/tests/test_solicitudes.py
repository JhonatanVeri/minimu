"""
Tests unitarios — InstitutionRequestListView y InstitutionRequestReviewView
Cubre: crear solicitud (pública), listar (solo SA), filtro por status,
revisar (aprobar/rechazar), validaciones.
"""

import pytest
from rest_framework.test import APIClient

from accounts.tests.factories import UserFactory
from requests_app.tests.factories import InstitutionRequestFactory
from conftest import make_jwt


LIST_URL   = '/api/solicitudes/'


def REVIEW_URL(pk):
    return f'/api/solicitudes/{pk}/review/'


def _sa_client():
    user = UserFactory(role='SUPERADMIN')
    c = APIClient()
    c.credentials(HTTP_AUTHORIZATION=f'Bearer {make_jwt(user)}')
    return c


# ── POST — crear solicitud (AllowAny) ─────────────────────────────────────────

@pytest.mark.django_db
class TestCrearSolicitud:

    def test_publico_puede_crear(self):
        payload = {
            'institution_name': 'Colegio Test',
            'nit':              '900000001-1',
            'rector_name':      'Juan Pérez',
            'rector_email':     'rector.test@colegio.com',
        }
        resp = APIClient().post(LIST_URL, payload, format='json')
        assert resp.status_code == 201
        assert resp.json()['status'] == 'PENDING'

    def test_nit_duplicado_falla(self):
        existing = InstitutionRequestFactory(nit='900000002-1')
        payload = {
            'institution_name': 'Otro Colegio',
            'nit':              existing.nit,
            'rector_name':      'Otro Rector',
            'rector_email':     'otro@colegio.com',
        }
        resp = APIClient().post(LIST_URL, payload, format='json')
        assert resp.status_code == 400

    def test_email_rector_duplicado_falla(self):
        existing = InstitutionRequestFactory()
        payload = {
            'institution_name': 'Colegio Nuevo',
            'nit':              '900000099-1',
            'rector_name':      'Rector Nuevo',
            'rector_email':     existing.rector_email,
        }
        resp = APIClient().post(LIST_URL, payload, format='json')
        assert resp.status_code == 400

    def test_payload_incompleto_falla(self):
        resp = APIClient().post(LIST_URL, {'institution_name': 'Solo nombre'}, format='json')
        assert resp.status_code == 400

    def test_email_invalido_falla(self):
        payload = {
            'institution_name': 'Colegio',
            'nit':              '900000003-1',
            'rector_name':      'Rector',
            'rector_email':     'noesunemail',
        }
        resp = APIClient().post(LIST_URL, payload, format='json')
        assert resp.status_code == 400


# ── GET — listar solicitudes (solo SUPERADMIN) ────────────────────────────────

@pytest.mark.django_db
class TestListarSolicitudes:

    def test_superadmin_puede_listar(self):
        InstitutionRequestFactory.create_batch(3)
        resp = _sa_client().get(LIST_URL)
        assert resp.status_code == 200
        assert len(resp.json()) >= 3

    def test_anonimo_no_puede_listar(self):
        resp = APIClient().get(LIST_URL)
        assert resp.status_code == 401

    def test_rector_no_puede_listar(self):
        user = UserFactory(role='RECTOR')
        c = APIClient()
        c.credentials(HTTP_AUTHORIZATION=f'Bearer {make_jwt(user)}')
        resp = c.get(LIST_URL)
        assert resp.status_code == 403

    def test_filtro_por_status_pending(self):
        InstitutionRequestFactory(status='PENDING')
        InstitutionRequestFactory(status='APPROVED')
        resp = _sa_client().get(LIST_URL, {'status': 'PENDING'})
        assert resp.status_code == 200
        for item in resp.json():
            assert item['status'] == 'PENDING'

    def test_filtro_por_status_approved(self):
        InstitutionRequestFactory(status='APPROVED')
        resp = _sa_client().get(LIST_URL, {'status': 'APPROVED'})
        for item in resp.json():
            assert item['status'] == 'APPROVED'


# ── PATCH — revisar solicitud ─────────────────────────────────────────────────

@pytest.mark.django_db
class TestRevisarSolicitud:

    def test_rechazar_solicitud(self):
        req = InstitutionRequestFactory(status='PENDING')
        resp = _sa_client().patch(
            REVIEW_URL(req.pk),
            {'action': 'reject', 'rejection_reason': 'Datos incompletos'},
            format='json',
        )
        assert resp.status_code == 200
        req.refresh_from_db()
        assert req.status == 'REJECTED'
        assert req.rejection_reason == 'Datos incompletos'

    def test_rechazar_dos_veces_falla(self):
        req = InstitutionRequestFactory(status='REJECTED')
        resp = _sa_client().patch(
            REVIEW_URL(req.pk),
            {'action': 'reject'},
            format='json',
        )
        assert resp.status_code == 400

    def test_solicitud_inexistente_retorna_404(self):
        import uuid
        resp = _sa_client().patch(
            REVIEW_URL(uuid.uuid4()),
            {'action': 'reject'},
            format='json',
        )
        assert resp.status_code == 404

    def test_anonimo_no_puede_revisar(self):
        req = InstitutionRequestFactory(status='PENDING')
        resp = APIClient().patch(REVIEW_URL(req.pk), {'action': 'reject'}, format='json')
        assert resp.status_code == 401

    def test_action_invalida_falla(self):
        req = InstitutionRequestFactory(status='PENDING')
        resp = _sa_client().patch(REVIEW_URL(req.pk), {'action': 'borrar'}, format='json')
        assert resp.status_code == 400
