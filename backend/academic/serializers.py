from rest_framework import serializers
from .models import AcademicPeriod, Grade, Group, Subject, Course


class AcademicPeriodSerializer(serializers.ModelSerializer):
    class Meta:
        model  = AcademicPeriod
        fields = ['id', 'institution', 'year', 'number', 'name', 'start_date', 'end_date', 'is_active', 'created_at']
        read_only_fields = ['id', 'created_at']

    def validate_number(self, value):
        if value not in (1, 2):
            raise serializers.ValidationError('El número de período debe ser 1 o 2.')
        return value

    def validate(self, data):
        start = data.get('start_date')
        end   = data.get('end_date')
        if start and end and start >= end:
            raise serializers.ValidationError(
                {'end_date': 'La fecha de fin debe ser posterior a la de inicio.'}
            )
        return data


class GradeSerializer(serializers.ModelSerializer):
    class Meta:
        model  = Grade
        fields = ['id', 'institution', 'name', 'order_index', 'created_at']
        read_only_fields = ['id', 'created_at']


class GroupSerializer(serializers.ModelSerializer):
    grade_name = serializers.CharField(source='grade.name', read_only=True)

    class Meta:
        model  = Group
        fields = ['id', 'grade', 'grade_name', 'institution', 'name', 'created_at']
        read_only_fields = ['id', 'created_at']


class SubjectSerializer(serializers.ModelSerializer):
    grade_name = serializers.CharField(source='grade.name', read_only=True)
    grade_id   = serializers.UUIDField(write_only=True, required=False, allow_null=True)

    class Meta:
        model  = Subject
        fields = ['id', 'grade', 'grade_name', 'grade_id', 'institution', 'name', 'code', 'description', 'created_at']
        read_only_fields = ['id', 'grade', 'created_at']

    def create(self, validated_data):
        from .models import Grade
        grade_id = validated_data.pop('grade_id', None)
        if grade_id:
            validated_data['grade'] = Grade.objects.get(pk=grade_id)
        return super().create(validated_data)

    def update(self, instance, validated_data):
        from .models import Grade
        grade_id = validated_data.pop('grade_id', None)
        if grade_id:
            validated_data['grade'] = Grade.objects.get(pk=grade_id)
        return super().update(instance, validated_data)


class CourseSerializer(serializers.ModelSerializer):
    subject_name    = serializers.CharField(source='subject.name', read_only=True)
    group_name      = serializers.CharField(source='group.name', read_only=True)
    teacher_name    = serializers.CharField(source='teacher.name', read_only=True, default=None)
    period_name     = serializers.CharField(source='academic_period.name', read_only=True)

    class Meta:
        model  = Course
        fields = [
            'id', 'subject', 'subject_name', 'group', 'group_name',
            'teacher', 'teacher_name', 'institution',
            'academic_period', 'period_name', 'created_at'
        ]
        read_only_fields = ['id', 'created_at']
        extra_kwargs = {'teacher': {'required': False, 'allow_null': True}}
