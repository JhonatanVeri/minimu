import uuid
from django.db import models


class GradeRecord(models.Model):
    id                 = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    student            = models.ForeignKey('students.Student', on_delete=models.CASCADE, db_column='student_id')
    course             = models.ForeignKey('academic.Course', on_delete=models.CASCADE, db_column='course_id')
    academic_period    = models.ForeignKey('academic.AcademicPeriod', on_delete=models.RESTRICT, db_column='academic_period_id')
    institution        = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    score              = models.DecimalField(max_digits=6, decimal_places=2)
    notes              = models.TextField(null=True, blank=True)
    created_by         = models.ForeignKey('accounts.User', on_delete=models.RESTRICT, db_column='created_by')
    created_at         = models.DateTimeField(auto_now_add=True)
    updated_at         = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'grade_record'
        managed  = False
        unique_together = [('student', 'course', 'academic_period')]

    def __str__(self):
        return f'{self.student} - {self.course} - {self.score}'
