"""
Archivo      : analytics/views.py
Descripción  : Reportes de rendimiento académico. Calcula promedios de calificaciones
               agrupados por grupo y período para el dashboard del rector/admin.
               Solo lectura; no modifica datos.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, config.permissions, grades.models
"""

from rest_framework.views import APIView
from rest_framework.response import Response
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes

from .models import StudentAvg, GroupAvg, TeacherAvg, StudentRanking
from .serializers import (
    StudentAvgSerializer, GroupAvgSerializer,
    TeacherAvgSerializer, StudentRankingSerializer
)
from config.permissions import IsStaff, IsStaffOrParent
from config.tenancy import scope
from students.models import Student


class StudentAvgView(APIView):
    """Promedios por estudiante."""

    permission_classes = [IsStaffOrParent]

    @extend_schema(
        summary='Promedio por estudiante',
        description='Consulta la vista v_student_avg. Filtra por institución, estudiante o período.',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
            OpenApiParameter('student_id',     OpenApiTypes.UUID, description='Filtrar por estudiante'),
            OpenApiParameter('period_id',      OpenApiTypes.UUID, description='Filtrar por período'),
        ],
        responses={200: StudentAvgSerializer(many=True)},
        tags=['analytics'],
    )
    def get(self, request):
        """Consulta promedios por estudiante, filtrando por institución, estudiante o período."""
        institution_id = request.query_params.get('institution_id')
        student_id     = request.query_params.get('student_id')
        period_id      = request.query_params.get('period_id')

        qs = scope(StudentAvg.objects.all(), request.user)
        if request.user.role == 'PARENT':
            children = Student.objects.filter(parent_id=request.user.pk).values_list('user_id', flat=True)
            qs = qs.filter(student_id__in=list(children))
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        if student_id:
            qs = qs.filter(student_id=student_id)
        if period_id:
            qs = qs.filter(academic_period_id=period_id)

        return Response(StudentAvgSerializer(qs, many=True).data)


class GroupAvgView(APIView):
    """Promedios por grupo."""

    permission_classes = [IsStaff]

    @extend_schema(
        summary='Promedio por grupo',
        description='Consulta la vista v_group_avg.',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
            OpenApiParameter('group_id',       OpenApiTypes.UUID, description='Filtrar por grupo'),
            OpenApiParameter('period_id',      OpenApiTypes.UUID, description='Filtrar por período'),
        ],
        responses={200: GroupAvgSerializer(many=True)},
        tags=['analytics'],
    )
    def get(self, request):
        """Consulta promedios por grupo, filtrando por institución, grupo o período."""
        institution_id = request.query_params.get('institution_id')
        group_id       = request.query_params.get('group_id')
        period_id      = request.query_params.get('period_id')

        qs = scope(GroupAvg.objects.all(), request.user)
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        if group_id:
            qs = qs.filter(group_id=group_id)
        if period_id:
            qs = qs.filter(academic_period_id=period_id)

        return Response(GroupAvgSerializer(qs, many=True).data)


class TeacherAvgView(APIView):
    """Promedios por docente."""

    permission_classes = [IsStaff]

    @extend_schema(
        summary='Promedio por docente',
        description='Consulta la vista v_teacher_avg.',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
            OpenApiParameter('teacher_id',     OpenApiTypes.UUID, description='Filtrar por docente'),
            OpenApiParameter('period_id',      OpenApiTypes.UUID, description='Filtrar por período'),
        ],
        responses={200: TeacherAvgSerializer(many=True)},
        tags=['analytics'],
    )
    def get(self, request):
        """Consulta promedios por docente, filtrando por institución, docente o período."""
        institution_id = request.query_params.get('institution_id')
        teacher_id     = request.query_params.get('teacher_id')
        period_id      = request.query_params.get('period_id')

        qs = scope(TeacherAvg.objects.all(), request.user)
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        if teacher_id:
            qs = qs.filter(teacher_id=teacher_id)
        if period_id:
            qs = qs.filter(academic_period_id=period_id)

        return Response(TeacherAvgSerializer(qs, many=True).data)


class StudentRankingView(APIView):
    """Ranking de estudiantes."""

    permission_classes = [IsStaff]

    @extend_schema(
        summary='Ranking de estudiantes',
        description='Consulta la vista v_student_ranking. Devuelve posición por institución y período.',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
            OpenApiParameter('period_id',      OpenApiTypes.UUID, description='Filtrar por período'),
            OpenApiParameter('grade_id',       OpenApiTypes.UUID, description='Filtrar por grado'),
        ],
        responses={200: StudentRankingSerializer(many=True)},
        tags=['analytics'],
    )
    def get(self, request):
        """Consulta el ranking, filtrando por institución, período o grado."""
        institution_id = request.query_params.get('institution_id')
        period_id      = request.query_params.get('period_id')
        grade_id       = request.query_params.get('grade_id')

        qs = scope(StudentRanking.objects.all(), request.user)
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        if period_id:
            qs = qs.filter(academic_period_id=period_id)
        if grade_id:
            qs = qs.filter(grade_id=grade_id)

        return Response(StudentRankingSerializer(qs.order_by('ranking'), many=True).data)
