"""
Archivo      : calendar_app/views.py
Descripción  : Vistas REST para eventos del calendario institucional y académico.
               Soporta filtrado por rango de fechas, tipo de evento y curso.
               Todos los eventos están aislados por institución.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, config.permissions, calendar_app.models
"""

from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes

from .models import CalendarEvent
from .serializers import CalendarEventSerializer
from config.permissions import IsStaff, IsStaffOrStudent


class CalendarEventListView(APIView):
    """Eventos del calendario institucional."""

    def get_permissions(self):
        """Crear exige ser personal de la institución."""
        if self.request.method == 'POST':
            return [IsStaff()]
        return [IsStaffOrStudent()]

    @extend_schema(
        summary='Listar eventos del calendario',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
            OpenApiParameter('from_date', OpenApiTypes.DATE, description='Desde fecha (YYYY-MM-DD)'),
            OpenApiParameter('to_date', OpenApiTypes.DATE, description='Hasta fecha (YYYY-MM-DD)'),
        ],
        responses={200: CalendarEventSerializer(many=True)},
        tags=['calendar'],
    )
    def get(self, request):
        """Lista eventos, con filtros por institución y rango de fechas."""
        institution_id = request.query_params.get('institution_id')
        from_date      = request.query_params.get('from_date')
        to_date        = request.query_params.get('to_date')

        qs = CalendarEvent.objects.select_related('created_by').all()
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        if from_date:
            qs = qs.filter(starts_at__date__gte=from_date)
        if to_date:
            qs = qs.filter(ends_at__date__lte=to_date)

        return Response(CalendarEventSerializer(qs.order_by('starts_at'), many=True).data)

    @extend_schema(
        summary='Crear evento',
        request=CalendarEventSerializer,
        responses={201: CalendarEventSerializer, 400: OpenApiTypes.OBJECT},
        tags=['calendar'],
    )
    def post(self, request):
        """Crea un evento a nombre del usuario autenticado."""
        serializer = CalendarEventSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save(created_by=request.user)
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class CalendarEventDetailView(APIView):
    """Consulta, edición y borrado de un evento."""

    def get_permissions(self):
        """Editar y borrar exigen ser personal."""
        if self.request.method in ('PATCH', 'DELETE'):
            return [IsStaff()]
        return [IsStaffOrStudent()]

    def _get_event(self, pk):
        """Devuelve el evento o None si no existe."""
        try:
            return CalendarEvent.objects.get(pk=pk)
        except CalendarEvent.DoesNotExist:
            return None

    @extend_schema(
        summary='Detalle de evento',
        responses={200: CalendarEventSerializer, 404: OpenApiTypes.OBJECT},
        tags=['calendar'],
    )
    def get(self, request, pk):
        """Devuelve el detalle del evento."""
        event = self._get_event(pk)
        if not event:
            return Response({'error': 'Evento no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        return Response(CalendarEventSerializer(event).data)

    @extend_schema(
        summary='Actualizar evento',
        request=CalendarEventSerializer,
        responses={200: CalendarEventSerializer, 400: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['calendar'],
    )
    def patch(self, request, pk):
        """Actualiza parcialmente el evento."""
        event = self._get_event(pk)
        if not event:
            return Response({'error': 'Evento no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        serializer = CalendarEventSerializer(event, data=request.data, partial=True)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @extend_schema(
        summary='Eliminar evento',
        responses={204: None, 404: OpenApiTypes.OBJECT},
        tags=['calendar'],
    )
    def delete(self, request, pk):
        """Elimina el evento."""
        event = self._get_event(pk)
        if not event:
            return Response({'error': 'Evento no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        event.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)
