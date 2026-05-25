"""
Archivo      : institutions/models.py
Descripción  : Modelos de instituciones educativas — Institution, AcademicConfig
               y StaffMembership. Todos usan managed=False; tablas en schema.sql.
               StaffMembership vincula un User a una Institution con un rol.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : django, accounts.models.User, uuid
"""

import uuid
from django.db import models


class PeriodMode(models.TextChoices):
    ANNUAL   = 'ANNUAL',   'Anual'
    SEMESTER = 'SEMESTER', 'Semestral'


class InstitutionStatus(models.TextChoices):
    ACTIVE    = 'ACTIVE',    'Activa'
    SUSPENDED = 'SUSPENDED', 'Suspendida'


class Institution(models.Model):
    id              = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    name            = models.CharField(max_length=200)
    nit             = models.CharField(max_length=20, unique=True)
    logo_url        = models.TextField(null=True, blank=True)
    primary_color   = models.CharField(max_length=7, null=True, blank=True)
    secondary_color = models.CharField(max_length=7, null=True, blank=True)
    grading_min     = models.DecimalField(max_digits=5, decimal_places=2, default=0)
    grading_max     = models.DecimalField(max_digits=5, decimal_places=2, default=5)
    period_mode     = models.CharField(max_length=10, choices=PeriodMode.choices, default=PeriodMode.SEMESTER)
    status          = models.CharField(max_length=10, choices=InstitutionStatus.choices, default=InstitutionStatus.ACTIVE)
    enable_parents  = models.BooleanField(default=False)
    created_at      = models.DateTimeField(auto_now_add=True)
    updated_at      = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'institution'
        managed  = False

    def __str__(self):
        return f'{self.name} ({self.nit})'


class StaffMembership(models.Model):
    id             = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user           = models.ForeignKey('accounts.User', on_delete=models.CASCADE, db_column='user_id')
    institution    = models.ForeignKey(Institution, on_delete=models.CASCADE, db_column='institution_id')
    role           = models.CharField(max_length=20)
    is_active      = models.BooleanField(default=True)
    created_at     = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'staff_membership'
        managed  = False
        unique_together = [('user', 'institution', 'role')]

    def __str__(self):
        return f'{self.user} → {self.institution} [{self.role}]'
    
class AcademicConfig(models.Model):
    id                      = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    institution             = models.OneToOneField(Institution, on_delete=models.CASCADE, db_column='institution_id')
    weeks_per_period        = models.SmallIntegerField(default=16)
    min_graded_activities   = models.SmallIntegerField(default=3)
    activity_loss_threshold = models.SmallIntegerField(default=3)
    at_risk_threshold       = models.SmallIntegerField(default=2)
    created_at              = models.DateTimeField(auto_now_add=True)
    updated_at              = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'academic_config'
        managed  = False

    def __str__(self):
        return f'Config: {self.institution}'