from django.urls import path
from .views import CalendarEventListView, CalendarEventDetailView

urlpatterns = [
    path('',           CalendarEventListView.as_view(),  name='calendar-list'),
    path('<uuid:pk>/', CalendarEventDetailView.as_view(), name='calendar-detail'),
]
