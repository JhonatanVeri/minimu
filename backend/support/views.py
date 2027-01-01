from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from rest_framework.permissions import AllowAny
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes

from django.db.models import Count, Max
from config.pagination import listing
from .models import SupportTicket, SupportMessage
from .serializers import (
    SupportTicketSerializer, SupportTicketListSerializer,
    SupportMessageSerializer,
)


def _is_superadmin(user):
    """Indica si el usuario está autenticado y es SUPERADMIN."""
    return user.is_authenticated and getattr(user, 'role', None) == 'SUPERADMIN'


def _can_access(user, ticket):
    """Los tickets anónimos se consultan con su identificador; los de una cuenta, solo esa cuenta."""
    if ticket.user_id is None or _is_superadmin(user):
        return True
    return user.is_authenticated and str(user.pk) == str(ticket.user_id)


class SupportTicketListView(APIView):
    """Tickets de soporte."""

    def get_throttles(self):
        """Abrir tickets sin sesión tiene un límite propio."""
        self.throttle_scope = 'public-form' if self.request.method == 'POST' else None
        return super().get_throttles()

    permission_classes = [AllowAny]

    @extend_schema(
        summary='Listar tickets de soporte (superadmin)',
        parameters=[
            OpenApiParameter('status', OpenApiTypes.STR, description='Filtrar: OPEN, IN_PROGRESS, CLOSED'),
        ],
        responses={200: SupportTicketListSerializer(many=True)},
        tags=['support'],
    )
    def get(self, request):
        """Lista los tickets con sus mensajes, solo para SUPERADMIN."""
        if not _is_superadmin(request.user):
            return Response({'error': 'No autorizado'}, status=status.HTTP_403_FORBIDDEN)
        qs = SupportTicket.objects.annotate(n_messages=Count('messages'), last_at=Max('messages__sent_at')).order_by('-created_at')
        st = request.query_params.get('status')
        if st:
            qs = qs.filter(status=st)
        return listing(request, qs, SupportTicketListSerializer)

    @extend_schema(
        summary='Crear ticket de soporte (público)',
        tags=['support'],
    )
    def post(self, request):
        """Abre un ticket, también sin sesión; con sesión toma nombre y correo del usuario."""
        data = {k: request.data.get(k) for k in ('name', 'email', 'subject', 'body')}

        if request.user.is_authenticated:
            data['name']  = request.user.name or request.user.email
            data['email'] = request.user.email

        name    = (data.get('name') or '').strip()
        email   = (data.get('email') or '').strip()
        subject = (data.get('subject') or '').strip()
        body    = (data.get('body') or '').strip()

        if not name or not email or not subject or not body:
            return Response(
                {'error': 'name, email, subject y body son requeridos'},
                status=status.HTTP_400_BAD_REQUEST,
            )

        for field, value, limit in (('name', name, 120), ('email', email, 254), ('subject', subject, 200)):
            if len(value) > limit:
                return Response(
                    {'error': f'{field} no puede superar {limit} caracteres'},
                    status=status.HTTP_400_BAD_REQUEST,
                )

        ticket = SupportTicket.objects.create(
            name=name,
            email=email,
            subject=subject,
            user=request.user if request.user.is_authenticated else None,
        )
        SupportMessage.objects.create(
            ticket=ticket,
            sender_name=name,
            is_staff=False,
            body=body,
        )
        return Response(SupportTicketSerializer(ticket).data, status=status.HTTP_201_CREATED)


class SupportTicketDetailView(APIView):
    """Consulta y cambio de estado de un ticket."""

    permission_classes = [AllowAny]

    def _get(self, pk):
        """Devuelve el ticket con sus mensajes, o None."""
        try:
            return SupportTicket.objects.prefetch_related('messages').get(pk=pk)
        except SupportTicket.DoesNotExist:
            return None

    @extend_schema(
        summary='Detalle de ticket con mensajes',
        responses={200: SupportTicketSerializer, 404: OpenApiTypes.OBJECT},
        tags=['support'],
    )
    def get(self, request, pk):
        """Devuelve el ticket; el de una cuenta registrada solo a su dueño o a soporte."""
        ticket = self._get(pk)
        if not ticket or not _can_access(request.user, ticket):
            return Response({'error': 'Ticket no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        return Response(SupportTicketSerializer(ticket).data)

    @extend_schema(summary='Cambiar estado del ticket (superadmin)', tags=['support'])
    def patch(self, request, pk):
        """Cambia el estado del ticket, solo para SUPERADMIN."""
        if not _is_superadmin(request.user):
            return Response({'error': 'No autorizado'}, status=status.HTTP_403_FORBIDDEN)
        ticket = self._get(pk)
        if not ticket:
            return Response({'error': 'Ticket no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        new_status = request.data.get('status')
        if new_status not in ['OPEN', 'IN_PROGRESS', 'CLOSED']:
            return Response({'error': 'Estado inválido'}, status=status.HTTP_400_BAD_REQUEST)
        ticket.status = new_status
        ticket.save(update_fields=['status', 'updated_at'])
        return Response(SupportTicketSerializer(ticket).data)


class SupportMessageCreateView(APIView):
    """Mensajes dentro de un ticket."""

    permission_classes = [AllowAny]

    @extend_schema(summary='Enviar mensaje en un ticket', tags=['support'])
    def post(self, request, pk):
        """
        Agrega un mensaje si el ticket no está cerrado; la respuesta de soporte pasa un ticket
        abierto a en progreso.
        """
        try:
            ticket = SupportTicket.objects.get(pk=pk)
        except SupportTicket.DoesNotExist:
            return Response({'error': 'Ticket no encontrado'}, status=status.HTTP_404_NOT_FOUND)

        if not _can_access(request.user, ticket):
            return Response({'error': 'Ticket no encontrado'}, status=status.HTTP_404_NOT_FOUND)

        if ticket.status == 'CLOSED':
            return Response({'error': 'El ticket está cerrado'}, status=status.HTTP_400_BAD_REQUEST)

        body = (request.data.get('body') or '').strip()
        if not body:
            return Response({'error': 'body es requerido'}, status=status.HTTP_400_BAD_REQUEST)

        is_staff = _is_superadmin(request.user)
        if is_staff:
            sender_name = 'Soporte MINIMU'
            if ticket.status == 'OPEN':
                ticket.status = 'IN_PROGRESS'
                ticket.save(update_fields=['status', 'updated_at'])
        else:
            sender_name = ticket.name

        msg = SupportMessage.objects.create(
            ticket=ticket,
            sender_name=sender_name,
            is_staff=is_staff,
            body=body,
        )
        return Response(SupportMessageSerializer(msg).data, status=status.HTTP_201_CREATED)
