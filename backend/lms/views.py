"""
Archivo      : lms/views.py
Descripción  : Vistas del módulo LMS — semanas, actividades (TASK/FORM/PDF/FORUM),
               entregas de estudiantes, respuestas a formularios y foros de discusión.
               El acceso está segmentado por rol: docentes crean, estudiantes entregan.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, config.permissions, lms.models, lms.serializers
"""

from django.db import transaction
from django.utils import timezone
from rest_framework.views import APIView
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework import status
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes

from .models import (
    CourseWeek, Activity, Form, FormQuestion, FormOption,
    Forum, ForumPost, Submission, StudentCourseStatus,
)
from .serializers import (
    CourseWeekSerializer, ActivitySerializer,
    FormSerializer, FormStudentSerializer,
    FormQuestionSerializer, FormOptionSerializer,
    ForumSerializer, ForumPostSerializer,
    SubmissionSerializer, FormResponseSerializer,
    StudentCourseStatusSerializer,
)
from config.permissions import IsStudent, IsTeacher, IsStaff, IsStaffOrStudent
from config.tenancy import check_tenant, first_or_none, scope, taught_only
from students.models import Student


def _by_course(qs, user):
    """Recorta a la institución; un estudiante ve los cursos de su grupo y un padre los de sus hijos."""
    qs = taught_only(scope(qs, user), user, 'course__')
    if user.role in ('STUDENT', 'PARENT'):
        own = 'user_id' if user.role == 'STUDENT' else 'parent_id'
        groups = Student.objects.filter(**{own: user.pk}).values('group_id')
        qs = qs.filter(course__group_id__in=groups)
    return qs


def _weeks(user):
    """Semanas visibles para el usuario; estudiantes y padres solo las habilitadas."""
    qs = _by_course(CourseWeek.objects.all(), user)
    if user.role in ('STUDENT', 'PARENT'):
        qs = qs.filter(is_enabled=True)
    return qs


def _activities(user):
    """Actividades visibles para el usuario."""
    qs = _by_course(Activity.objects.select_related('course_week', 'course__subject').prefetch_related('resources'), user)
    if user.role in ('STUDENT', 'PARENT'):
        qs = qs.filter(course_week__is_enabled=True, opens_at__lte=timezone.now())
    return qs


def _forms(user):
    """Formularios de las actividades visibles."""
    return Form.objects.filter(activity__in=_activities(user))


def _questions(user):
    """Preguntas de los formularios visibles."""
    return FormQuestion.objects.filter(form__in=_forms(user))


def _options(user):
    """Opciones de las preguntas visibles."""
    return FormOption.objects.filter(question__in=_questions(user))


def _forums(user):
    """Foros de las actividades visibles."""
    return Forum.objects.filter(activity__in=_activities(user))


def _submissions(user):
    """Entregas de la institución; un estudiante solo las suyas."""
    qs = scope(Submission.objects.select_related('student__user', 'activity__course__subject', 'graded_by'), user)
    qs = taught_only(qs, user, 'activity__course__')
    if user.role == 'STUDENT':
        qs = qs.filter(student_id=user.pk)
    return qs


