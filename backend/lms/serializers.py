import hashlib
from rest_framework import serializers
from django.utils import timezone
from .models import (
    CourseWeek, Activity, ActivityResource,
    Form, FormQuestion, FormOption, QuestionType,
    Forum, ForumPost, Submission, SubmissionStatus, FormResponse,
    StudentCourseStatus,
)


# ── Semanas ───────────────────────────────────────────────────────────────────

class CourseWeekSerializer(serializers.ModelSerializer):
    class Meta:
        model  = CourseWeek
        fields = [
            'id', 'course', 'institution', 'week_number',
            'title', 'description', 'is_enabled', 'enabled_at',
            'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']

    def validate_week_number(self, value):
        if value < 1:
            raise serializers.ValidationError('El número de semana debe ser mayor a 0.')
        return value

    def validate(self, data):
        course      = data.get('course')
        week_number = data.get('week_number')
        if self.instance is None and course and week_number:
            if CourseWeek.objects.filter(course=course, week_number=week_number).exists():
                raise serializers.ValidationError(
                    {'week_number': f'Ya existe la semana {week_number} en este curso.'}
                )
        return data


# ── Actividades ───────────────────────────────────────────────────────────────

class ActivityResourceSerializer(serializers.ModelSerializer):
    class Meta:
        model  = ActivityResource
        fields = ['id', 'type', 'label', 'url', 'created_at']
        read_only_fields = ['id', 'created_at']


class ActivitySerializer(serializers.ModelSerializer):
    resources = ActivityResourceSerializer(many=True, read_only=True)
    week_number = serializers.IntegerField(source='course_week.week_number', read_only=True, default=None)
    course_name = serializers.CharField(source='course.subject.name', read_only=True)

    class Meta:
        model  = Activity
        fields = [
            'id', 'course_week', 'course', 'institution', 'created_by',
            'title', 'instructions', 'type', 'is_graded',
            'opens_at', 'closes_at', 'resources', 'week_number', 'course_name',
            'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at', 'created_by']
        extra_kwargs = {'course_week': {'required': False, 'allow_null': True}}

    def validate(self, data):
        opens_at  = data.get('opens_at')
        closes_at = data.get('closes_at')
        course    = data.get('course')
        week      = data.get('course_week')
        if opens_at and closes_at and closes_at <= opens_at:
            raise serializers.ValidationError(
                {'closes_at': 'La fecha de cierre debe ser posterior a la de apertura.'}
            )
        if week and course and week.course_id != course.id:
            raise serializers.ValidationError(
                {'course_week': 'La semana no pertenece al curso indicado.'}
            )
        return data


# ── Formularios ───────────────────────────────────────────────────────────────

class FormOptionSerializer(serializers.ModelSerializer):
    class Meta:
        model  = FormOption
        fields = ['id', 'order_index', 'text', 'is_correct']
        read_only_fields = ['id']


class FormOptionStudentSerializer(serializers.ModelSerializer):
    """Para estudiantes: oculta is_correct."""
    class Meta:
        model  = FormOption
        fields = ['id', 'order_index', 'text']
        read_only_fields = ['id']


class FormQuestionSerializer(serializers.ModelSerializer):
    """Vista completa (docente/staff): incluye banco completo y respuestas correctas."""
    options = FormOptionSerializer(many=True, read_only=True)

    class Meta:
        model  = FormQuestion
        fields = [
            'id', 'order_index', 'question', 'type',
            'points', 'options_per_student', 'options', 'created_at'
        ]
        read_only_fields = ['id', 'created_at']

    def validate_points(self, value):
        if value <= 0:
            raise serializers.ValidationError('Los puntos deben ser mayores a 0.')
        return value

    def validate_options_per_student(self, value):
        if value is not None and value < 2:
            raise serializers.ValidationError(
                'options_per_student debe ser al menos 2.'
            )
        return value

    def validate(self, data):
        q_type = data.get('type', QuestionType.MULTIPLE)
        ops    = data.get('options_per_student')
        if q_type == QuestionType.OPEN and ops is not None:
            raise serializers.ValidationError(
                {'options_per_student': 'Las preguntas abiertas no usan banco de opciones.'}
            )
        return data


