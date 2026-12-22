from rest_framework import serializers
from .models import Institution, StaffMembership
from .models import Institution, StaffMembership, AcademicConfig

class InstitutionSerializer(serializers.ModelSerializer):
    class Meta:
        model  = Institution
        fields = [
            'id', 'name', 'nit', 'logo_url',
            'primary_color', 'secondary_color',
            'grading_min', 'grading_max',
            'period_mode', 'status',
            'created_at', 'updated_at','enable_parents',
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']


class StaffMembershipSerializer(serializers.ModelSerializer):
    user_name  = serializers.CharField(source='user.name', read_only=True)
    user_email = serializers.CharField(source='user.email', read_only=True)

    class Meta:
        model  = StaffMembership
        fields = ['id', 'user', 'user_name', 'user_email', 'institution', 'role', 'is_active', 'created_at']
        read_only_fields = ['id', 'created_at']



class AcademicConfigSerializer(serializers.ModelSerializer):
    class Meta:
        model  = AcademicConfig
        fields = [
            'id', 'institution', 'weeks_per_period',
            'min_graded_activities', 'activity_loss_threshold',
            'at_risk_threshold', 'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']