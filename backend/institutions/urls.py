from django.urls import path
from .views import (
    InstitutionListView, InstitutionDetailView,
    AcademicConfigView, StaffMembershipListView, TeacherCreateView
)

urlpatterns = [
    path('',                  InstitutionListView.as_view(),     name='institution-list'),
    path('<uuid:pk>/',        InstitutionDetailView.as_view(),   name='institution-detail'),
    path('<uuid:pk>/config/', AcademicConfigView.as_view(),      name='academic-config'),
    path('staff/',            StaffMembershipListView.as_view(), name='staff-list'),
    path('teachers/',         TeacherCreateView.as_view(),       name='teacher-create'),
]