class CourseWeekListView(APIView):
    """Semanas de un curso."""

    def get_permissions(self):
        """Crear exige rol de docente o superior."""
        if self.request.method == 'POST':
            return [IsTeacher()]
        return [IsStaffOrStudent()]

    @extend_schema(
        summary='Listar semanas del curso',
        parameters=[
            OpenApiParameter('course_id', OpenApiTypes.UUID, description='Filtrar por curso'),
        ],
        responses={200: CourseWeekSerializer(many=True)},
        tags=['lms'],
    )
    def get(self, request):
        """Lista las semanas, con filtro por curso."""
        course_id = request.query_params.get('course_id')
        qs = _weeks(request.user)
        if course_id:
            qs = qs.filter(course_id=course_id)
        return Response(CourseWeekSerializer(qs, many=True).data)

    @extend_schema(
        summary='Crear semana',
        request=CourseWeekSerializer,
        responses={201: CourseWeekSerializer, 400: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def post(self, request):
        """Crea una semana."""
        serializer = CourseWeekSerializer(data=request.data)
        if serializer.is_valid():
            check_tenant(request.user, serializer.validated_data)
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class CourseWeekDetailView(APIView):
    """Consulta, edición y borrado de una semana."""

    def get_permissions(self):
        """Editar y borrar exigen rol de docente o superior."""
        if self.request.method in ('PATCH', 'DELETE'):
            return [IsTeacher()]
        return [IsStaffOrStudent()]

    def _get(self, pk):
        """Devuelve la semana o None."""
        try:
            return _weeks(self.request.user).get(pk=pk)
        except CourseWeek.DoesNotExist:
            return None

    @extend_schema(summary='Detalle de semana', responses={200: CourseWeekSerializer, 404: OpenApiTypes.OBJECT}, tags=['lms'])
    def get(self, request, pk):
        """Devuelve el detalle de la semana."""
        week = self._get(pk)
        if not week:
            return Response({'error': 'Semana no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        return Response(CourseWeekSerializer(week).data)

    @extend_schema(summary='Actualizar semana', request=CourseWeekSerializer, responses={200: CourseWeekSerializer, 400: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT}, tags=['lms'])
    def patch(self, request, pk):
        """Actualiza parcialmente la semana."""
        week = self._get(pk)
        if not week:
            return Response({'error': 'Semana no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        serializer = CourseWeekSerializer(week, data=request.data, partial=True)
        if serializer.is_valid():
            check_tenant(request.user, serializer.validated_data, week)
            serializer.save()
            return Response(serializer.data)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @extend_schema(summary='Eliminar semana (y sus actividades)', responses={204: None, 404: OpenApiTypes.OBJECT}, tags=['lms'])
    def delete(self, request, pk):
        """Elimina la semana y sus actividades."""
        week = self._get(pk)
        if not week:
            return Response({'error': 'Semana no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        week.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


class ActivityDetailView(APIView):
    """Consulta, edición y borrado de una actividad."""

    def get_permissions(self):
        """Editar y borrar exigen rol de docente o superior."""
        if self.request.method in ('PATCH', 'DELETE'):
            return [IsTeacher()]
        return [IsStaffOrStudent()]

    def _get(self, pk):
        """Devuelve la actividad con sus recursos, o None."""
        try:
            return _activities(self.request.user).get(pk=pk)
        except Activity.DoesNotExist:
            return None

    @extend_schema(summary='Detalle de actividad', responses={200: ActivitySerializer, 404: OpenApiTypes.OBJECT}, tags=['lms'])
    def get(self, request, pk):
        """Devuelve el detalle de la actividad."""
        activity = self._get(pk)
        if not activity:
            return Response({'error': 'Actividad no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        return Response(ActivitySerializer(activity).data)

    @extend_schema(summary='Actualizar actividad', request=ActivitySerializer, responses={200: ActivitySerializer, 400: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT}, tags=['lms'])
    def patch(self, request, pk):
        """Actualiza parcialmente la actividad."""
        activity = self._get(pk)
        if not activity:
            return Response({'error': 'Actividad no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        serializer = ActivitySerializer(activity, data=request.data, partial=True)
        if serializer.is_valid():
            check_tenant(request.user, serializer.validated_data, activity)
            serializer.save()
            return Response(serializer.data)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @extend_schema(summary='Eliminar actividad', responses={204: None, 404: OpenApiTypes.OBJECT}, tags=['lms'])
    def delete(self, request, pk):
        """Elimina la actividad."""
        activity = self._get(pk)
        if not activity:
            return Response({'error': 'Actividad no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        activity.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


class ActivityListView(APIView):
    """Actividades de los cursos."""

    def get_permissions(self):
        """Crear exige rol de docente o superior."""
        if self.request.method == 'POST':
            return [IsTeacher()]
        return [IsAuthenticated()]

    @extend_schema(
        summary='Listar actividades',
        parameters=[
            OpenApiParameter('course_id', OpenApiTypes.UUID, description='Filtrar por curso'),
            OpenApiParameter('week_id',   OpenApiTypes.UUID, description='Filtrar por semana'),
            OpenApiParameter('group_id',  OpenApiTypes.UUID, description='Filtrar por grupo (útil para padres)'),
        ],
        responses={200: ActivitySerializer(many=True)},
        tags=['lms'],
    )
    def get(self, request):
        """Lista actividades, filtrando por curso, semana o grupo."""
        course_id = request.query_params.get('course_id')
        week_id   = request.query_params.get('week_id')
        group_id  = request.query_params.get('group_id')
        qs = _activities(request.user)
        if course_id:
            qs = qs.filter(course_id=course_id)
        if week_id:
            qs = qs.filter(course_week_id=week_id)
        if group_id:
            qs = qs.filter(course__group_id=group_id)
        return Response(ActivitySerializer(qs, many=True).data)

    @extend_schema(
        summary='Crear actividad',
        description='Tipo puede ser FORM, PDF o FORUM. Las fechas opens_at deben ser anteriores a closes_at.',
        request=ActivitySerializer,
        responses={201: ActivitySerializer, 400: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def post(self, request):
        """
        Crea una actividad. Si no se indica semana usa la primera del curso, creando una general si
        no hay ninguna.
        """
        data = request.data.copy() if hasattr(request.data, 'copy') else dict(request.data)

        # Auto-resolve course_week: find first week for the course, or create one
        if not data.get('course_week') and data.get('course'):
            try:
                from academic.models import Course as AcademicCourse
                course_obj = taught_only(scope(AcademicCourse.objects, request.user), request.user).get(pk=data['course'])
                week = CourseWeek.objects.filter(course=course_obj).order_by('week_number').first()
                if not week:
                    week = CourseWeek.objects.create(
                        course=course_obj,
                        institution_id=course_obj.institution_id,
                        week_number=1,
                        title='General',
                        is_enabled=True,
                    )
                data['course_week'] = str(week.id)
            except Exception:
                pass

        serializer = ActivitySerializer(data=data)
        if serializer.is_valid():
            check_tenant(request.user, serializer.validated_data)
            serializer.save(created_by=request.user)
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class FormDetailView(APIView):
    """Vista docente/staff: banco completo con respuestas correctas."""
    permission_classes = [IsTeacher]

    @extend_schema(
        summary='Ver formulario completo (docente)',
        responses={200: FormSerializer, 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def get(self, request, activity_id):
        """Devuelve el formulario completo de una actividad para el docente."""
        try:
            form = _forms(request.user).prefetch_related('questions__options').get(activity_id=activity_id)
        except Form.DoesNotExist:
            return Response({'error': 'Formulario no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        return Response(FormSerializer(form).data)


class FormStudentView(APIView):
    """Vista estudiante: preguntas/opciones filtradas y mezcladas por estudiante."""
    permission_classes = [IsStaffOrStudent]

    @extend_schema(
        summary='Ver formulario (vista estudiante)',
        description='Devuelve preguntas y opciones personalizadas para el estudiante (bank + shuffle). '
                    'Requiere student_id como query param.',
        parameters=[
            OpenApiParameter('student_id', OpenApiTypes.UUID, description='ID del estudiante', required=True),
        ],
        responses={200: FormStudentSerializer, 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def get(self, request, activity_id):
        """Devuelve el formulario en la versión para estudiantes."""
        # Estudiantes usan su propio user_id como seed; staff puede pasar student_id como param
        if request.user.role == 'STUDENT':
            student_id = str(request.user.id)
        else:
            student_id = str(request.query_params.get('student_id', ''))
        try:
            form = _forms(request.user).prefetch_related('questions__options').get(activity_id=activity_id)
        except Form.DoesNotExist:
            return Response({'error': 'Formulario no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        serializer = FormStudentSerializer(form, context={'student_id': student_id})
        return Response(serializer.data)


class FormSubmitView(APIView):
    """Envío completo de un cuestionario por el estudiante."""

    permission_classes = [IsStudent]

    @extend_schema(
        summary='Responder todo el cuestionario',
        description='Crea la entrega y todas las respuestas juntas: o se guarda todo o nada.',
        request={'application/json': {'type': 'object', 'properties': {'answers': {'type': 'array'}}}},
        responses={201: SubmissionSerializer, 400: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def post(self, request, activity_id):
        """Exige una respuesta por cada pregunta y que la actividad siga abierta."""
        activity = _activities(request.user).filter(pk=activity_id, type='FORM').first()
        if activity is None:
            return Response({'error': 'Cuestionario no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        if timezone.now() > activity.closes_at:
            return Response({'error': 'La actividad ya cerró.'}, status=status.HTTP_400_BAD_REQUEST)
        questions = sorted(str(pk) for pk in FormQuestion.objects.filter(
            form__activity=activity).values_list('pk', flat=True))
        answers = request.data.get('answers')
        if (not questions or not isinstance(answers, list) or not all(isinstance(a, dict) for a in answers)
                or sorted(str(a.get('question')) for a in answers) != questions):
            return Response({'error': 'Responde todas las preguntas.'}, status=status.HTTP_400_BAD_REQUEST)

        with transaction.atomic():
            submission = Submission.objects.select_for_update().filter(
                activity=activity, student_id=request.user.pk).first()
            if submission and (submission.status == 'GRADED' or submission.responses.exists()):
                return Response({'error': 'Ya respondiste este cuestionario.'}, status=status.HTTP_400_BAD_REQUEST)
            if submission is None:
                submission = Submission.objects.create(
                    activity=activity, student_id=request.user.pk, institution_id=activity.institution_id,
                    status='SUBMITTED', submitted_at=timezone.now(),
                )
            for answer in answers:
                serializer = FormResponseSerializer(data={**answer, 'submission': str(submission.pk)})
                serializer.is_valid(raise_exception=True)
                serializer.save()

        submission.refresh_from_db()
        return Response(SubmissionSerializer(submission).data, status=status.HTTP_201_CREATED)


class FormQuestionListView(APIView):
    """Gestión del banco de preguntas de un formulario."""
    permission_classes = [IsTeacher]

    @extend_schema(
        summary='Listar preguntas del formulario',
        responses={200: FormQuestionSerializer(many=True), 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def get(self, request, activity_id):
        """Lista las preguntas del formulario."""
        try:
            form = _forms(request.user).get(activity_id=activity_id)
        except Form.DoesNotExist:
            return Response({'error': 'Formulario no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        qs = form.questions.prefetch_related('options').order_by('order_index')
        return Response(FormQuestionSerializer(qs, many=True).data)

    @extend_schema(
        summary='Crear pregunta en el formulario',
        description='Tipos: MULTIPLE, OPEN, TRUE_FALSE. Para TRUE_FALSE se auto-crean las opciones.',
        request=FormQuestionSerializer,
        responses={201: FormQuestionSerializer, 400: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def post(self, request, activity_id):
        """Agrega una pregunta al formulario."""
        try:
            form = _forms(request.user).get(activity_id=activity_id)
        except Form.DoesNotExist:
            return Response({'error': 'Formulario no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        serializer = FormQuestionSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save(form=form)
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class FormQuestionDetailView(APIView):
    """Edición y borrado de preguntas."""

    permission_classes = [IsTeacher]

    @extend_schema(
        summary='Actualizar pregunta',
        request=FormQuestionSerializer,
        responses={200: FormQuestionSerializer, 400: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def patch(self, request, question_id):
        """Actualiza parcialmente una pregunta."""
        try:
            question = _questions(request.user).prefetch_related('options').get(pk=question_id)
        except FormQuestion.DoesNotExist:
            return Response({'error': 'Pregunta no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        serializer = FormQuestionSerializer(question, data=request.data, partial=True)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @extend_schema(
        summary='Eliminar pregunta',
        responses={204: None, 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def delete(self, request, question_id):
        """Elimina una pregunta."""
        try:
            question = _questions(request.user).get(pk=question_id)
        except FormQuestion.DoesNotExist:
            return Response({'error': 'Pregunta no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        question.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


class FormOptionListView(APIView):
    """Gestión del banco de opciones de una pregunta."""
    permission_classes = [IsTeacher]

    @extend_schema(
        summary='Listar opciones de una pregunta',
        responses={200: FormOptionSerializer(many=True), 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def get(self, request, question_id):
        """Lista las opciones de una pregunta."""
        try:
            question = _questions(request.user).get(pk=question_id)
        except FormQuestion.DoesNotExist:
            return Response({'error': 'Pregunta no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        qs = question.options.order_by('order_index')
        return Response(FormOptionSerializer(qs, many=True).data)

    @extend_schema(
        summary='Agregar opción al banco de una pregunta',
        request=FormOptionSerializer,
        responses={201: FormOptionSerializer, 400: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def post(self, request, question_id):
        """Agrega una opción al banco de la pregunta."""
        try:
            question = _questions(request.user).get(pk=question_id)
        except FormQuestion.DoesNotExist:
            return Response({'error': 'Pregunta no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        serializer = FormOptionSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save(question=question)
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class FormOptionDetailView(APIView):
    """Edición y borrado de opciones."""

    permission_classes = [IsTeacher]

    @extend_schema(
        summary='Actualizar opción',
        request=FormOptionSerializer,
        responses={200: FormOptionSerializer, 400: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def patch(self, request, option_id):
        """Actualiza parcialmente una opción."""
        try:
            option = _options(request.user).get(pk=option_id)
        except FormOption.DoesNotExist:
            return Response({'error': 'Opción no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        serializer = FormOptionSerializer(option, data=request.data, partial=True)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @extend_schema(
        summary='Eliminar opción',
        responses={204: None, 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def delete(self, request, option_id):
        """Elimina una opción."""
        try:
            option = _options(request.user).get(pk=option_id)
        except FormOption.DoesNotExist:
            return Response({'error': 'Opción no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        option.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


class ForumDetailView(APIView):
    """Foro de una actividad."""

    permission_classes = [IsStaffOrStudent]

    @extend_schema(
        summary='Ver foro de una actividad',
        responses={200: ForumSerializer, 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def get(self, request, activity_id):
        """Devuelve el foro con sus publicaciones."""
        try:
            forum = _forums(request.user).prefetch_related('posts__author').get(activity_id=activity_id)
        except Forum.DoesNotExist:
            return Response({'error': 'Foro no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        return Response(ForumSerializer(forum).data)

    @extend_schema(
        summary='Publicar en el foro',
        request=ForumPostSerializer,
        responses={201: ForumPostSerializer, 400: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def post(self, request, activity_id):
        """Publica en el foro."""
        try:
            forum = _forums(request.user).get(activity_id=activity_id)
        except Forum.DoesNotExist:
            return Response({'error': 'Foro no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        data = {**{k: request.data.get(k) for k in request.data}, 'forum': str(forum.id), 'author': str(request.user.id)}
        serializer = ForumPostSerializer(data=data)
        if serializer.is_valid():
            parent = serializer.validated_data.get('parent')
            if parent and parent.forum_id != forum.id:
                return Response({'parent': 'La respuesta debe ser del mismo foro.'}, status=status.HTTP_400_BAD_REQUEST)
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class SubmissionListView(APIView):
    """Entregas de actividades."""

    permission_classes = [IsStaffOrStudent]

    @extend_schema(
        summary='Listar entregas',
        parameters=[
            OpenApiParameter('activity_id', OpenApiTypes.UUID, description='Filtrar por actividad'),
            OpenApiParameter('student_id', OpenApiTypes.UUID, description='Filtrar por estudiante'),
        ],
        responses={200: SubmissionSerializer(many=True)},
        tags=['lms'],
    )
    def get(self, request):
        """Lista entregas. Un estudiante solo ve las suyas."""
        activity_id = request.query_params.get('activity_id')
        student_id  = request.query_params.get('student_id')
        # _submissions ya limita a un estudiante a sus propias entregas
        qs = _submissions(request.user)
        if student_id and request.user.role != 'STUDENT':
            qs = qs.filter(student_id=student_id)
        if activity_id:
            qs = qs.filter(activity_id=activity_id)
        return Response(SubmissionSerializer(qs, many=True).data)

    @extend_schema(
        summary='Crear entrega',
        description='Solo dentro del plazo de la actividad. No se permiten entregas duplicadas. '
                    'Estudiantes no necesitan enviar student: se toma del token.',
        request=SubmissionSerializer,
        responses={201: SubmissionSerializer, 400: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def post(self, request):
        """
        Crea una entrega; a un estudiante se le asigna siempre a su nombre, y la institución se toma
        de la actividad.
        """
        data = request.data.copy()
        # Estudiante: inyectar su propio student_id desde el token (no confiar en el body)
        if request.user.role == 'STUDENT':
            data['student'] = str(request.user.id)
            # La nota y las observaciones son del docente
            for campo in ('score', 'observations', 'graded_by', 'graded_at', 'status'):
                data.pop(campo, None)
        # Auto-inject institution from the activity to avoid requiring it from the client
        activity_id = data.get('activity')
        if activity_id:
            activity_obj = first_or_none(_activities(request.user), activity_id)
            if activity_obj is None:
                return Response({'error': 'Actividad no encontrada'}, status=status.HTTP_404_NOT_FOUND)
            data['institution'] = str(activity_obj.institution_id)
        # Quien figura como «no entregó» aún puede entregar tarde sobre ese mismo registro
        pendiente = None
        if activity_id and request.user.role == 'STUDENT':
            pendiente = _submissions(request.user).filter(
                activity=activity_obj, student_id=request.user.pk, status='MISSING').first()
        serializer = SubmissionSerializer(pendiente, data=data, partial=pendiente is not None)
        if serializer.is_valid():
            check_tenant(request.user, serializer.validated_data, pendiente)
            tardia = {'status': 'LATE', 'submitted_at': timezone.now()} if pendiente else {}
            serializer.save(**tardia)
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class SubmissionDetailView(APIView):
    """Consulta y calificación de una entrega."""

    def get_permissions(self):
        """Calificar exige rol de docente o superior."""
        if self.request.method == 'PATCH':
            return [IsTeacher()]
        return [IsStaffOrStudent()]

    def _get(self, pk):
        """Devuelve la entrega con sus relaciones, o None."""
        try:
            qs = scope(Submission.objects.select_related('student__user', 'activity', 'graded_by'), self.request.user)
            return taught_only(qs, self.request.user, 'activity__course__').get(pk=pk)
        except Submission.DoesNotExist:
            return None

    @extend_schema(summary='Detalle de entrega', responses={200: SubmissionSerializer, 403: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT}, tags=['lms'])
    def get(self, request, pk):
        """Devuelve la entrega; un estudiante solo puede ver la propia."""
        submission = self._get(pk)
        if not submission:
            return Response({'error': 'Entrega no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        # Estudiante solo puede ver sus propias entregas
        if request.user.role == 'STUDENT' and str(submission.student_id) != str(request.user.id):
            return Response({'error': 'No tienes permiso para ver esta entrega.'}, status=status.HTTP_403_FORBIDDEN)
        return Response(SubmissionSerializer(submission).data)

    @extend_schema(
        summary='Calificar entrega',
        description='Solo TEACHER puede calificar. Actualiza score, observations y graded_at.',
        request=SubmissionSerializer,
        responses={200: SubmissionSerializer, 400: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def patch(self, request, pk):
        """Califica la entrega, registrando quién y cuándo, y la marca como calificada."""
        submission = self._get(pk)
        if not submission:
            return Response({'error': 'Entrega no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        data = request.data.copy()
        from django.utils import timezone as tz
        data['graded_by'] = str(request.user.id)
        data['graded_at'] = tz.now().isoformat()
        data['status']    = 'GRADED'
        serializer = SubmissionSerializer(submission, data=data, partial=True)
        if serializer.is_valid():
            check_tenant(request.user, serializer.validated_data, submission)
            serializer.save()
            return Response(serializer.data)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class ForumPostDeleteView(APIView):
    """Soft-delete de un post del foro. El autor o un teacher puede eliminarlo."""
    permission_classes = [IsStaffOrStudent]

    @extend_schema(
        summary='Eliminar post del foro (soft-delete)',
        description='Marca el post como eliminado. El contenido queda en la BD pero no se muestra.',
        responses={204: None, 403: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def delete(self, request, pk):
        """Borrado lógico de una publicación, por su autor o el personal."""
        try:
            post = ForumPost.objects.filter(forum__in=_forums(request.user)).get(pk=pk)
        except ForumPost.DoesNotExist:
            return Response({'error': 'Post no encontrado'}, status=status.HTTP_404_NOT_FOUND)

        is_author  = str(post.author_id) == str(request.user.id)
        is_teacher = request.user.role in ('SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER')
        if not (is_author or is_teacher):
            return Response({'error': 'Solo el autor o un docente pueden eliminar este post.'}, status=status.HTTP_403_FORBIDDEN)

        ForumPost.objects.filter(pk=pk).update(is_deleted=True)
        return Response(status=status.HTTP_204_NO_CONTENT)


class FormResponseCreateView(APIView):
    """Respuestas a formularios."""

    permission_classes = [IsStaffOrStudent]

    @extend_schema(
        summary='Registrar respuesta de formulario',
        description='La opción debe pertenecer a la pregunta. No se permiten respuestas duplicadas por pregunta. '
                    'Estudiantes solo pueden responder en sus propias entregas.',
        request=FormResponseSerializer,
        responses={201: FormResponseSerializer, 400: OpenApiTypes.OBJECT, 403: OpenApiTypes.OBJECT},
        tags=['lms'],
    )
    def post(self, request):
        """Registra una respuesta; un estudiante solo puede responder en sus propias entregas."""
        # Un estudiante solo responde en sus entregas; el personal, en las de su institución
        submission_id = request.data.get('submission')
        if submission_id and first_or_none(_submissions(request.user), submission_id) is None:
            return Response(
                {'error': 'No tienes permiso para responder en esta entrega.'},
                status=status.HTTP_403_FORBIDDEN,
            )
        serializer = FormResponseSerializer(data=request.data)
        if serializer.is_valid():
            submission = serializer.validated_data.get('submission')
            question = serializer.validated_data.get('question')
            if submission and question and question.form.activity_id != submission.activity_id:
                return Response({'question': 'La pregunta no es de esta actividad.'}, status=status.HTTP_400_BAD_REQUEST)
            if submission.status == 'GRADED':
                return Response({'error': 'La entrega ya fue calificada.'}, status=status.HTTP_400_BAD_REQUEST)
            if request.user.role == 'STUDENT' and timezone.now() > submission.activity.closes_at:
                return Response({'error': 'La actividad ya cerró.'}, status=status.HTTP_400_BAD_REQUEST)
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class StudentCourseStatusListView(APIView):
    """Estado de los estudiantes en sus cursos."""

    permission_classes = [IsStaff]

    @extend_schema(
        summary='Estado de estudiantes en cursos',
        parameters=[
            OpenApiParameter('student_id', OpenApiTypes.UUID, description='Filtrar por estudiante'),
            OpenApiParameter('course_id', OpenApiTypes.UUID, description='Filtrar por curso'),
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
            OpenApiParameter('status', OpenApiTypes.STR, description='Filtrar por estado: ACTIVE, AT_RISK, FAILED'),
        ],
        responses={200: StudentCourseStatusSerializer(many=True)},
        tags=['lms'],
    )
    def get(self, request):
        """Consulta estados, filtrando por estudiante, curso, institución o estado."""
        student_id     = request.query_params.get('student_id')
        course_id      = request.query_params.get('course_id')
        institution_id = request.query_params.get('institution_id')
        status_filter  = request.query_params.get('status')

        qs = StudentCourseStatus.objects.select_related(
            'student__user', 'course__subject'
        ).all()
        qs = taught_only(scope(qs, request.user), request.user, 'course__')

        if student_id:
            qs = qs.filter(student_id=student_id)
        if course_id:
            qs = qs.filter(course_id=course_id)
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        if status_filter:
            qs = qs.filter(status=status_filter)

        return Response(StudentCourseStatusSerializer(qs, many=True).data)
