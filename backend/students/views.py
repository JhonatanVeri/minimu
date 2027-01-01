"""
Archivo      : students/views.py
Descripción  : Vistas REST para matrícula de estudiantes.
               Incluye importación masiva desde Excel (openpyxl), envío de
               credenciales por correo al crear estudiante, y endpoint
               /students/my-children/ para que los padres vean sus hijos.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, openpyxl, config.permissions, students.models
"""

import logging
import openpyxl
from django.db import transaction
from django.utils import timezone
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes

from django.db.models import Q
from config.pagination import listing
from accounts.views import send_activation, unusable_password
from .models import Parent, Student, StudentImport
from .serializers import ParentSerializer, StudentSerializer, StudentImportSerializer
from accounts.models import User
from institutions.models import Institution, StaffMembership
from institutions.serializers import InstitutionSerializer
from config.permissions import IsDirector, IsStaff, IsAdmin, IsStaffOrParent, IsStudent
from academic.models import Grade as AcademicGrade, Group as AcademicGroup
from config.tenancy import first_or_none, require_institution, scope, taught_students

logger = logging.getLogger(__name__)


def _placement_is_valid(institution, grade_id, group_id):
    """El grado y el grupo (si se indican) deben ser de la institución."""
    for model, pk in ((AcademicGrade, grade_id), (AcademicGroup, group_id)):
        if pk and first_or_none(model.objects.filter(institution=institution), pk) is None:
            return False
    return True


class ParentListView(APIView):
    """Padres de familia."""

    permission_classes = [IsAdmin]

    @extend_schema(
        summary='Listar padres de familia',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
        ],
        responses={200: ParentSerializer(many=True)},
        tags=['students'],
    )
    def get(self, request):
        """Lista los padres, con filtro opcional por institución de sus hijos."""
        institution_id = request.query_params.get('institution_id')
        qs = scope(Parent.objects.select_related('user'), request.user, 'student__institution_id')
        if institution_id:
            qs = qs.filter(student__institution_id=institution_id)
        qs = qs.distinct()
        return Response(ParentSerializer(qs, many=True).data)


class StudentListView(APIView):
    """Listado y alta de estudiantes."""

    permission_classes = [IsStaff]

    @extend_schema(
        summary='Listar estudiantes',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
            OpenApiParameter('group_id', OpenApiTypes.UUID, description='Filtrar por grupo'),
            OpenApiParameter('grade_id', OpenApiTypes.UUID, description='Filtrar por grado'),
        ],
        responses={200: StudentSerializer(many=True)},
        tags=['students'],
    )
    def get(self, request):
        """Lista estudiantes filtrando por institución, grupo, grado o curso."""
        institution_id = request.query_params.get('institution_id')
        group_id       = request.query_params.get('group_id')
        grade_id       = request.query_params.get('grade_id')
        course_id      = request.query_params.get('course_id')

        qs = Student.objects.select_related(
            'user', 'parent__user', 'group', 'grade', 'institution'
        ).all()
        qs = taught_students(scope(qs, request.user), request.user)

        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        if group_id:
            qs = qs.filter(group_id=group_id)
        if grade_id:
            qs = qs.filter(grade_id=grade_id)
        if course_id:
            # Course → group (FK), Student → group (FK): filtrar por el grupo del curso
            qs = qs.filter(group__course__id=course_id)
        search = request.query_params.get('search', '').strip()
        if search:
            qs = qs.filter(Q(user__name__icontains=search) | Q(user__email__icontains=search)
                           | Q(document_number__icontains=search))

        return listing(request, qs.order_by('user__name', 'pk'), StudentSerializer)

    def post(self, request):
        """
        Crea el estudiante y le envía el enlace para elegir su contraseña. Requiere grado y grupo.
        """
        name = request.data.get('name', '').strip()
        email = request.data.get('email', '').strip()
        document_number = request.data.get('document_number', '').strip()
        grade_id = request.data.get('grade_id') or None
        group_id = request.data.get('group_id') or None
        institution_id = request.data.get('institution_id')

        if not name or not email:
            return Response(
                {'error': 'Nombre y email son obligatorios'},
                status=status.HTTP_400_BAD_REQUEST
            )

        if not institution_id:
            membership = StaffMembership.objects.filter(
                user=request.user,
                is_active=True
            ).first()
            if not membership:
                return Response(
                    {'error': 'No se encontró institución asociada'},
                    status=status.HTTP_400_BAD_REQUEST
                )
            institution_id = membership.institution_id

        require_institution(request.user, institution_id)
        try:
            institution = Institution.objects.get(pk=institution_id)
        except Institution.DoesNotExist:
            return Response(
                {'error': 'Institución no encontrada'},
                status=status.HTTP_404_NOT_FOUND
            )

        if not grade_id or not group_id:
            return Response(
                {'error': 'Selecciona el grado y el grupo del estudiante'},
                status=status.HTTP_400_BAD_REQUEST
            )

        if not _placement_is_valid(institution, grade_id, group_id):
            return Response(
                {'error': 'El grado o el grupo no pertenecen a la institución'},
                status=status.HTTP_400_BAD_REQUEST
            )

        document_number = document_number or email.split('@')[0]
        if Student.objects.filter(institution=institution, document_number=document_number).exists():
            return Response(
                {'error': 'Ya existe un estudiante con ese documento'},
                status=status.HTTP_400_BAD_REQUEST
            )

        if User.objects.find_by_email(email):
            return Response(
                {'error': 'Ya existe un usuario con ese email'},
                status=status.HTTP_400_BAD_REQUEST
            )

        # El padre se vincula después, con su correo real
        with transaction.atomic():
            student_user = User.objects.create(
                name=name,
                email=email,
                password=unusable_password(),
                role='STUDENT',
                is_active=True,
            )
            student = Student.objects.create(
                user=student_user,
                institution=institution,
                document_number=document_number,
                grade_id=grade_id,
                group_id=group_id,
            )

        return Response({
            'id': str(student.user.id),
            'name': student_user.name,
            'email': student_user.email,
            'activation_sent': send_activation(student_user),
        }, status=status.HTTP_201_CREATED)


