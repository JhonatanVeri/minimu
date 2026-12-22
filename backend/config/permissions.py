"""
Archivo      : config/permissions.py
Descripción  : Clases de permiso globales reutilizables por rol.
               Jerarquía: SUPERADMIN > RECTOR > ADMIN > DIRECTOR > TEACHER > STUDENT/PARENT.
               Uso: permission_classes = [IsAuthenticated, IsRector]
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, institutions.models.StaffMembership
"""

from rest_framework.permissions import BasePermission
from institutions.models import StaffMembership


class IsSuperAdmin(BasePermission):
    def has_permission(self, request, view):
        return request.user.is_authenticated and request.user.role == 'SUPERADMIN'


class IsRector(BasePermission):
    def has_permission(self, request, view):
        return request.user.is_authenticated and request.user.role in ('SUPERADMIN', 'RECTOR')


class IsAdmin(BasePermission):
    def has_permission(self, request, view):
        return request.user.is_authenticated and request.user.role in ('SUPERADMIN', 'RECTOR', 'ADMIN')


class IsDirector(BasePermission):
    def has_permission(self, request, view):
        return request.user.is_authenticated and request.user.role in ('SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR')


class IsTeacher(BasePermission):
    def has_permission(self, request, view):
        return request.user.is_authenticated and request.user.role in (
            'SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER')


class IsStudent(BasePermission):
    def has_permission(self, request, view):
        return request.user.is_authenticated and request.user.role == 'STUDENT'


class IsParent(BasePermission):
    def has_permission(self, request, view):
        return request.user.is_authenticated and request.user.role == 'PARENT'


class IsStaff(BasePermission):
    """Cualquier rol de staff — no estudiantes ni padres."""

    def has_permission(self, request, view):
        return request.user.is_authenticated and request.user.role in (
            'SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER'
        )


class IsStaffOrStudent(BasePermission):
    def has_permission(self, request, view):
        return request.user.is_authenticated and request.user.role in (
            'SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER', 'STUDENT'
        )


class IsStaffOrParent(BasePermission):
    def has_permission(self, request, view):
        return request.user.is_authenticated and request.user.role in (
            'SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER', 'PARENT'
        )


class BelongsToInstitution(BasePermission):
    """
    Verifica que el usuario tenga una membresía activa
    en la institución indicada en el query param institution_id.
    SUPERADMIN siempre pasa.
    """

    def has_permission(self, request, view):
        if not request.user.is_authenticated:
            return False
        if request.user.role == 'SUPERADMIN':
            return True

        institution_id = (
            request.query_params.get('institution_id') or
            request.data.get('institution_id') or
            view.kwargs.get('pk')
        )
        if not institution_id:
            return False

        return StaffMembership.objects.filter(
            user=request.user,
            institution_id=institution_id,
            is_active=True
        ).exists()
