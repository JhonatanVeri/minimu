from rest_framework import serializers
from .models import CalendarEvent


class CalendarEventSerializer(serializers.ModelSerializer):
    created_by_name = serializers.CharField(source='created_by.name', read_only=True)

    class Meta:
        model  = CalendarEvent
        fields = [
            'id', 'institution', 'created_by', 'created_by_name',
            'title', 'description', 'type', 'audience',
            'audience_grade', 'audience_group', 'audience_role',
            'starts_at', 'ends_at', 'created_at',
        ]
        read_only_fields = ['id', 'created_by', 'created_at']

    def validate(self, data):
        audience = data.get('audience', 'ALL')
        if audience == 'GRADE' and not data.get('audience_grade'):
            raise serializers.ValidationError('audience_grade es requerido para audiencia GRADE')
        if audience == 'GROUP' and not data.get('audience_group'):
            raise serializers.ValidationError('audience_group es requerido para audiencia GROUP')
        if audience == 'ROLE' and not data.get('audience_role'):
            raise serializers.ValidationError('audience_role es requerido para audiencia ROLE')
        return data
