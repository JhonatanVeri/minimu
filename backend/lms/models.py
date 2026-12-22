import uuid
from django.db import models


class ActivityType(models.TextChoices):
    FORM  = 'FORM',  'Formulario'
    PDF   = 'PDF',   'PDF'
    FORUM = 'FORUM', 'Foro'
    TASK  = 'TASK',  'Tarea'


class QuestionType(models.TextChoices):
    MULTIPLE   = 'MULTIPLE',   'Selección múltiple'
    OPEN       = 'OPEN',       'Pregunta abierta'
    TRUE_FALSE = 'TRUE_FALSE', 'Verdadero / Falso'


class SubmissionStatus(models.TextChoices):
    PENDING   = 'PENDING',   'Pendiente'
    SUBMITTED = 'SUBMITTED', 'Entregado'
    LATE      = 'LATE',      'Tarde'
    MISSING   = 'MISSING',   'Faltante'
    GRADED    = 'GRADED',    'Calificado'


class ForumType(models.TextChoices):
    GRADED = 'GRADED', 'Calificado'
    OPEN   = 'OPEN',   'Abierto'


class ResourceType(models.TextChoices):
    PDF        = 'PDF',        'PDF'
    VIDEO_LINK = 'VIDEO_LINK', 'Video'
    IMAGE      = 'IMAGE',      'Imagen'
    OTHER      = 'OTHER',      'Otro'


class CourseWeek(models.Model):
    id             = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    course         = models.ForeignKey('academic.Course', on_delete=models.CASCADE, db_column='course_id')
    institution    = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    week_number    = models.SmallIntegerField()
    title          = models.CharField(max_length=200, null=True, blank=True)
    description    = models.TextField(null=True, blank=True)
    is_enabled     = models.BooleanField(default=False)
    enabled_at     = models.DateTimeField(null=True, blank=True)
    created_at     = models.DateTimeField(auto_now_add=True)
    updated_at     = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'course_week'
        managed  = False
        unique_together = [('course', 'week_number')]

    def __str__(self):
        return f'Semana {self.week_number} - {self.course}'


class Activity(models.Model):
    id             = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    course_week    = models.ForeignKey(CourseWeek, on_delete=models.CASCADE, db_column='course_week_id', null=True, blank=True)
    course         = models.ForeignKey('academic.Course', on_delete=models.CASCADE, db_column='course_id')
    institution    = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    created_by     = models.ForeignKey('accounts.User', on_delete=models.RESTRICT, db_column='created_by')
    title          = models.CharField(max_length=200)
    instructions   = models.TextField(null=True, blank=True)
    type           = models.CharField(max_length=10, choices=ActivityType.choices)
    is_graded      = models.BooleanField(default=True)
    opens_at       = models.DateTimeField()
    closes_at      = models.DateTimeField()
    created_at     = models.DateTimeField(auto_now_add=True)
    updated_at     = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'activity'
        managed  = False

    def __str__(self):
        return self.title


class ActivityResource(models.Model):
    id          = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    activity    = models.ForeignKey(Activity, on_delete=models.CASCADE, db_column='activity_id', related_name='resources')
    type        = models.CharField(max_length=20, choices=ResourceType.choices)
    label       = models.CharField(max_length=200, null=True, blank=True)
    url         = models.TextField()
    created_at  = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'activity_resource'
        managed  = False


class Form(models.Model):
    id             = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    activity       = models.OneToOneField(Activity, on_delete=models.CASCADE, db_column='activity_id')
    time_limit_min = models.SmallIntegerField(null=True, blank=True)
    shuffle_q      = models.BooleanField(default=False)
    shuffle_a      = models.BooleanField(default=False)
    created_at     = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'form'
        managed  = False


class FormQuestion(models.Model):
    id                  = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    form                = models.ForeignKey(Form, on_delete=models.CASCADE, db_column='form_id', related_name='questions')
    order_index         = models.SmallIntegerField(default=0)
    question            = models.TextField()
    type                = models.CharField(max_length=20, choices=QuestionType.choices, default=QuestionType.MULTIPLE)
    points              = models.DecimalField(max_digits=5, decimal_places=2, default=1)
    options_per_student = models.SmallIntegerField(null=True, blank=True)
    created_at          = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'form_question'
        managed  = False
        unique_together = [('form', 'order_index')]


