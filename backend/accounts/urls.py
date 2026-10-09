from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView
from .views import (
    LoginView, LogoutView, TOTPSetupView, TOTPVerifyView,
    PasswordResetRequestView, PasswordResetConfirmView,
    UserListView, UserMeView, PasswordChangeView,
)

urlpatterns = [
    path('login/',            LoginView.as_view(),               name='auth-login'),
    path('refresh/',          TokenRefreshView.as_view(),         name='auth-refresh'),
    path('logout/',           LogoutView.as_view(),               name='auth-logout'),
    path('2fa/setup/',        TOTPSetupView.as_view(),            name='2fa-setup'),
    path('2fa/verify/',       TOTPVerifyView.as_view(),           name='2fa-verify'),
    path('password/reset/',   PasswordResetRequestView.as_view(), name='password-reset'),
    path('password/confirm/', PasswordResetConfirmView.as_view(), name='password-confirm'),
    path('me/password/',      PasswordChangeView.as_view(),       name='password-change'),
    path('users/',            UserListView.as_view(),             name='user-list'),
    path('me/',               UserMeView.as_view(),               name='auth-me'),
]
