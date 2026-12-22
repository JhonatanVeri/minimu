"""
Archivo      : academic/views.py
Descripción  : Vistas REST para estructura académica — períodos, grados, grupos,
               materias y cursos. Todos los recursos están aislados por institución.
               Los cursos relacionan una materia, un grupo y un docente.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, config.permissions, academic.models
"""

from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes

from .models import AcademicPeriod, Grade, Group, Subject, Course
from .serializers import (
    AcademicPeriodSerializer, GradeSerializer,
    GroupSerializer, SubjectSerializer, CourseSerializer
)
from students.models import Student
from config.permissions import IsStaff, IsDirector, IsStaffOrStudent


# ── Generic detail mixin ──────────────────────────────────────────────────────

class _DetailMixin:
    """Provides GET, PATCH, DELETE for a single object."""
    model      = None
    serializer = None
    perm_get   = IsStaff
    perm_write = IsDirector

    def get_permissions(self):
        """Define los permisos según el método HTTP."""
        if self.request.method == 'GET':
            return [self.perm_get()]
        return [self.perm_write()]

    def _get_obj(self, pk):
        """Devuelve el objeto del modelo o None si no existe."""
        try:
            return self.model.objects.get(pk=pk)
        except self.model.DoesNotExist:
            return None

    def get(self, request, pk):
        """Devuelve el detalle del objeto."""
        obj = self._get_obj(pk)
        if obj is None:
            return Response({'error': 'No encontrado'}, status=status.HTTP_404_NOT_FOUND)
        return Response(self.serializer(obj).data)

    def patch(self, request, pk):
        """Actualiza parcialmente el objeto."""
        obj = self._get_obj(pk)
        if obj is None:
            return Response({'error': 'No encontrado'}, status=status.HTTP_404_NOT_FOUND)
        s = self.serializer(obj, data=request.data, partial=True)
        if s.is_valid():
            s.save()
            return Response(s.data)
        return Response(s.errors, status=status.HTTP_400_BAD_REQUEST)

    def delete(self, request, pk):
        """Elimina el objeto; responde 409 si tiene datos asociados."""
        obj = self._get_obj(pk)
        if obj is None:
            return Response({'error': 'No encontrado'}, status=status.HTTP_404_NOT_FOUND)
        try:
            obj.delete()
        except Exception as e:
            return Response(
                {'error': f'No se puede eliminar: tiene datos asociados ({e})'},
                status=status.HTTP_409_CONFLICT,
            )
        return Response(status=status.HTTP_204_NO_CONTENT)


