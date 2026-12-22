import uuid
from django.db import models


class TicketStatus(models.TextChoices):
    OPEN        = 'OPEN',        'Abierto'
    IN_PROGRESS = 'IN_PROGRESS', 'En progreso'
    CLOSED      = 'CLOSED',      'Cerrado'


class SupportTicket(models.Model):
    id         = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user       = models.ForeignKey(
        'accounts.User', null=True, blank=True,
        on_delete=models.SET_NULL, db_column='user_id',
        related_name='support_tickets',
    )
    name       = models.CharField(max_length=120)
    email      = models.EmailField()
    subject    = models.CharField(max_length=200)
    status     = models.CharField(max_length=20, choices=TicketStatus.choices, default=TicketStatus.OPEN)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'support_ticket'
        ordering = ['-created_at']

    def __str__(self):
        return f'[{self.status}] {self.subject} — {self.email}'


class SupportMessage(models.Model):
    id          = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    ticket      = models.ForeignKey(SupportTicket, on_delete=models.CASCADE, related_name='messages')
    sender_name = models.CharField(max_length=120)
    is_staff    = models.BooleanField(default=False)
    body        = models.TextField()
    sent_at     = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'support_message'
        ordering = ['sent_at']

    def __str__(self):
        who = 'Soporte' if self.is_staff else self.sender_name
        return f'{who}: {self.body[:40]}'
