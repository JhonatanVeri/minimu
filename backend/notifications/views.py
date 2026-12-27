"""
Archivo      : notifications/views.py
Descripción  : Vistas REST para notificaciones en tiempo real del usuario.
               Permite listar notificaciones propias y marcarlas como leídas.
               Cada notificación está vinculada al usuario y a su institución.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, config.permissions, notifications.models
"""

from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes

from .models import NotificationLog
from .serializers import NotificationLogSerializer
from config.permissions import IsStaff, IsStaffOrStudent
from config.tenancy import belongs_to, check_tenant, scope


class NotificationLogListView(APIView):
    """Registro de notificaciones."""

    def get_permissions(self):
        """Registrar exige ser personal."""
        if self.request.method == 'POST':
            return [IsStaff()]
        return [IsStaffOrStudent()]

    @extend_schema(
        summary='Listar notificaciones',
        description='Cada usuario ve sus propias notificaciones. Staff puede filtrar por recipient_id.',
        parameters=[
            OpenApiParameter('recipient_id',   OpenApiTypes.UUID, description='Filtrar por usuario (solo staff)'),
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
            OpenApiParameter('type',           OpenApiTypes.STR,  description='Tipo: USER_CREATED, CREDENTIALS_SENT, GRADE_PUBLISHED'),
            OpenApiParameter('success',        OpenApiTypes.BOOL, description='Filtrar por éxito/fallo del envío'),
        ],
        responses={200: NotificationLogSerializer(many=True)},
        tags=['notifications'],
    )
    def get(self, request):
        """Lista las notificaciones propias; el personal puede consultar las de otro destinatario."""
        recipient_id   = request.query_params.get('recipient_id')
        institution_id = request.query_params.get('institution_id')
        notif_type     = request.query_params.get('type')
        success        = request.query_params.get('success')

        is_staff = request.user.role in ('SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER')

        if is_staff and recipient_id:
            qs = scope(NotificationLog.objects.filter(recipient_id=recipient_id), request.user)
        else:
            qs = NotificationLog.objects.filter(recipient=request.user)

        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        if notif_type:
            qs = qs.filter(type=notif_type)
        if success is not None:
            qs = qs.filter(success=(success.lower() == 'true'))

        return Response(
            NotificationLogSerializer(qs.order_by('-sent_at'), many=True).data
        )

    @extend_schema(
        summary='Registrar notificación',
        description='Solo staff. Útil para registrar avisos manuales enviados.',
        request=NotificationLogSerializer,
        responses={201: NotificationLogSerializer, 400: OpenApiTypes.OBJECT},
        tags=['notifications'],
    )
    def post(self, request):
        """Registra una notificación."""
        serializer = NotificationLogSerializer(data=request.data)
        if serializer.is_valid():
            check_tenant(request.user, serializer.validated_data)
            institution = serializer.validated_data['institution']
            if not belongs_to(serializer.validated_data['recipient'], institution.pk):
                return Response({'recipient': 'No pertenece a la institución.'}, status=status.HTTP_400_BAD_REQUEST)
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)
