from django.urls import path
from .views import (
    ContactListView, ConversationListView,
    DirectMessageListView, DirectMessageDetailView, DirectMessageReadView,
    ChannelListView,
    ChannelMessageListView, ChannelMessageDetailView, ChannelMessageReadView,
)

urlpatterns = [
    # Conversaciones 1:1
    path('contacts/', ContactListView.as_view(), name='chat-contacts'),
    path('conversations/',                                          ConversationListView.as_view(),      name='conversation-list'),
    path('conversations/<uuid:conversation_id>/messages/',          DirectMessageListView.as_view(),     name='direct-message-list'),
    path('messages/<uuid:pk>/',                                     DirectMessageDetailView.as_view(),   name='direct-message-detail'),
    path('messages/<uuid:pk>/read/',                                DirectMessageReadView.as_view(),     name='direct-message-read'),

    # Canales de curso
    path('channels/',                                               ChannelListView.as_view(),           name='channel-list'),
    path('channels/<uuid:channel_id>/messages/',                    ChannelMessageListView.as_view(),    name='channel-message-list'),
    path('channel-messages/<uuid:pk>/',                             ChannelMessageDetailView.as_view(),  name='channel-message-detail'),
    path('channel-messages/<uuid:pk>/read/',                        ChannelMessageReadView.as_view(),    name='channel-message-read'),
]