class FormOption(models.Model):
    id          = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    question    = models.ForeignKey(FormQuestion, on_delete=models.CASCADE, db_column='question_id', related_name='options')
    order_index = models.SmallIntegerField(default=0)
    text        = models.TextField()
    is_correct  = models.BooleanField(default=False)

    class Meta:
        db_table = 'form_option'
        managed  = False
        unique_together = [('question', 'order_index')]


class Forum(models.Model):
    id          = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    activity    = models.OneToOneField(Activity, on_delete=models.CASCADE, db_column='activity_id')
    type        = models.CharField(max_length=10, choices=ForumType.choices, default=ForumType.GRADED)
    created_at  = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'forum'
        managed  = False


class ForumPost(models.Model):
    id         = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    forum      = models.ForeignKey(Forum, on_delete=models.CASCADE, db_column='forum_id', related_name='posts')
    author     = models.ForeignKey('accounts.User', on_delete=models.CASCADE, db_column='author_id')
    parent     = models.ForeignKey('self', on_delete=models.CASCADE, null=True, blank=True, db_column='parent_id')
    body       = models.TextField()
    is_deleted = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'forum_post'
        managed  = False


class Submission(models.Model):
    id             = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    activity       = models.ForeignKey(Activity, on_delete=models.CASCADE, db_column='activity_id')
    student        = models.ForeignKey('students.Student', on_delete=models.CASCADE, db_column='student_id')
    institution    = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    status         = models.CharField(max_length=10, choices=SubmissionStatus.choices, default=SubmissionStatus.PENDING)
    submitted_at   = models.DateTimeField(null=True, blank=True)
    body_text      = models.TextField(null=True, blank=True)
    file_url       = models.TextField(null=True, blank=True)
    score          = models.DecimalField(max_digits=6, decimal_places=2, null=True, blank=True)
    graded_by      = models.ForeignKey('accounts.User', on_delete=models.SET_NULL, null=True, blank=True, db_column='graded_by')
    graded_at      = models.DateTimeField(null=True, blank=True)
    observations   = models.TextField(null=True, blank=True)
    auto_score     = models.DecimalField(max_digits=6, decimal_places=2, null=True, blank=True)
    created_at     = models.DateTimeField(auto_now_add=True)
    updated_at     = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'submission'
        managed  = False
        unique_together = [('activity', 'student')]


class FormResponse(models.Model):
    id              = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    submission      = models.ForeignKey(Submission, on_delete=models.CASCADE, db_column='submission_id', related_name='responses')
    question        = models.ForeignKey(FormQuestion, on_delete=models.CASCADE, db_column='question_id')
    selected_option = models.ForeignKey(FormOption, on_delete=models.CASCADE, db_column='selected_option', null=True, blank=True)
    text_answer     = models.TextField(null=True, blank=True)
    is_correct      = models.BooleanField(default=False)
    created_at      = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'form_response'
        managed  = False
        unique_together = [('submission', 'question')]


class CourseStatus(models.TextChoices):
    ACTIVE   = 'ACTIVE',   'Activo'
    AT_RISK  = 'AT_RISK',  'En riesgo'
    FAILED   = 'FAILED',   'Perdido'


class StudentCourseStatus(models.Model):
    id                = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    student           = models.ForeignKey('students.Student', on_delete=models.CASCADE, db_column='student_id')
    course            = models.ForeignKey('academic.Course', on_delete=models.CASCADE, db_column='course_id')
    institution       = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    missing_count     = models.SmallIntegerField(default=0)
    status            = models.CharField(max_length=10, choices=CourseStatus.choices, default=CourseStatus.ACTIVE)
    status_changed_at = models.DateTimeField(null=True, blank=True)
    created_at        = models.DateTimeField(auto_now_add=True)
    updated_at        = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'student_course_status'
        managed  = False
        unique_together = [('student', 'course')]

    def __str__(self):
        return f'{self.student} - {self.course} [{self.status}]'
