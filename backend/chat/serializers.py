from rest_framework import serializers
from .models import Conversation, DirectMessage, Channel, ChannelMessage


class DirectMessageSerializer(serializers.ModelSerializer):
    sender_name = serializers.CharField(source='sender.name', read_only=True)

    class Meta:
        model  = DirectMessage
        fields = ['id', 'conversation', 'sender', 'sender_name', 'body', 'is_deleted', 'edited_at', 'sent_at', 'expires_at']
        read_only_fields = ['id', 'is_deleted', 'edited_at', 'sent_at', 'expires_at']


class ConversationSerializer(serializers.ModelSerializer):
    user_a_name       = serializers.CharField(source='user_a.name', read_only=True)
    user_b_name       = serializers.CharField(source='user_b.name', read_only=True)
    last_message_body = serializers.SerializerMethodField()

    class Meta:
        model  = Conversation
        fields = [
            'id', 'institution', 'user_a', 'user_a_name',
            'user_b', 'user_b_name', 'created_at',
            'last_message_at', 'last_message_body',
        ]
        read_only_fields = ['id', 'created_at', 'last_message_at']

    def get_last_message_body(self, obj):
        if hasattr(obj, 'last_body'):
            return obj.last_body
        msg = obj.messages.filter(is_deleted=False).order_by('-sent_at').first()
        return msg.body if msg else None


class ChannelMessageSerializer(serializers.ModelSerializer):
    sender_name = serializers.CharField(source='sender.name', read_only=True)

    class Meta:
        model  = ChannelMessage
        fields = ['id', 'channel', 'sender', 'sender_name', 'body', 'is_deleted', 'edited_at', 'sent_at']
        read_only_fields = ['id', 'is_deleted', 'edited_at', 'sent_at']


class ChannelSerializer(serializers.ModelSerializer):
    class Meta:
        model  = Channel
        fields = ['id', 'course', 'institution', 'created_by', 'name', 'is_active', 'created_at']
        read_only_fields = ['id', 'created_by', 'created_at']
