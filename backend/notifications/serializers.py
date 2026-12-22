from rest_framework import serializers
from .models import NotificationLog


class NotificationLogSerializer(serializers.ModelSerializer):
    recipient_name = serializers.CharField(source='recipient.name', read_only=True)

    class Meta:
        model  = NotificationLog
        fields = [
            'id', 'institution', 'recipient', 'recipient_name',
            'type', 'payload', 'sent_at', 'success', 'error_msg'
        ]
        read_only_fields = ['id', 'sent_at']