def _student_options(question, student_id: str) -> list:
    """
    Selecciona las opciones que verá este estudiante para una pregunta MULTIPLE.
    - Siempre incluye la(s) opción(es) correcta(s).
    - Completa con incorrectas elegidas deterministamente (seed = md5(student+question)).
    - Si options_per_student es None → devuelve todas en orden aleatorio por estudiante.
    """
    all_opts   = list(question.options.all())
    n          = question.options_per_student or len(all_opts)
    correct    = [o for o in all_opts if o.is_correct]
    incorrect  = [o for o in all_opts if not o.is_correct]

    # Seed determinista: mismo estudiante siempre ve las mismas opciones
    seed = int(hashlib.md5(f"{student_id}{question.id}".encode(), usedforsecurity=False).hexdigest(), 16)

    # Mezclar incorrectas con ese seed
    def seeded_shuffle(lst, s):
        lst = lst[:]
        for i in range(len(lst) - 1, 0, -1):
            s, j = divmod(s, i + 1)
            lst[i], lst[j] = lst[j], lst[i]
        return lst

    shuffled_incorrect = seeded_shuffle(incorrect, seed)
    slots_for_wrong    = max(0, n - len(correct))
    selected           = correct + shuffled_incorrect[:slots_for_wrong]

    # Mezclar el resultado final con otro seed
    if not question.form.shuffle_a:
        return [o for o in all_opts if o in selected]
    return seeded_shuffle(selected, seed >> 8)


class FormQuestionStudentSerializer(serializers.ModelSerializer):
    """
    Vista para estudiantes:
    - is_correct oculto.
    - Opciones filtradas por banco (options_per_student), siempre con la correcta.
    - Requiere context['student_id'].
    """
    options = serializers.SerializerMethodField()

    class Meta:
        model  = FormQuestion
        fields = ['id', 'order_index', 'question', 'type', 'points', 'options']
        read_only_fields = ['id']

    def get_options(self, obj):
        if obj.type == QuestionType.OPEN:
            return []
        student_id = self.context.get('student_id', '')
        opts = _student_options(obj, student_id)
        return FormOptionStudentSerializer(opts, many=True).data


class FormSerializer(serializers.ModelSerializer):
    """Vista docente/staff: banco completo, respuestas correctas visibles."""
    questions = FormQuestionSerializer(many=True, read_only=True)

    class Meta:
        model  = Form
        fields = [
            'id', 'activity', 'time_limit_min',
            'shuffle_q', 'shuffle_a', 'questions', 'created_at'
        ]
        read_only_fields = ['id', 'created_at']

    def validate_time_limit_min(self, value):
        if value is not None and value < 1:
            raise serializers.ValidationError('El tiempo límite debe ser al menos 1 minuto.')
        return value


class FormStudentSerializer(serializers.ModelSerializer):
    """
    Vista estudiante: preguntas en orden (shuffled si shuffle_q=True),
    opciones por banco (sin is_correct).
    """
    questions = serializers.SerializerMethodField()

    class Meta:
        model  = Form
        fields = ['id', 'activity', 'time_limit_min', 'questions']
        read_only_fields = ['id']

    def get_questions(self, obj):
        student_id = self.context.get('student_id', '')
        qs = list(obj.questions.prefetch_related('options').all())
        if obj.shuffle_q:
            seed = int(hashlib.md5(f"{student_id}{obj.id}".encode(), usedforsecurity=False).hexdigest(), 16)
            for i in range(len(qs) - 1, 0, -1):
                seed, j = divmod(seed, i + 1)
                qs[i], qs[j] = qs[j], qs[i]
        return FormQuestionStudentSerializer(
            qs, many=True, context={'student_id': student_id}
        ).data


# ── Foro ──────────────────────────────────────────────────────────────────────