class AcademicPeriodListView(APIView):
    """Períodos académicos."""

    def get_permissions(self):
        """Crear exige rol DIRECTOR o superior."""
        if self.request.method == 'POST':
            return [IsDirector()]
        return [IsStaff()]

    @extend_schema(
        summary='Listar períodos académicos',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
        ],
        responses={200: AcademicPeriodSerializer(many=True)},
        tags=['academic'],
    )
    def get(self, request):
        """Lista los períodos académicos."""
        institution_id = request.query_params.get('institution_id')
        qs = AcademicPeriod.objects.all()
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        return Response(AcademicPeriodSerializer(qs, many=True).data)

    @extend_schema(
        summary='Crear período académico',
        request=AcademicPeriodSerializer,
        responses={201: AcademicPeriodSerializer, 400: OpenApiTypes.OBJECT},
        tags=['academic'],
    )
    def post(self, request):
        """Crea un período académico."""
        serializer = AcademicPeriodSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class GradeListView(APIView):
    """Grados."""

    def get_permissions(self):
        """Crear exige rol DIRECTOR o superior."""
        if self.request.method == 'POST':
            return [IsDirector()]
        return [IsStaff()]

    @extend_schema(
        summary='Listar grados',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
        ],
        responses={200: GradeSerializer(many=True)},
        tags=['academic'],
    )
    def get(self, request):
        """Lista los grados."""
        institution_id = request.query_params.get('institution_id')
        qs = Grade.objects.all()
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        return Response(GradeSerializer(qs, many=True).data)

    @extend_schema(
        summary='Crear grado',
        request=GradeSerializer,
        responses={201: GradeSerializer, 400: OpenApiTypes.OBJECT},
        tags=['academic'],
    )
    def post(self, request):
        """Crea un grado."""
        serializer = GradeSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class GroupListView(APIView):
    """Grupos."""

    def get_permissions(self):
        """Crear exige rol DIRECTOR o superior."""
        if self.request.method == 'POST':
            return [IsDirector()]
        return [IsStaff()]

    @extend_schema(
        summary='Listar grupos',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
            OpenApiParameter('grade_id', OpenApiTypes.UUID, description='Filtrar por grado'),
        ],
        responses={200: GroupSerializer(many=True)},
        tags=['academic'],
    )
    def get(self, request):
        """Lista los grupos, filtrando por institución o grado."""
        institution_id = request.query_params.get('institution_id')
        grade_id       = request.query_params.get('grade_id')
        qs = Group.objects.select_related('grade').all()
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        if grade_id:
            qs = qs.filter(grade_id=grade_id)
        return Response(GroupSerializer(qs, many=True).data)

    @extend_schema(
        summary='Crear grupo',
        request=GroupSerializer,
        responses={201: GroupSerializer, 400: OpenApiTypes.OBJECT},
        tags=['academic'],
    )
    def post(self, request):
        """Crea un grupo."""
        serializer = GroupSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class SubjectListView(APIView):
    """Materias."""

    def get_permissions(self):
        """Crear exige rol DIRECTOR o superior."""
        if self.request.method == 'POST':
            return [IsDirector()]
        return [IsStaff()]

    @extend_schema(
        summary='Listar materias',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
            OpenApiParameter('grade_id', OpenApiTypes.UUID, description='Filtrar por grado'),
        ],
        responses={200: SubjectSerializer(many=True)},
        tags=['academic'],
    )
    def get(self, request):
        """Lista las materias, filtrando por institución o grado."""
        institution_id = request.query_params.get('institution_id')
        grade_id       = request.query_params.get('grade_id')
        qs = Subject.objects.select_related('grade').all()
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        if grade_id:
            qs = qs.filter(grade_id=grade_id)
        return Response(SubjectSerializer(qs, many=True).data)

    @extend_schema(
        summary='Crear materia',
        request=SubjectSerializer,
        responses={201: SubjectSerializer, 400: OpenApiTypes.OBJECT},
        tags=['academic'],
    )
    def post(self, request):
        """Crea una materia."""
        serializer = SubjectSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class CourseListView(APIView):
    """Cursos (materia, grupo, docente y período)."""

    def get_permissions(self):
        """Crear exige rol DIRECTOR o superior."""
        if self.request.method == 'POST':
            return [IsDirector()]
        return [IsStaffOrStudent()]

    @extend_schema(
        summary='Listar cursos',
        description='Estudiantes ven automáticamente solo los cursos de su grupo.',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
            OpenApiParameter('group_id', OpenApiTypes.UUID, description='Filtrar por grupo'),
            OpenApiParameter('teacher_id', OpenApiTypes.UUID, description='Filtrar por docente'),
            OpenApiParameter('period_id', OpenApiTypes.UUID, description='Filtrar por período'),
        ],
        responses={200: CourseSerializer(many=True)},
        tags=['academic'],
    )
    def get(self, request):
        """
        Lista cursos. Un estudiante solo ve los de su grupo; los demás pueden filtrar por
        institución, grupo, docente o período.
        """
        qs = Course.objects.select_related(
            'subject', 'group', 'teacher', 'academic_period'
        ).all()

        # Estudiante: forzar filtro a su propio grupo
        if request.user.role == 'STUDENT':
            try:
                student = Student.objects.get(user=request.user)
                qs = qs.filter(group_id=student.group_id, institution_id=student.institution_id)
            except Student.DoesNotExist:
                return Response([], status=200)
            return Response(CourseSerializer(qs, many=True).data)

        institution_id = request.query_params.get('institution_id')
        group_id       = request.query_params.get('group_id')
        teacher_id     = request.query_params.get('teacher_id')
        period_id      = request.query_params.get('period_id')
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        if group_id:
            qs = qs.filter(group_id=group_id)
        if teacher_id:
            qs = qs.filter(teacher_id=teacher_id)
        if period_id:
            qs = qs.filter(academic_period_id=period_id)
        return Response(CourseSerializer(qs, many=True).data)

    @extend_schema(
        summary='Crear curso',
        request=CourseSerializer,
        responses={201: CourseSerializer, 400: OpenApiTypes.OBJECT},
        tags=['academic'],
    )
    def post(self, request):
        """Crea un curso a partir de los nombres de materia y grupo, creando estos si aún no existen."""
        data           = request.data
        institution_id = data.get('institution')
        grade_id       = data.get('grade')
        subject_name   = (data.get('subject_name') or '').strip()
        group_name     = (data.get('group_name') or '').strip()

        if not all([institution_id, grade_id, subject_name, group_name]):
            return Response(
                {'error': 'institution, grade, subject_name y group_name son requeridos'},
                status=status.HTTP_400_BAD_REQUEST,
            )

        try:
            grade = Grade.objects.get(pk=grade_id, institution_id=institution_id)
        except Grade.DoesNotExist:
            return Response({'error': 'Grado no encontrado'}, status=status.HTTP_400_BAD_REQUEST)

        # Buscar o crear Subject
        subject = Subject.objects.filter(
            grade=grade, institution_id=institution_id, name__iexact=subject_name
        ).first()
        if not subject:
            subject = Subject.objects.create(
                grade=grade, institution_id=institution_id, name=subject_name
            )

        # Buscar o crear Group
        group = Group.objects.filter(
            grade=grade, institution_id=institution_id, name__iexact=group_name
        ).first()
        if not group:
            group = Group.objects.create(
                grade=grade, institution_id=institution_id, name=group_name
            )

        course_data = {
            'subject':          str(subject.id),
            'group':            str(group.id),
            'institution':      institution_id,
            'academic_period':  data.get('academic_period'),
        }
        if data.get('teacher'):
            course_data['teacher'] = data['teacher']

        serializer = CourseSerializer(data=course_data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


# ── Detail views ──────────────────────────────────────────────────────────────

class AcademicPeriodDetailView(_DetailMixin, APIView):
    """Detalle, edición y borrado de un período académico."""

    model      = AcademicPeriod
    serializer = AcademicPeriodSerializer


class GradeDetailView(_DetailMixin, APIView):
    """Detalle, edición y borrado de un grado."""

    model      = Grade
    serializer = GradeSerializer


class GroupDetailView(_DetailMixin, APIView):
    """Detalle, edición y borrado de un grupo."""

    model      = Group
    serializer = GroupSerializer