class StudentDetailView(APIView):
    """Detalle de un estudiante."""

    permission_classes = [IsStaffOrParent]

    @extend_schema(
        summary='Detalle de estudiante',
        responses={200: StudentSerializer, 404: OpenApiTypes.OBJECT},
        tags=['students'],
    )
    def get(self, request, pk):
        """Devuelve los datos de un estudiante."""
        students = scope(Student.objects.select_related('user', 'parent__user', 'group', 'grade'), request.user)
        students = taught_students(students, request.user)
        if request.user.role == 'PARENT':
            students = students.filter(parent_id=request.user.pk)
        try:
            student = students.get(pk=pk)
        except Student.DoesNotExist:
            return Response(
                {'error': 'Estudiante no encontrado'},
                status=status.HTTP_404_NOT_FOUND
            )
        return Response(StudentSerializer(student).data)

    def patch(self, request, pk):
        """Cambia nombre, documento, grado o grupo. Requiere rol director o superior."""
        if not IsDirector().has_permission(request, self):
            return Response({'error': 'No autorizado'}, status=status.HTTP_403_FORBIDDEN)
        student = first_or_none(scope(Student.objects.select_related('user'), request.user), pk)
        if student is None:
            return Response({'error': 'Estudiante no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        name = str(request.data.get('name') or student.user.name).strip()
        document = str(request.data.get('document_number') or student.document_number).strip()
        grade_id = request.data.get('grade_id') or student.grade_id
        group_id = request.data.get('group_id') or student.group_id
        if not _placement_is_valid(student.institution, grade_id, group_id):
            return Response({'error': 'El grado o el grupo no pertenecen a la institución'},
                            status=status.HTTP_400_BAD_REQUEST)
        if Student.objects.filter(institution=student.institution, document_number=document).exclude(pk=pk).exists():
            return Response({'error': 'Ya existe un estudiante con ese documento'},
                            status=status.HTTP_400_BAD_REQUEST)
        with transaction.atomic():
            User.objects.filter(pk=student.user_id).update(name=name)
            Student.objects.filter(pk=pk).update(document_number=document, grade_id=grade_id, group_id=group_id)
        fresh = Student.objects.select_related('user', 'parent__user', 'group', 'grade').get(pk=pk)
        return Response(StudentSerializer(fresh).data)


class StudentImportView(APIView):
    """Carga masiva de estudiantes."""

    permission_classes = [IsAdmin]

    @extend_schema(
        summary='Importar estudiantes desde Excel',
        description='''Sube un archivo .xlsx con las siguientes columnas en orden:
        name | email | password | document_number | group_id | grade_id | parent_email.
        Devuelve un reporte de éxitos y errores por fila.''',
        request=OpenApiTypes.BINARY,
        responses={200: OpenApiTypes.OBJECT, 400: OpenApiTypes.OBJECT},
        tags=['students'],
    )
    def post(self, request):
        """
        Importa estudiantes desde un Excel (nombre, correo, contraseña, documento, grupo, grado y
        correo del padre). Cada fila se procesa por separado y los errores quedan registrados en la
        importación.
        """
        file = request.FILES.get('file')
        institution_id = request.data.get('institution_id')

        if not file or not institution_id:
            return Response(
                {'error': 'file e institution_id son requeridos'},
                status=status.HTTP_400_BAD_REQUEST
            )

        require_institution(request.user, institution_id)
        if not file.name.lower().endswith('.xlsx') or file.size > 5 * 1024 * 1024:
            return Response(
                {'error': 'El archivo debe ser .xlsx y pesar máximo 5 MB'},
                status=status.HTTP_400_BAD_REQUEST
            )
        try:
            institution = Institution.objects.get(pk=institution_id)
        except Institution.DoesNotExist:
            return Response(
                {'error': 'Institución no encontrada'},
                status=status.HTTP_404_NOT_FOUND
            )

        import_record = StudentImport.objects.create(
            institution=institution,
            uploaded_by=request.user,
            file_name=file.name,
            status='PENDING'
        )

        errors = []
        success_count = 0

        try:
            wb = openpyxl.load_workbook(file)
            ws = wb.active
            rows = list(ws.iter_rows(min_row=2, values_only=True))

            StudentImport.objects.filter(pk=import_record.pk).update(total_rows=len(rows))

            for i, row in enumerate(rows, start=2):
                try:
                    name, email, password, document_number, group_id, grade_id, parent_email = row[:7]

                    if not all([name, email, password, document_number, group_id, grade_id, parent_email]):
                        errors.append({'row': i, 'error': 'Faltan campos obligatorios'})
                        continue

                    try:
                        parent_user = User.objects.find_by_email(parent_email)
                        parent = Parent.objects.get(user=parent_user)
                    except Parent.DoesNotExist:
                        errors.append({'row': i, 'error': f'Padre no encontrado: {parent_email}'})
                        continue

                    if not _placement_is_valid(institution, grade_id, group_id):
                        errors.append({'row': i, 'error': 'El grado o el grupo no pertenecen a la institución'})
                        continue

                    if User.objects.find_by_email(email):
                        errors.append({'row': i, 'error': f'Email ya existe: {email}'})
                        continue

                    with transaction.atomic():
                        student_user = User.objects.create_user(
                            email=email,
                            name=name,
                            password=password,
                            role='STUDENT'
                        )

                        Student.objects.create(
                            user=student_user,
                            parent=parent,
                            group_id=group_id,
                            grade_id=grade_id,
                            institution=institution,
                            document_number=str(document_number)
                        )

                    success_count += 1

                except Exception:
                    logger.exception('Importación %s: fila %s', import_record.pk, i)
                    errors.append({'row': i, 'error': 'No se pudo crear; revisa los datos de la fila'})

            final_status = 'SUCCESS' if not errors else ('PARTIAL' if success_count else 'FAILED')
            StudentImport.objects.filter(pk=import_record.pk).update(
                status=final_status,
                error_detail=errors if errors else None,
                processed_at=timezone.now()
            )

        except Exception:
            logger.exception('Importación %s ilegible', import_record.pk)
            StudentImport.objects.filter(pk=import_record.pk).update(
                status='FAILED',
                error_detail=[{'error': 'No se pudo leer el archivo'}],
                processed_at=timezone.now()
            )
            return Response({'error': 'No se pudo leer el archivo'}, status=status.HTTP_400_BAD_REQUEST)

        return Response({
            'import_id': str(import_record.pk),
            'total_rows': len(rows),
            'success_count': success_count,
            'error_count': len(errors),
            'errors': errors,
            'status': final_status,
        })


class StudentImportListView(APIView):
    """Historial de cargas masivas."""

    permission_classes = [IsAdmin]

    @extend_schema(
        summary='Historial de importaciones',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
        ],
        responses={200: StudentImportSerializer(many=True)},
        tags=['students'],
    )
    def get(self, request):
        """Lista las importaciones, de la más reciente a la más antigua."""
        institution_id = request.query_params.get('institution_id')
        qs = scope(StudentImport.objects.all(), request.user).order_by('-created_at')
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        return Response(StudentImportSerializer(qs, many=True).data)


class StudentParentLinkView(APIView):
    """Vinculación de un padre con un estudiante."""

    permission_classes = [IsAdmin]

    def post(self, request, pk):
        """
        Asocia al estudiante el padre indicado por correo; si no existe lo crea y le envía una
        contraseña temporal.
        """
        parent_name = request.data.get('parent_name', '').strip()
        parent_email = request.data.get('parent_email', '').strip()
        parent_phone = request.data.get('parent_phone', '').strip()

        if not parent_email or not parent_name:
            return Response(
                {'error': 'Nombre y email del padre son obligatorios'},
                status=status.HTTP_400_BAD_REQUEST
            )

        try:
            scope(Student.objects.select_related('user'), request.user).get(pk=pk)
        except Student.DoesNotExist:
            return Response(
                {'error': 'Estudiante no encontrado'},
                status=status.HTTP_404_NOT_FOUND
            )

        parent_created = False

        parent_user = User.objects.find_by_email(parent_email)
        if parent_user is None:
            parent_user = User.objects.create(
                name=parent_name,
                email=parent_email,
                password=unusable_password(),
                role='PARENT',
                is_active=True,
            )
            Parent.objects.create(user=parent_user, phone=parent_phone or None)
            parent_created = True

        if parent_user.role != 'PARENT':
            return Response(
                {'error': 'Ese correo pertenece a un usuario que no es padre de familia'},
                status=status.HTTP_400_BAD_REQUEST
            )

        try:
            parent = Parent.objects.get(user=parent_user)
        except Parent.DoesNotExist:
            Parent.objects.create(user=parent_user, phone=parent_phone or None)
            parent = Parent.objects.get(user=parent_user)

        Student.objects.filter(pk=pk).update(parent=parent)

        email_sent = send_activation(parent_user) if parent_created else False

        return Response({
            'message': 'Padre vinculado correctamente.',
            'parent_email': parent_email,
            'parent_name': parent_name,
            'email_sent': email_sent,
        })


class StudentMeView(APIView):
    """El estudiante autenticado consulta su propio perfil e institución."""
    permission_classes = [IsStudent]

    def get(self, request):
        """Devuelve el perfil académico del estudiante autenticado."""
        try:
            student = Student.objects.select_related(
                'user', 'grade', 'group', 'institution'
            ).get(user=request.user)
        except Student.DoesNotExist:
            return Response({'error': 'No eres estudiante registrado'}, status=status.HTTP_404_NOT_FOUND)

        return Response({
            'id': str(student.user.id),
            'name': student.user.name,
            'email': student.user.email,
            'institution': InstitutionSerializer(student.institution).data,
            'grade': student.grade.name if student.grade else None,
            'group': student.group.name if student.group else None,
        })


class MyChildrenView(APIView):
    """El padre autenticado consulta sus propios hijos."""
    permission_classes = [IsStaffOrParent]

    def get(self, request):
        """Lista los hijos del padre autenticado; devuelve una lista vacía si no es padre."""
        try:
            parent = Parent.objects.get(user=request.user)
        except Parent.DoesNotExist:
            return Response([], status=status.HTTP_200_OK)

        students = Student.objects.select_related(
            'user', 'grade', 'group', 'institution'
        ).filter(parent=parent)

        data = [
            {
                'user': str(s.user.id),
                'name': s.user.name,
                'email': s.user.email,
                'grade_name': s.grade.name if s.grade else '',
                'group_name': s.group.name if s.group else '',
                'institution_id': str(s.institution.id) if s.institution else None,
            }
            for s in students
        ]
        return Response(data)
