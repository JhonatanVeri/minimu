from django.contrib import admin
from django.urls import path, include
from drf_spectacular.views import (
    SpectacularAPIView,
    SpectacularSwaggerView,
    SpectacularRedocView,
)

urlpatterns = [
    path('admin/', admin.site.urls),

    # Documentación
    path('api/schema/',  SpectacularAPIView.as_view(),                        name='schema'),
    path('api/docs/',    SpectacularSwaggerView.as_view(url_name='schema'),   name='swagger-ui'),
    path('api/redoc/',   SpectacularRedocView.as_view(url_name='schema'),     name='redoc'),

    # Apps
    path('api/auth/',          include('accounts.urls')),
    path('api/institutions/',  include('institutions.urls')),
    path('api/academic/',      include('academic.urls')),
    path('api/students/',      include('students.urls')),
    path('api/grades/',        include('grades.urls')),
    path('api/lms/',           include('lms.urls')),
    path('api/chat/',          include('chat.urls')),
    path('api/calendar/',      include('calendar_app.urls')),
    path('api/analytics/',     include('analytics.urls')),
    path('api/notifications/', include('notifications.urls')),
    path('api/solicitudes/', include('requests_app.urls')),
    path('api/support/',     include('support.urls')),
]
