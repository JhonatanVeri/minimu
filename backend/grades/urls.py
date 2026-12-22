from django.urls import path
from .views import GradeRecordListView, GradeRecordDetailView

urlpatterns = [
    path('',           GradeRecordListView.as_view(),  name='grade-record-list'),
    path('<uuid:pk>/', GradeRecordDetailView.as_view(), name='grade-record-detail'),
]
