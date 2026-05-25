from rest_framework import serializers
from .models import GradeRecord
from institutions.models import Institution


class GradeRecordSerializer(serializers.ModelSerializer):
    student_name    = serializers.CharField(source='student.user.name', read_only=True)
    course_name     = serializers.CharField(source='course.subject.name', read_only=True)
    period_name     = serializers.CharField(source='academic_period.name', read_only=True)
    created_by_name = serializers.CharField(source='created_by.name', read_only=True)

    class Meta:
        model  = GradeRecord
        fields = [
            'id', 'student', 'student_name',
            'course', 'course_name',
            'academic_period', 'period_name',
            'institution', 'score', 'notes',
            'created_by', 'created_by_name',
            'created_at', 'updated_at',
        ]
        read_only_fields = ['id', 'created_by', 'created_at', 'updated_at']

    def validate_score(self, value):
        if value < 0:
            raise serializers.ValidationError('La nota no puede ser negativa.')
        return value

    def validate(self, data):
        institution = data.get('institution')
        score       = data.get('score')
        student     = data.get('student')
        course      = data.get('course')
        period      = data.get('academic_period')

        # Rango de nota según configuración de la institución
        if score is not None and institution:
            try:
                from institutions.models import AcademicConfig
                config = AcademicConfig.objects.get(institution=institution)
                inst   = Institution.objects.get(pk=institution.pk)
                if score < inst.grading_min:
                    raise serializers.ValidationError(
                        {'score': f'La nota mínima permitida es {inst.grading_min}.'}
                    )
                if score > inst.grading_max:
                    raise serializers.ValidationError(
                        {'score': f'La nota máxima permitida es {inst.grading_max}.'}
                    )
            except Institution.DoesNotExist:
                pass

        # Nota duplicada por estudiante + curso + período (solo en creación)
        if self.instance is None and student and course and period:
            if GradeRecord.objects.filter(
                student=student,
                course=course,
                academic_period=period
            ).exists():
                raise serializers.ValidationError(
                    'Ya existe una nota para este estudiante en este curso y período.'
                )

        # El período debe estar activo
        if period and not period.is_active:
            raise serializers.ValidationError(
                {'academic_period': 'Solo se pueden registrar notas en períodos activos.'}
            )

        return data