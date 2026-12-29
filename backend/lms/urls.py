from django.urls import path
from .views import (
    CourseWeekListView, CourseWeekDetailView,
    ActivityListView, ActivityDetailView,
    FormDetailView, FormStudentView, FormSubmitView,
    FormQuestionListView, FormQuestionDetailView,
    FormOptionListView, FormOptionDetailView,
    ForumDetailView, ForumPostDeleteView,
    SubmissionListView, SubmissionDetailView,
    FormResponseCreateView, StudentCourseStatusListView,
)

urlpatterns = [
    # Semanas
    path('weeks/',                                          CourseWeekListView.as_view(),         name='week-list'),
    path('weeks/<uuid:pk>/',                                CourseWeekDetailView.as_view(),        name='week-detail'),

    # Actividades
    path('activities/',                                     ActivityListView.as_view(),            name='activity-list'),
    path('activities/<uuid:pk>/',                           ActivityDetailView.as_view(),          name='activity-detail'),

    # Formulario — vista docente
    path('activities/<uuid:activity_id>/form/',             FormDetailView.as_view(),              name='form-detail'),
    # Formulario — vista estudiante
    path('activities/<uuid:activity_id>/form/student/',     FormStudentView.as_view(),             name='form-student'),
    path('activities/<uuid:activity_id>/form/submit/',      FormSubmitView.as_view(),              name='form-submit'),
    # Banco de preguntas
    path('activities/<uuid:activity_id>/form/questions/',   FormQuestionListView.as_view(),        name='form-question-list'),
    path('questions/<uuid:question_id>/',                   FormQuestionDetailView.as_view(),      name='form-question-detail'),
    path('questions/<uuid:question_id>/options/',           FormOptionListView.as_view(),          name='form-option-list'),
    path('options/<uuid:option_id>/',                       FormOptionDetailView.as_view(),        name='form-option-detail'),

    # Foro
    path('activities/<uuid:activity_id>/forum/',            ForumDetailView.as_view(),             name='forum-detail'),
    path('forum-posts/<uuid:pk>/',                          ForumPostDeleteView.as_view(),         name='forum-post-delete'),

    # Entregas
    path('submissions/',                                    SubmissionListView.as_view(),          name='submission-list'),
    path('submissions/<uuid:pk>/',                          SubmissionDetailView.as_view(),        name='submission-detail'),

    # Respuestas de formulario
    path('form-responses/',                                 FormResponseCreateView.as_view(),      name='form-response-create'),

    # Estado académico
    path('course-status/',                                  StudentCourseStatusListView.as_view(), name='course-status-list'),
]
