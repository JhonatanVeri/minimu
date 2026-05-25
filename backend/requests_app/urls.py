from django.urls import path
from .views import (
    InstitutionRequestListView,
    InstitutionRequestReviewView,
)

urlpatterns = [
    path('',                      InstitutionRequestListView.as_view(),  name='request-list'),
    path('<uuid:pk>/review/',     InstitutionRequestReviewView.as_view(), name='request-review'),
]
