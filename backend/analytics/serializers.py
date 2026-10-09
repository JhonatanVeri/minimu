from rest_framework import serializers
from .models import StudentAvg, GroupAvg, TeacherAvg, StudentRanking


class StudentAvgSerializer(serializers.ModelSerializer):
    class Meta:
        model  = StudentAvg
        fields = ['student_id', 'academic_period_id', 'institution_id', 'average', 'total_courses', 'passed_courses']


class GroupAvgSerializer(serializers.ModelSerializer):
    class Meta:
        model  = GroupAvg
        fields = ['group_id', 'academic_period_id', 'institution_id', 'average', 'total_students', 'pass_rate_pct']


class TeacherAvgSerializer(serializers.ModelSerializer):
    class Meta:
        model  = TeacherAvg
        fields = ['teacher_id', 'academic_period_id', 'institution_id', 'average', 'total_courses']


class StudentRankingSerializer(serializers.ModelSerializer):
    class Meta:
        model  = StudentRanking
        fields = ['institution_id', 'academic_period_id', 'student_id', 'student_name', 'average', 'rank']
