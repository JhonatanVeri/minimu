"""
Archivo      : grades/views.py
Descripción  : Vistas REST para registro de calificaciones por actividad y estudiante.
               Los docentes registran notas; estudiantes y padres solo pueden leer
               las que corresponden a su institución y curso.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, config.permissions, grades.models
"""

from rest_framework.views import APIView
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework import status
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes

from notifications.models import NotificationLog
from .models import GradeRecord
from .serializers import GradeRecordSerializer
from config.permissions import IsTeacher, IsStaffOrParent
from config.tenancy import check_tenant, scope, taught_only


def _notify(record):
    """Deja el aviso que ve el estudiante en la campana."""
    NotificationLog.objects.create(
        institution_id=record.institution_id,
        recipient_id=record.student_id,
        type='GRADE_PUBLISHED',
        payload={'subject': record.course.subject.name, 'score': str(record.score)},
    )


def _records(user):
    """Notas visibles: las de la institución; un estudiante las suyas y un padre las de sus hijos."""
    qs = scope(
        GradeRecord.objects.select_related('student__user', 'course__subject', 'academic_period', 'created_by'),
        user,
    )
    qs = taught_only(qs, user, 'course__')
    if user.role == 'STUDENT':
        qs = qs.filter(student_id=user.pk)
    elif user.role == 'PARENT':
        qs = qs.filter(student__parent_id=user.pk)
    return qs


class GradeRecordListView(APIView):
    """Listado y registro de notas."""

    def get_permissions(self):
        """Registrar exige rol de docente o superior."""
        if self.request.method == 'POST':
            return [IsTeacher()]
        # Students can read their own grades; staff/parents see all
        return [IsAuthenticated()]

    @extend_schema(
        summary='Listar notas',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
            OpenApiParameter('student_id', OpenApiTypes.UUID, description='Filtrar por estudiante'),
            OpenApiParameter('course_id', OpenApiTypes.UUID, description='Filtrar por curso'),
            OpenApiParameter('period_id', OpenApiTypes.UUID, description='Filtrar por período'),
        ],
        responses={200: GradeRecordSerializer(many=True)},
        tags=['grades'],
    )
    def get(self, request):
        """
        Lista notas. Un estudiante solo ve las suyas; el personal filtra por institución o
        estudiante. Curso y período son filtros opcionales.
        """
        institution_id = request.query_params.get('institution_id')
        student_id     = request.query_params.get('student_id')
        course_id      = request.query_params.get('course_id')
        period_id      = request.query_params.get('period_id')

        qs = _records(request.user)

        # Students only see their own grades regardless of query params
        if request.user.role != 'STUDENT':
            if institution_id:
                qs = qs.filter(institution_id=institution_id)
            if student_id:
                qs = qs.filter(student_id=student_id)

        if course_id:
            qs = qs.filter(course_id=course_id)
        if period_id:
            qs = qs.filter(academic_period_id=period_id)

        return Response(GradeRecordSerializer(qs, many=True).data)

    @extend_schema(
        summary='Registrar nota',
        description='Solo TEACHER o superior. La nota debe estar dentro del rango configurado en la institución.',
        request=GradeRecordSerializer,
        responses={201: GradeRecordSerializer, 400: OpenApiTypes.OBJECT},
        tags=['grades'],
    )
    def post(self, request):
        """Registra una nota a nombre del usuario autenticado."""
        serializer = GradeRecordSerializer(data=request.data)
        if serializer.is_valid():
            check_tenant(request.user, serializer.validated_data)
            _notify(serializer.save(created_by=request.user))
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class GradeRecordDetailView(APIView):
    """Consulta, edición y borrado de una nota."""

    def get_permissions(self):
        """Editar y borrar exigen rol de docente o superior."""
        if self.request.method in ('PATCH', 'DELETE'):
            return [IsTeacher()]
        return [IsStaffOrParent()]

    @extend_schema(
        summary='Detalle de nota',
        responses={200: GradeRecordSerializer, 404: OpenApiTypes.OBJECT},
        tags=['grades'],
    )
    def get(self, request, pk):
        """Devuelve el detalle de la nota."""
        try:
            record = _records(request.user).get(pk=pk)
        except GradeRecord.DoesNotExist:
            return Response({'error': 'Nota no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        return Response(GradeRecordSerializer(record).data)

    @extend_schema(
        summary='Actualizar nota',
        request=GradeRecordSerializer,
        responses={200: GradeRecordSerializer, 400: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['grades'],
    )
    def patch(self, request, pk):
        """Actualiza parcialmente la nota."""
        try:
            record = _records(request.user).get(pk=pk)
        except GradeRecord.DoesNotExist:
            return Response({'error': 'Nota no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        serializer = GradeRecordSerializer(record, data=request.data, partial=True)
        if serializer.is_valid():
            check_tenant(request.user, serializer.validated_data, record)
            _notify(serializer.save())
            return Response(serializer.data)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @extend_schema(
        summary='Eliminar nota',
        responses={204: None, 404: OpenApiTypes.OBJECT},
        tags=['grades'],
    )
    def delete(self, request, pk):
        """Elimina la nota."""
        try:
            record = _records(request.user).get(pk=pk)
        except GradeRecord.DoesNotExist:
            return Response({'error': 'Nota no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        record.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)
