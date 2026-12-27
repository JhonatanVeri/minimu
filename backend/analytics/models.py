from django.db import models


class StudentAvg(models.Model):
    student_id        = models.UUIDField(primary_key=True)
    academic_period_id = models.UUIDField()
    institution_id    = models.UUIDField()
    average           = models.DecimalField(max_digits=5, decimal_places=2)
    total_courses     = models.IntegerField()
    passed_courses    = models.IntegerField()

    class Meta:
        managed = False
        db_table = 'v_student_avg'

    def __str__(self):
        return f'Student {self.student_id} avg: {self.average}'


class GroupAvg(models.Model):
    group_id          = models.UUIDField(primary_key=True)
    academic_period_id = models.UUIDField()
    institution_id    = models.UUIDField()
    average           = models.DecimalField(max_digits=5, decimal_places=2)
    total_students    = models.IntegerField()
    pass_rate_pct     = models.DecimalField(max_digits=5, decimal_places=1, null=True)

    class Meta:
        managed = False
        db_table = 'v_group_avg'


class TeacherAvg(models.Model):
    teacher_id        = models.UUIDField(primary_key=True)
    academic_period_id = models.UUIDField()
    institution_id    = models.UUIDField()
    average           = models.DecimalField(max_digits=5, decimal_places=2)
    total_courses     = models.IntegerField()

    class Meta:
        managed = False
        db_table = 'v_teacher_avg'


class StudentRanking(models.Model):
    institution_id    = models.UUIDField()
    academic_period_id = models.UUIDField()
    student_id        = models.UUIDField(primary_key=True)
    student_name      = models.CharField(max_length=200)
    average           = models.DecimalField(max_digits=5, decimal_places=2)
    rank              = models.IntegerField()

    class Meta:
        managed = False
        db_table = 'v_student_ranking'
