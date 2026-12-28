import uuid
from django.db import models


class Parent(models.Model):
    user       = models.OneToOneField('accounts.User', on_delete=models.CASCADE, primary_key=True, db_column='user_id')
    phone      = models.CharField(max_length=20, null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'parent'
        managed  = False

    def __str__(self):
        return f'Parent: {self.user.name}'


class Student(models.Model):
    user            = models.OneToOneField('accounts.User', on_delete=models.CASCADE, primary_key=True, db_column='user_id')
    parent          = models.ForeignKey(Parent, on_delete=models.RESTRICT, db_column='parent_id', null=True, blank=True)
    group           = models.ForeignKey('academic.Group', on_delete=models.RESTRICT, db_column='group_id')
    grade           = models.ForeignKey('academic.Grade', on_delete=models.RESTRICT, db_column='grade_id')
    institution     = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    document_number = models.CharField(max_length=30)
    enrolled_at     = models.DateField(auto_now_add=True)
    created_at      = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'student'
        managed  = False
        unique_together = [('institution', 'document_number')]

    def __str__(self):
        return f'Student: {self.user.name}'


class ImportStatus(models.TextChoices):
    PENDING = 'PENDING', 'Pendiente'
    SUCCESS = 'SUCCESS', 'Exitoso'
    FAILED  = 'FAILED',  'Fallido'


class StudentImport(models.Model):
    id             = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    institution    = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    uploaded_by    = models.ForeignKey('accounts.User', on_delete=models.RESTRICT, db_column='uploaded_by')
    file_name      = models.CharField(max_length=255)
    total_rows     = models.IntegerField(null=True, blank=True)
    status         = models.CharField(max_length=10, choices=ImportStatus.choices, default=ImportStatus.PENDING)
    error_detail   = models.JSONField(null=True, blank=True)
    created_at     = models.DateTimeField(auto_now_add=True)
    processed_at   = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = 'student_import'
        managed  = False

    def __str__(self):
        return f'{self.file_name} [{self.status}]'
