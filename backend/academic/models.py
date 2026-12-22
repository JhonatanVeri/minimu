import uuid
from django.db import models


class AcademicPeriod(models.Model):
    id             = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    institution    = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    year           = models.SmallIntegerField()
    number         = models.SmallIntegerField()
    name           = models.CharField(max_length=100)
    start_date     = models.DateField()
    end_date       = models.DateField()
    is_active      = models.BooleanField(default=False)
    created_at     = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'academic_period'
        managed  = False
        unique_together = [('institution', 'year', 'number')]

    def __str__(self):
        return f'{self.name} ({self.year})'


class Grade(models.Model):
    id          = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    institution = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    name        = models.CharField(max_length=100)
    order_index = models.SmallIntegerField(default=0)
    created_at  = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'grade'
        managed  = False
        unique_together = [('institution', 'name')]

    def __str__(self):
        return self.name


class Group(models.Model):
    id          = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    grade       = models.ForeignKey(Grade, on_delete=models.CASCADE, db_column='grade_id')
    institution = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    name        = models.CharField(max_length=100)
    created_at  = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table  = 'group'
        managed   = False
        unique_together = [('grade', 'name')]

    def __str__(self):
        return f'{self.grade} - {self.name}'


class Subject(models.Model):
    id          = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    grade       = models.ForeignKey(Grade, on_delete=models.CASCADE, db_column='grade_id')
    institution = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    name        = models.CharField(max_length=200)
    created_at  = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'subject'
        managed  = False
        unique_together = [('grade', 'name')]

    def __str__(self):
        return self.name


class Course(models.Model):
    id                 = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    subject            = models.ForeignKey(Subject, on_delete=models.RESTRICT, db_column='subject_id')
    group              = models.ForeignKey(Group, on_delete=models.RESTRICT, db_column='group_id')
    teacher            = models.ForeignKey('accounts.User', on_delete=models.RESTRICT, db_column='teacher_id', null=True, blank=True)
    institution        = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    academic_period    = models.ForeignKey(AcademicPeriod, on_delete=models.RESTRICT, db_column='academic_period_id')
    created_at         = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'course'
        managed  = False
        unique_together = [('subject', 'group', 'academic_period')]

    def __str__(self):
        return f'{self.subject} - {self.group}'
