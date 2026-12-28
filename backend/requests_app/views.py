"""
Archivo      : requests_app/views.py
Descripción  : Flujo de onboarding de nuevas instituciones.
               POST /api/solicitudes/ — público, crea InstitutionRequest.
               PATCH /api/solicitudes/<id>/review/ — SUPERADMIN aprueba/rechaza;
               en aprobación crea Institution, AcademicConfig, RECTOR y StaffMembership
               en una sola transacción atómica.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, institutions.models, accounts.models
"""

from django.db import transaction
from django.utils import timezone
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from rest_framework.permissions import AllowAny
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes
import bcrypt as bcrypt_lib

from .models import InstitutionRequest
from .serializers import InstitutionRequestSerializer, InstitutionRequestReviewSerializer
from config.passwords import generate_temp_password
from config.permissions import IsSuperAdmin


class InstitutionRequestListView(APIView):
    """
    GET  → lista solicitudes (solo SUPERADMIN)
    POST → crea solicitud pública (AllowAny)
    """

    def get_throttles(self):
        """La solicitud pública tiene un límite propio."""
        self.throttle_scope = 'public-form' if self.request.method == 'POST' else None
        return super().get_throttles()

    def get_permissions(self):
        """Crear una solicitud es público; listarlas no."""
        if self.request.method == 'POST':
            return [AllowAny()]
        return [IsSuperAdmin()]

    @extend_schema(
        summary='Listar solicitudes de instituciones',
        parameters=[
            OpenApiParameter('status', OpenApiTypes.STR, description='PENDING, APPROVED, REJECTED'),
        ],
        responses={200: InstitutionRequestSerializer(many=True)},
        tags=['solicitudes'],
    )
    def get(self, request):
        """Lista las solicitudes de registro, con filtro opcional por estado."""
        status_filter = request.query_params.get('status')
        qs = InstitutionRequest.objects.all().order_by('-created_at')
        if status_filter:
            qs = qs.filter(status=status_filter.upper())
        return Response(InstitutionRequestSerializer(qs, many=True).data)

    @extend_schema(
        summary='Solicitar registro de institución',
        request=InstitutionRequestSerializer,
        responses={201: InstitutionRequestSerializer, 400: OpenApiTypes.OBJECT},
        tags=['solicitudes'],
    )
    def post(self, request):
        """Registra la solicitud de una institución que quiere unirse."""
        serializer = InstitutionRequestSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class InstitutionRequestReviewView(APIView):
    """Revisión de solicitudes, solo para SUPERADMIN."""

    permission_classes = [IsSuperAdmin]

    @extend_schema(
        summary='Aprobar o rechazar solicitud',
        request=InstitutionRequestReviewSerializer,
        responses={200: OpenApiTypes.OBJECT, 400: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['solicitudes'],
    )
    def patch(self, request, pk):
        """Aprueba o rechaza una solicitud que siga pendiente."""
        try:
            inst_request = InstitutionRequest.objects.get(pk=pk)
        except InstitutionRequest.DoesNotExist:
            return Response({'error': 'Solicitud no encontrada'}, status=status.HTTP_404_NOT_FOUND)

        if inst_request.status != 'PENDING':
            return Response(
                {'error': f'La solicitud ya fue {inst_request.status.lower()}.'},
                status=status.HTTP_400_BAD_REQUEST
            )

        serializer = InstitutionRequestReviewSerializer(data=request.data)
        if not serializer.is_valid():
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

        action = serializer.validated_data['action']

        if action == 'reject':
            InstitutionRequest.objects.filter(pk=pk).update(
                status='REJECTED',
                rejection_reason=serializer.validated_data.get('rejection_reason'),
                reviewed_by=request.user,
                reviewed_at=timezone.now(),
            )
            return Response({'message': 'Solicitud rechazada correctamente.'})

        # ── APPROVE ──
        from institutions.models import Institution, AcademicConfig
        from accounts.models import User
        from institutions.models import StaffMembership

        # Se comprueba antes de crear nada, para que la solicitud se pueda reintentar
        if User.objects.find_by_email(inst_request.rector_email):
            return Response(
                {'error': 'Ya existe un usuario con el correo del rector.'}, status=status.HTTP_409_CONFLICT
            )
        if Institution.objects.filter(nit=inst_request.nit).exists():
            return Response({'error': 'Ya existe una institución con ese NIT.'}, status=status.HTTP_409_CONFLICT)

        # Contraseña temporal
        temp_password = generate_temp_password()
        hashed = bcrypt_lib.hashpw(
            temp_password.encode('utf-8'),
            bcrypt_lib.gensalt(12)
        ).decode('utf-8')

        with transaction.atomic():
            # Crear institución
            institution = Institution.objects.create(
                name            = inst_request.institution_name,
                nit             = inst_request.nit,
                logo_url        = inst_request.logo_url,
                primary_color   = inst_request.primary_color,
                secondary_color = inst_request.secondary_color,
                grading_min     = inst_request.grading_min,
                grading_max     = inst_request.grading_max,
                period_mode     = inst_request.period_mode,
                status          = 'ACTIVE',
                enable_parents  = inst_request.enable_parents,
            )

            # Crear configuración académica con los valores del registro
            AcademicConfig.objects.create(
                institution             = institution,
                weeks_per_period        = inst_request.weeks_per_period,
                min_graded_activities   = inst_request.min_graded_activities,
                activity_loss_threshold = inst_request.activity_loss_threshold,
                at_risk_threshold       = inst_request.at_risk_threshold,
            )

            # Crear usuario RECTOR
            rector = User.objects.create(
                name         = inst_request.rector_name,
                email        = inst_request.rector_email,
                password     = hashed,
                role         = 'RECTOR',
                is_active    = True,
                requires_2fa = True,
            )

            # Asignar a institución
            StaffMembership.objects.create(
                user        = rector,
                institution = institution,
                role        = 'RECTOR',
                is_active   = True,
            )

            # Marcar solicitud como aprobada
            InstitutionRequest.objects.filter(pk=pk).update(
                status      = 'APPROVED',
                reviewed_by = request.user,
                reviewed_at = timezone.now(),
            )

        return Response({
            'message':        'Institución creada correctamente.',
            'institution_id': str(institution.id),
            'rector_email':   inst_request.rector_email,
            'temp_password':  temp_password,
        })
