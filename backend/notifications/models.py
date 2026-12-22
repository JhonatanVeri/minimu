import uuid
from django.db import models


class NotificationType(models.TextChoices):
    USER_CREATED       = 'USER_CREATED',       'Usuario creado'
    CREDENTIALS_SENT   = 'CREDENTIALS_SENT',   'Credenciales enviadas'
    GRADE_PUBLISHED    = 'GRADE_PUBLISHED',    'Nota publicada'


class NotificationLog(models.Model):
    id          = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    institution = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    recipient   = models.ForeignKey('accounts.User', on_delete=models.CASCADE, db_column='recipient_id')
    type        = models.CharField(max_length=30, choices=NotificationType.choices)
    payload     = models.JSONField(null=True, blank=True)
    sent_at     = models.DateTimeField(auto_now_add=True)
    success     = models.BooleanField(default=True)
    error_msg   = models.TextField(null=True, blank=True)

    class Meta:
        db_table = 'notification_log'
        managed  = False

    def __str__(self):
        return f'{self.type} → {self.recipient}'
