from django.urls import path
from .views import StudentAvgView, GroupAvgView, TeacherAvgView, StudentRankingView

urlpatterns = [
    path('student-avg/',    StudentAvgView.as_view(),     name='student-avg'),
    path('group-avg/',      GroupAvgView.as_view(),       name='group-avg'),
    path('teacher-avg/',    TeacherAvgView.as_view(),     name='teacher-avg'),
    path('ranking/',        StudentRankingView.as_view(), name='student-ranking'),
]
