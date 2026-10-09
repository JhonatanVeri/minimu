from django.urls import path
from .views import (
    ParentListView, StudentListView, StudentDetailView,
    StudentImportView, StudentImportListView,
    StudentParentLinkView, MyChildrenView, StudentMeView,
)

urlpatterns = [
    path('',                   StudentListView.as_view(),       name='student-list'),
    path('me/',                StudentMeView.as_view(),         name='student-me'),
    path('<uuid:pk>/',         StudentDetailView.as_view(),     name='student-detail'),
    path('<uuid:pk>/parent/',  StudentParentLinkView.as_view(), name='student-parent-link'),
    path('parents/',           ParentListView.as_view(),        name='parent-list'),
    path('my-children/',       MyChildrenView.as_view(),        name='my-children'),
    path('import/',            StudentImportView.as_view(),     name='student-import'),
    path('imports/',           StudentImportListView.as_view(), name='student-import-list'),
]
