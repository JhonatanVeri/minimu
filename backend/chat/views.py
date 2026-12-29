"""
Archivo      : chat/views.py
Descripción  : Vistas REST para mensajería institucional interna.
               Gestiona conversaciones (1-a-1) y mensajes entre usuarios de la misma
               institución. Filtra por el par remitente/destinatario con Q objects.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, config.permissions, chat.models
"""

from django.utils import timezone
from django.db import transaction
from django.db.models import Q
from rest_framework.views import APIView
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework import status
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes

from .models import (
    Conversation, DirectMessage, Channel, ChannelMessage,
    MessageReadDirect, MessageReadChannel, MessageEditHistory, ChannelMember,
)
from .serializers import (
    ConversationSerializer, DirectMessageSerializer,
    ChannelSerializer, ChannelMessageSerializer,
)
from academic.models import Course
from config.permissions import IsTeacher
from institutions.models import StaffMembership
from config.tenancy import check_tenant
from .contacts import can_message, contacts_for


def _conversation_of(user, conversation_id):
    """Devuelve la conversación solo si el usuario participa en ella; si no, None."""
    return Conversation.objects.filter(
        Q(user_a=user) | Q(user_b=user), pk=conversation_id
    ).first()


def _is_channel_member(user, channel_id):
    """Indica si el usuario es miembro del canal."""
    return ChannelMember.objects.filter(channel_id=channel_id, user=user).exists()


def _can_moderate(user, institution_id):
    """El personal solo modera mensajes de su propia institución; el superadministrador, de todas."""
    if user.role == 'SUPERADMIN':
        return True
    return user.role in ('RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER') and StaffMembership.objects.filter(
        user=user, institution_id=institution_id, is_active=True
    ).exists()


def _not_found(what):
    """Respuesta 404; se usa también sin permiso, para no revelar que el recurso existe."""
    return Response({'error': f'{what} no encontrado'}, status=status.HTTP_404_NOT_FOUND)


# ── Conversaciones ────────────────────────────────────────────────────────────

class ContactListView(APIView):
    """Con quién puede conversar el usuario."""

    permission_classes = [IsAuthenticated]

    @extend_schema(summary='Contactos disponibles para chatear', tags=['chat'])
    def get(self, request):
        """Lista los contactos permitidos según el rol."""
        return Response(contacts_for(request.user))


