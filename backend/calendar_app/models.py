import uuid
from django.db import models


class CalendarEventType(models.TextChoices):
    INSTITUTIONAL = 'INSTITUTIONAL', 'Institucional'
    GRADE_DEADLINE = 'GRADE_DEADLINE', 'Fecha límite'
    PROGRAM = 'PROGRAM', 'Programa'


class CalendarAudience(models.TextChoices):
    ALL = 'ALL', 'Todos'
    GRADE = 'GRADE', 'Grado'
    GROUP = 'GROUP', 'Grupo'
    ROLE = 'ROLE', 'Rol'


class CalendarEvent(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    institution = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    created_by = models.ForeignKey('accounts.User', on_delete=models.SET_NULL,
                                   null=True, blank=True, db_column='created_by')
    title = models.CharField(max_length=200)
    description = models.TextField(null=True, blank=True)  # noqa: DJ01
    type = models.CharField(max_length=20, choices=CalendarEventType.choices)
    audience = models.CharField(max_length=10, choices=CalendarAudience.choices, default=CalendarAudience.ALL)
    audience_grade = models.ForeignKey('academic.Grade', on_delete=models.CASCADE,
                                       null=True, blank=True, db_column='audience_grade_id')
    audience_group = models.ForeignKey('academic.Group', on_delete=models.CASCADE,
                                       null=True, blank=True, db_column='audience_group_id')
    audience_role = models.CharField(max_length=20, null=True, blank=True)  # noqa: DJ01
    starts_at = models.DateTimeField()
    ends_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'calendar_event'
        managed = False

    def __str__(self):
        return f'{self.title} ({self.type})'