class ForumPostSerializer(serializers.ModelSerializer):
    author_name = serializers.CharField(source='author.name', read_only=True)

    class Meta:
        model  = ForumPost
        fields = [
            'id', 'forum', 'author', 'author_name',
            'parent', 'body', 'is_deleted',
            'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'is_deleted', 'created_at', 'updated_at']

    def validate_body(self, value):
        if not value.strip():
            raise serializers.ValidationError('El contenido del post no puede estar vacío.')
        return value.strip()


class ForumSerializer(serializers.ModelSerializer):
    posts = serializers.SerializerMethodField()

    def get_posts(self, obj):
        qs = obj.posts.filter(is_deleted=False).order_by('-created_at')[:50]
        return ForumPostSerializer(qs, many=True).data

    class Meta:
        model  = Forum
        fields = ['id', 'activity', 'type', 'posts', 'created_at']
        read_only_fields = ['id', 'created_at']


# ── Entregas ──────────────────────────────────────────────────────────────────

class SubmissionSerializer(serializers.ModelSerializer):
    student_name   = serializers.CharField(source='student.user.name', read_only=True)
    activity_title = serializers.CharField(source='activity.title', read_only=True)
    activity_closes_at = serializers.DateTimeField(source='activity.closes_at', read_only=True)
    course_name    = serializers.CharField(source='activity.course.subject.name', read_only=True)

    class Meta:
        model  = Submission
        fields = [
            'id', 'activity', 'activity_title', 'activity_closes_at', 'course_name',
            'student', 'student_name',
            'institution', 'status', 'submitted_at',
            'body_text', 'file_url', 'score',
            'graded_by', 'graded_at', 'observations',
            'auto_score', 'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'auto_score', 'created_at', 'updated_at']

    def validate_file_url(self, value):
        # Se muestra como enlace: nada de `javascript:` ni otros esquemas
        if value and not value.lower().startswith(('http://', 'https://')):
            raise serializers.ValidationError('El enlace debe empezar por http:// o https://.')
        return value

    def validate(self, data):
        activity = data.get('activity')
        student  = data.get('student')
        score    = data.get('score')

        if self.instance is None and activity and student:
            if Submission.objects.filter(activity=activity, student=student).exists():
                raise serializers.ValidationError(
                    'El estudiante ya tiene una entrega para esta actividad.'
                )
        if self.instance is None and activity:
            now = timezone.now()
            if now < activity.opens_at:
                raise serializers.ValidationError(
                    {'activity': 'La actividad aún no está abierta para entregas.'}
                )
            # Entregas tardías se permiten pero quedan marcadas como LATE
            data['_is_late'] = now > activity.closes_at
        if activity is None and self.instance is not None:
            activity = self.instance.activity
        if student is not None and activity is not None and student.group_id != activity.course.group_id:
            raise serializers.ValidationError({'student': 'El estudiante no está en el grupo de esta actividad.'})
        if score is not None and activity is not None:
            escala = activity.course.institution
            minimo, maximo = escala.grading_min, escala.grading_max
            if not minimo <= score <= maximo:
                raise serializers.ValidationError(
                    {'score': f'La calificación debe estar entre {minimo:g} y {maximo:g}.'}
                )
        return data

    def create(self, validated_data):
        is_late = validated_data.pop('_is_late', False)
        validated_data['submitted_at'] = timezone.now()
        validated_data['status'] = SubmissionStatus.LATE if is_late else SubmissionStatus.SUBMITTED
        validated_data.pop('score', None)
        validated_data.pop('graded_by', None)
        validated_data.pop('graded_at', None)
        return super().create(validated_data)


class FormResponseSerializer(serializers.ModelSerializer):
    question_type = serializers.CharField(source='question.type', read_only=True)

    class Meta:
        model  = FormResponse
        fields = [
            'id', 'submission', 'question', 'question_type',
            'selected_option', 'text_answer', 'is_correct', 'created_at'
        ]
        read_only_fields = ['id', 'is_correct', 'created_at', 'question_type']

    def validate(self, data):
        question   = data.get('question')
        option     = data.get('selected_option')
        text       = data.get('text_answer', '').strip() if data.get('text_answer') else ''
        submission = data.get('submission')

        if not question:
            return data

        q_type = question.type

        # Validación por tipo
        if q_type == QuestionType.OPEN:
            if not text:
                raise serializers.ValidationError(
                    {'text_answer': 'Las preguntas abiertas requieren una respuesta de texto.'}
                )
            if option:
                raise serializers.ValidationError(
                    {'selected_option': 'Las preguntas abiertas no usan selected_option.'}
                )
        else:
            if not option:
                raise serializers.ValidationError(
                    {'selected_option': 'Este tipo de pregunta requiere selected_option.'}
                )
            if option.question_id != question.id:
                raise serializers.ValidationError(
                    {'selected_option': 'La opción no corresponde a la pregunta indicada.'}
                )

        # Respuesta duplicada
        if self.instance is None and submission and question:
            if FormResponse.objects.filter(submission=submission, question=question).exists():
                raise serializers.ValidationError(
                    'Ya existe una respuesta para esta pregunta en esta entrega.'
                )
        return data

    def create(self, validated_data):
        question = validated_data.get('question')
        option   = validated_data.get('selected_option')

        # Auto-calificación para MULTIPLE y TRUE_FALSE
        if question and question.type != QuestionType.OPEN and option:
            validated_data['is_correct'] = option.is_correct
        else:
            validated_data['is_correct'] = False  # Abierta: requiere calificación manual

        return super().create(validated_data)


# ── Estado del curso ──────────────────────────────────────────────────────────

class StudentCourseStatusSerializer(serializers.ModelSerializer):
    student_name = serializers.CharField(source='student.user.name', read_only=True)
    course_name  = serializers.CharField(source='course.subject.name', read_only=True)

    class Meta:
        model  = StudentCourseStatus
        fields = [
            'id', 'student', 'student_name',
            'course', 'course_name',
            'institution', 'missing_count',
            'status', 'status_changed_at',
            'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']
