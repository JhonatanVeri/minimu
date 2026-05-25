from django.urls import path
from .views import SupportTicketListView, SupportTicketDetailView, SupportMessageCreateView

urlpatterns = [
    path('tickets/',              SupportTicketListView.as_view(),   name='support-ticket-list'),
    path('tickets/<uuid:pk>/',    SupportTicketDetailView.as_view(), name='support-ticket-detail'),
    path('tickets/<uuid:pk>/messages/', SupportMessageCreateView.as_view(), name='support-message-create'),
]
