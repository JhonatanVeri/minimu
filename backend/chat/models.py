import uuid
from django.db import models


class MessageContext(models.TextChoices):
    DIRECT  = 'direct',  'Directo'
    CHANNEL = 'channel', 'Canal'


class MessageAction(models.TextChoices):
    EDIT   = 'edit',   'Edición'
    DELETE = 'delete', 'Eliminación'


class Conversation(models.Model):
    id              = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    institution     = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    user_a          = models.ForeignKey('accounts.User', on_delete=models.CASCADE, db_column='user_a', related_name='conversations_as_a')
    user_b          = models.ForeignKey('accounts.User', on_delete=models.CASCADE, db_column='user_b', related_name='conversations_as_b')
    created_at      = models.DateTimeField(auto_now_add=True)
    last_message_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = 'conversation'
        managed  = False
        unique_together = [('institution', 'user_a', 'user_b')]

    def __str__(self):
        return f'{self.user_a} ↔ {self.user_b}'


class DirectMessage(models.Model):
    id              = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    conversation    = models.ForeignKey(Conversation, on_delete=models.CASCADE, db_column='conversation_id', related_name='messages')
    sender          = models.ForeignKey('accounts.User', on_delete=models.CASCADE, db_column='sender_id')
    body            = models.TextField()
    is_deleted      = models.BooleanField(default=False)
    deleted_at      = models.DateTimeField(null=True, blank=True)
    deleted_by      = models.ForeignKey('accounts.User', on_delete=models.SET_NULL, null=True, blank=True, db_column='deleted_by', related_name='deleted_direct_messages')
    edited_by       = models.ForeignKey('accounts.User', on_delete=models.SET_NULL, null=True, blank=True, db_column='edited_by', related_name='edited_direct_messages')
    edited_at       = models.DateTimeField(null=True, blank=True)
    original_body   = models.TextField(null=True, blank=True)
    sent_at         = models.DateTimeField(auto_now_add=True)
    expires_at      = models.DateTimeField()

    class Meta:
        db_table = 'direct_message'
        managed  = False

    def __str__(self):
        return f'{self.sender} → {self.conversation}'


class MessageReadDirect(models.Model):
    pk        = models.CompositePrimaryKey('message_id', 'user_id')
    message = models.ForeignKey(DirectMessage, on_delete=models.CASCADE, db_column='message_id')
    user    = models.ForeignKey('accounts.User', on_delete=models.CASCADE, db_column='user_id')
    read_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'message_read_direct'
        managed  = False
        unique_together = [('message', 'user')]


class Channel(models.Model):
    id          = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    course      = models.OneToOneField('academic.Course', on_delete=models.CASCADE, db_column='course_id')
    institution = models.ForeignKey('institutions.Institution', on_delete=models.CASCADE, db_column='institution_id')
    created_by  = models.ForeignKey('accounts.User', on_delete=models.RESTRICT, db_column='created_by')
    name        = models.CharField(max_length=200)
    is_active   = models.BooleanField(default=True)
    created_at  = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'channel'
        managed  = False

    def __str__(self):
        return self.name


class ChannelMember(models.Model):
    pk        = models.CompositePrimaryKey('channel_id', 'user_id')
    channel   = models.ForeignKey(Channel, on_delete=models.CASCADE, db_column='channel_id', related_name='members')
    user      = models.ForeignKey('accounts.User', on_delete=models.CASCADE, db_column='user_id')
    joined_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'channel_member'
        managed  = False
        unique_together = [('channel', 'user')]


class ChannelMessage(models.Model):
    id            = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    channel       = models.ForeignKey(Channel, on_delete=models.CASCADE, db_column='channel_id', related_name='messages')
    sender        = models.ForeignKey('accounts.User', on_delete=models.CASCADE, db_column='sender_id')
    body          = models.TextField()
    is_deleted    = models.BooleanField(default=False)
    deleted_at    = models.DateTimeField(null=True, blank=True)
    deleted_by    = models.ForeignKey('accounts.User', on_delete=models.SET_NULL, null=True, blank=True, db_column='deleted_by', related_name='deleted_channel_messages')
    edited_by     = models.ForeignKey('accounts.User', on_delete=models.SET_NULL, null=True, blank=True, db_column='edited_by', related_name='edited_channel_messages')
    edited_at     = models.DateTimeField(null=True, blank=True)
    original_body = models.TextField(null=True, blank=True)
    sent_at       = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'channel_message'
        managed  = False

    def __str__(self):
        return f'{self.sender} → {self.channel}'


class MessageReadChannel(models.Model):
    pk        = models.CompositePrimaryKey('message_id', 'user_id')
    message = models.ForeignKey(ChannelMessage, on_delete=models.CASCADE, db_column='message_id')
    user    = models.ForeignKey('accounts.User', on_delete=models.CASCADE, db_column='user_id')
    read_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'message_read_channel'
        managed  = False
        unique_together = [('message', 'user')]


class MessageEditHistory(models.Model):
    id          = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    message_id  = models.UUIDField()
    context     = models.CharField(max_length=10, choices=MessageContext.choices)
    action      = models.CharField(max_length=10, choices=MessageAction.choices)
    acted_by    = models.ForeignKey('accounts.User', on_delete=models.RESTRICT, db_column='acted_by')
    body_before = models.TextField()
    body_after  = models.TextField(null=True, blank=True)
    version     = models.IntegerField(default=1)
    created_at  = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'message_edit_history'
        managed  = False