class ConversationListView(APIView):
    """Conversaciones uno a uno."""

    permission_classes = [IsAuthenticated]

    @extend_schema(
        summary='Listar conversaciones del usuario',
        responses={200: ConversationSerializer(many=True)},
        tags=['chat'],
    )
    def get(self, request):
        """Lista las conversaciones del usuario autenticado, de la más reciente a la más antigua."""
        qs = Conversation.objects.filter(
            Q(user_a=request.user) | Q(user_b=request.user)
        ).select_related('user_a', 'user_b').order_by('-last_message_at')
        return Response(ConversationSerializer(qs, many=True).data)

    @extend_schema(
        summary='Crear conversación 1:1',
        description='Se ordena user_a < user_b automáticamente para evitar duplicados.',
        request=ConversationSerializer,
        responses={201: ConversationSerializer, 400: OpenApiTypes.OBJECT},
        tags=['chat'],
    )
    def post(self, request):
        """Crea una conversación o devuelve la existente; ordena los dos participantes para no duplicarla."""
        user_a_id      = request.data.get('user_a')
        user_b_id      = request.data.get('user_b')
        institution_id = request.data.get('institution')

        if str(request.user.id) not in (str(user_a_id), str(user_b_id)):
            return Response(
                {'error': 'Solo puedes crear conversaciones en las que participes.'},
                status=status.HTTP_403_FORBIDDEN,
            )
        if user_a_id and user_b_id:
            a, b = sorted([str(user_a_id), str(user_b_id)])
            # Return existing conversation instead of failing with 400
            existing = Conversation.objects.filter(
                user_a_id=a, user_b_id=b, institution_id=institution_id
            ).first()
            if existing:
                return Response(ConversationSerializer(existing).data, status=status.HTTP_200_OK)
            other = user_b_id if str(user_a_id) == str(request.user.id) else user_a_id
            if not can_message(request.user, other, institution_id):
                return Response(
                    {'error': 'No puedes iniciar una conversación con esa persona.'},
                    status=status.HTTP_403_FORBIDDEN,
                )
            data = {**request.data, 'user_a': a, 'user_b': b}
        else:
            data = request.data
        serializer = ConversationSerializer(data=data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


# ── Mensajes directos ─────────────────────────────────────────────────────────

class DirectMessageListView(APIView):
    """Mensajes de una conversación."""

    permission_classes = [IsAuthenticated]

    @extend_schema(
        summary='Listar mensajes de una conversación',
        description='No muestra mensajes eliminados (is_deleted=True).',
        responses={200: DirectMessageSerializer(many=True)},
        tags=['chat'],
    )
    def get(self, request, conversation_id):
        """
        Lista los mensajes no eliminados de la conversación, en orden de envío. Solo para participantes.
        """
        if not _conversation_of(request.user, conversation_id):
            return _not_found('Conversación')
        qs = DirectMessage.objects.filter(
            conversation_id=conversation_id, is_deleted=False
        ).select_related('sender').order_by('sent_at')
        return Response(DirectMessageSerializer(qs, many=True).data)

    @extend_schema(
        summary='Enviar mensaje directo',
        request=DirectMessageSerializer,
        responses={201: DirectMessageSerializer, 400: OpenApiTypes.OBJECT},
        tags=['chat'],
    )
    def post(self, request, conversation_id):
        """Envía un mensaje como el usuario autenticado y actualiza la fecha de la conversación."""
        if not _conversation_of(request.user, conversation_id):
            return _not_found('Conversación')
        data = {**request.data, 'conversation': str(conversation_id), 'sender': str(request.user.id)}
        serializer = DirectMessageSerializer(data=data)
        if serializer.is_valid():
            serializer.save()
            # Keep last_message_at up-to-date so the conversation list stays sorted
            Conversation.objects.filter(pk=conversation_id).update(
                last_message_at=timezone.now()
            )
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class DirectMessageDetailView(APIView):
    """Edición y borrado de un mensaje directo."""

    permission_classes = [IsAuthenticated]

    def _get(self, pk):
        """Devuelve el mensaje no eliminado o None."""
        try:
            return DirectMessage.objects.get(pk=pk, is_deleted=False)
        except DirectMessage.DoesNotExist:
            return None

    @extend_schema(
        summary='Editar mensaje directo',
        request={'application/json': {'type': 'object', 'properties': {'body': {'type': 'string'}}}},
        responses={200: DirectMessageSerializer, 403: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['chat'],
    )
    @transaction.atomic
    def patch(self, request, pk):
        """Edita el mensaje; solo su autor puede hacerlo."""
        msg = self._get(pk)
        if not msg:
            return Response({'error': 'Mensaje no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        if str(msg.sender_id) != str(request.user.id):
            return Response({'error': 'Solo el autor puede editar su mensaje.'}, status=status.HTTP_403_FORBIDDEN)
        new_body = request.data.get('body', '').strip()
        if not new_body:
            return Response({'error': 'El cuerpo no puede estar vacío.'}, status=status.HTTP_400_BAD_REQUEST)

        MessageEditHistory.objects.create(
            message_id=msg.id, context='direct', action='edit',
            acted_by=request.user, body_before=msg.body,
        )
        DirectMessage.objects.filter(pk=pk).update(
            original_body=msg.original_body or msg.body,
            body=new_body,
            edited_by=request.user,
            edited_at=timezone.now(),
        )
        msg.refresh_from_db()
        return Response(DirectMessageSerializer(msg).data)

    @extend_schema(
        summary='Eliminar mensaje directo (soft-delete)',
        responses={204: None, 403: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['chat'],
    )
    @transaction.atomic
    def delete(self, request, pk):
        """Borrado lógico por el autor o el personal de su institución, dejando copia en el historial."""
        msg = self._get(pk)
        if not msg:
            return Response({'error': 'Mensaje no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        is_author  = str(msg.sender_id) == str(request.user.id)
        if not (is_author or _can_moderate(request.user, msg.conversation.institution_id)):
            return Response({'error': 'Sin permiso para eliminar este mensaje.'}, status=status.HTTP_403_FORBIDDEN)

        MessageEditHistory.objects.create(
            message_id=msg.id, context='direct', action='delete',
            acted_by=request.user, body_before=msg.body,
        )
        DirectMessage.objects.filter(pk=pk).update(
            is_deleted=True, deleted_at=timezone.now(), deleted_by=request.user,
        )
        return Response(status=status.HTTP_204_NO_CONTENT)


class DirectMessageReadView(APIView):
    """Marca un mensaje directo como leído por el usuario autenticado."""
    permission_classes = [IsAuthenticated]

    @extend_schema(
        summary='Marcar mensaje directo como leído',
        responses={201: OpenApiTypes.OBJECT, 200: OpenApiTypes.OBJECT},
        tags=['chat'],
    )
    def post(self, request, pk):
        """Marca el mensaje como leído por el usuario autenticado."""
        try:
            msg = DirectMessage.objects.get(pk=pk, is_deleted=False)
        except DirectMessage.DoesNotExist:
            return Response({'error': 'Mensaje no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        if not _conversation_of(request.user, msg.conversation_id):
            return _not_found('Mensaje')
        _, created = MessageReadDirect.objects.get_or_create(message=msg, user=request.user)
        return Response({'read': True}, status=status.HTTP_201_CREATED if created else status.HTTP_200_OK)


# ── Canales ───────────────────────────────────────────────────────────────────

class ChannelListView(APIView):
    """Canales de curso."""

    def get_permissions(self):
        """Crear un canal exige rol de docente o superior."""
        if self.request.method == 'POST':
            return [IsTeacher()]
        return [IsAuthenticated()]

    @extend_schema(
        summary='Listar canales del usuario',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
        ],
        responses={200: ChannelSerializer(many=True)},
        tags=['chat'],
    )
    def get(self, request):
        """Lista los canales de los que el usuario es miembro."""
        institution_id = request.query_params.get('institution_id')
        qs = Channel.objects.filter(members__user=request.user)
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        return Response(ChannelSerializer(qs, many=True).data)

    @extend_schema(
        summary='Crear canal',
        request=ChannelSerializer,
        responses={201: ChannelSerializer, 400: OpenApiTypes.OBJECT},
        tags=['chat'],
    )
    def post(self, request):
        """Crea un canal a nombre del usuario autenticado."""
        serializer = ChannelSerializer(data=request.data)
        if serializer.is_valid():
            check_tenant(request.user, serializer.validated_data)
            course = serializer.validated_data.get('course')
            if not Course.objects.filter(pk=getattr(course, 'pk', None), teacher_id=request.user.pk).exists():
                return Response(
                    {'error': 'Solo el docente del curso puede crear su canal.'},
                    status=status.HTTP_403_FORBIDDEN,
                )
            serializer.save(created_by=request.user)
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


# ── Mensajes de canal ─────────────────────────────────────────────────────────

class ChannelMessageListView(APIView):
    """Mensajes de un canal."""

    permission_classes = [IsAuthenticated]

    @extend_schema(
        summary='Listar mensajes de un canal',
        description='No muestra mensajes eliminados.',
        responses={200: ChannelMessageSerializer(many=True)},
        tags=['chat'],
    )
    def get(self, request, channel_id):
        """Lista los mensajes no eliminados del canal."""
        if not _is_channel_member(request.user, channel_id):
            return _not_found('Canal')
        qs = ChannelMessage.objects.filter(
            channel_id=channel_id, is_deleted=False
        ).select_related('sender').order_by('sent_at')
        return Response(ChannelMessageSerializer(qs, many=True).data)

    @extend_schema(
        summary='Enviar mensaje al canal',
        request=ChannelMessageSerializer,
        responses={201: ChannelMessageSerializer, 400: OpenApiTypes.OBJECT},
        tags=['chat'],
    )
    def post(self, request, channel_id):
        """Publica un mensaje en el canal como el usuario autenticado."""
        if not _is_channel_member(request.user, channel_id):
            return _not_found('Canal')
        data = {**request.data, 'channel': str(channel_id), 'sender': str(request.user.id)}
        serializer = ChannelMessageSerializer(data=data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class ChannelMessageDetailView(APIView):
    """Edición y borrado de un mensaje de canal."""

    permission_classes = [IsAuthenticated]

    def _get(self, pk):
        """Devuelve el mensaje no eliminado o None."""
        try:
            return ChannelMessage.objects.get(pk=pk, is_deleted=False)
        except ChannelMessage.DoesNotExist:
            return None

    @extend_schema(
        summary='Editar mensaje de canal',
        request={'application/json': {'type': 'object', 'properties': {'body': {'type': 'string'}}}},
        responses={200: ChannelMessageSerializer, 403: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['chat'],
    )
    @transaction.atomic
    def patch(self, request, pk):
        """Edita el mensaje; solo su autor puede hacerlo."""
        msg = self._get(pk)
        if not msg:
            return Response({'error': 'Mensaje no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        if str(msg.sender_id) != str(request.user.id):
            return Response({'error': 'Solo el autor puede editar su mensaje.'}, status=status.HTTP_403_FORBIDDEN)
        new_body = request.data.get('body', '').strip()
        if not new_body:
            return Response({'error': 'El cuerpo no puede estar vacío.'}, status=status.HTTP_400_BAD_REQUEST)

        MessageEditHistory.objects.create(
            message_id=msg.id, context='channel', action='edit',
            acted_by=request.user, body_before=msg.body,
        )
        ChannelMessage.objects.filter(pk=pk).update(
            original_body=msg.original_body or msg.body,
            body=new_body,
            edited_by=request.user,
            edited_at=timezone.now(),
        )
        msg.refresh_from_db()
        return Response(ChannelMessageSerializer(msg).data)

    @extend_schema(
        summary='Eliminar mensaje de canal (soft-delete)',
        responses={204: None, 403: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['chat'],
    )
    @transaction.atomic
    def delete(self, request, pk):
        """Borrado lógico por el autor o el personal de su institución, dejando copia en el historial."""
        msg = self._get(pk)
        if not msg:
            return Response({'error': 'Mensaje no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        is_author = str(msg.sender_id) == str(request.user.id)
        if not (is_author or _can_moderate(request.user, msg.channel.institution_id)):
            return Response({'error': 'Sin permiso para eliminar este mensaje.'}, status=status.HTTP_403_FORBIDDEN)

        MessageEditHistory.objects.create(
            message_id=msg.id, context='channel', action='delete',
            acted_by=request.user, body_before=msg.body,
        )
        ChannelMessage.objects.filter(pk=pk).update(
            is_deleted=True, deleted_at=timezone.now(), deleted_by=request.user,
        )
        return Response(status=status.HTTP_204_NO_CONTENT)


class ChannelMessageReadView(APIView):
    """Marca un mensaje de canal como leído."""
    permission_classes = [IsAuthenticated]

    @extend_schema(
        summary='Marcar mensaje de canal como leído',
        responses={201: OpenApiTypes.OBJECT, 200: OpenApiTypes.OBJECT},
        tags=['chat'],
    )
    def post(self, request, pk):
        """Marca el mensaje de canal como leído."""
        try:
            msg = ChannelMessage.objects.get(pk=pk, is_deleted=False)
        except ChannelMessage.DoesNotExist:
            return Response({'error': 'Mensaje no encontrado'}, status=status.HTTP_404_NOT_FOUND)
        if not _is_channel_member(request.user, msg.channel_id):
            return _not_found('Mensaje')
        _, created = MessageReadChannel.objects.get_or_create(message=msg, user=request.user)
        return Response({'read': True}, status=status.HTTP_201_CREATED if created else status.HTTP_200_OK)
