from rest_framework import serializers
from .models import InstitutionRequest


class InstitutionRequestSerializer(serializers.ModelSerializer):
    class Meta:
        model  = InstitutionRequest
        fields = [
            'id', 'institution_name', 'nit',
            'rector_name', 'rector_email', 'rector_phone',
            'city', 'country', 'logo_url',
            'weeks_per_period', 'min_graded_activities',
            'activity_loss_threshold', 'at_risk_threshold',
            'primary_color', 'secondary_color',
            'grading_min', 'grading_max', 'period_mode',
            'status', 'rejection_reason',
            'reviewed_by', 'reviewed_at',
            'created_at', 'updated_at', 'enable_parents',
        ]
        read_only_fields = [
            'id', 'status', 'rejection_reason',
            'reviewed_by', 'reviewed_at',
            'created_at', 'updated_at',
        ]

    def validate_nit(self, value):
        value = value.strip()
        if not value:
            raise serializers.ValidationError('El NIT no puede estar vacío.')
        return value

    def validate_grading_min(self, value):
        if value < 0:
            raise serializers.ValidationError('La nota mínima no puede ser negativa.')
        return value

    def validate(self, data):
        grading_min = data.get('grading_min', 0)
        grading_max = data.get('grading_max', 5)
        if grading_min >= grading_max:
            raise serializers.ValidationError(
                {'grading_min': 'La nota mínima debe ser menor a la máxima.'}
            )
        return data


class InstitutionRequestReviewSerializer(serializers.Serializer):
    action           = serializers.ChoiceField(choices=['approve', 'reject'])
    rejection_reason = serializers.CharField(required=False, allow_blank=True)

    def validate(self, data):
        if data['action'] == 'reject' and not data.get('rejection_reason'):
            raise serializers.ValidationError(
                {'rejection_reason': 'Debe indicar el motivo del rechazo.'}
            )
        return data
