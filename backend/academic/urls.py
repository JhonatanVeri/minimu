from django.urls import path
from .views import (
    AcademicPeriodListView, AcademicPeriodDetailView,
    GradeListView, GradeDetailView,
    GroupListView, GroupDetailView,
    SubjectListView, CourseListView,
)

urlpatterns = [
    path('periods/',           AcademicPeriodListView.as_view(),   name='period-list'),
    path('periods/<uuid:pk>/', AcademicPeriodDetailView.as_view(), name='period-detail'),
    path('grades/',            GradeListView.as_view(),            name='grade-list'),
    path('grades/<uuid:pk>/',  GradeDetailView.as_view(),          name='grade-detail'),
    path('groups/',            GroupListView.as_view(),            name='group-list'),
    path('groups/<uuid:pk>/',  GroupDetailView.as_view(),          name='group-detail'),
    path('subjects/',          SubjectListView.as_view(),          name='subject-list'),
    path('courses/',           CourseListView.as_view(),           name='course-list'),
]
