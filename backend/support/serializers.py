from rest_framework import serializers
from .models import SupportTicket, SupportMessage


class SupportMessageSerializer(serializers.ModelSerializer):
    class Meta:
        model  = SupportMessage
        fields = ['id', 'ticket', 'sender_name', 'is_staff', 'body', 'sent_at']
        read_only_fields = ['id', 'sent_at', 'is_staff', 'sender_name']


class SupportTicketSerializer(serializers.ModelSerializer):
    messages      = SupportMessageSerializer(many=True, read_only=True)
    message_count = serializers.SerializerMethodField()

    class Meta:
        model  = SupportTicket
        fields = [
            'id', 'name', 'email', 'subject', 'status',
            'created_at', 'updated_at', 'messages', 'message_count',
        ]
        read_only_fields = ['id', 'created_at', 'updated_at', 'messages', 'message_count']

    def get_message_count(self, obj):
        return obj.messages.count()


class SupportTicketListSerializer(serializers.ModelSerializer):
    message_count   = serializers.SerializerMethodField()
    last_message_at = serializers.SerializerMethodField()

    class Meta:
        model  = SupportTicket
        fields = ['id', 'name', 'email', 'subject', 'status', 'created_at', 'message_count', 'last_message_at']

    def get_message_count(self, obj):
        return obj.n_messages if hasattr(obj, 'n_messages') else obj.messages.count()

    def get_last_message_at(self, obj):
        if hasattr(obj, 'last_at'):
            return obj.last_at.isoformat() if obj.last_at else None
        last = obj.messages.last()
        return last.sent_at.isoformat() if last else None
