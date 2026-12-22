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
    """Permite solo a SUPERADMIN."""

    def has_permission(self, request, view):
        """Comprueba el rol del usuario autenticado."""
        return request.user.is_authenticated and request.user.role == 'SUPERADMIN'


class IsRector(BasePermission):
    """Permite a RECTOR y SUPERADMIN."""

    def has_permission(self, request, view):
        """Comprueba el rol del usuario autenticado."""
        return request.user.is_authenticated and request.user.role in ('SUPERADMIN', 'RECTOR')


class IsAdmin(BasePermission):
    """Permite de ADMIN hacia arriba."""

    def has_permission(self, request, view):
        """Comprueba el rol del usuario autenticado."""
        return request.user.is_authenticated and request.user.role in ('SUPERADMIN', 'RECTOR', 'ADMIN')


class IsDirector(BasePermission):
    """Permite de DIRECTOR hacia arriba."""

    def has_permission(self, request, view):
        """Comprueba el rol del usuario autenticado."""
        return request.user.is_authenticated and request.user.role in ('SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR')


class IsTeacher(BasePermission):
    """Permite de TEACHER hacia arriba."""

    def has_permission(self, request, view):
        """Comprueba el rol del usuario autenticado."""
        return request.user.is_authenticated and request.user.role in ('SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER')


class IsStudent(BasePermission):
    """Permite solo a estudiantes."""

    def has_permission(self, request, view):
        """Comprueba el rol del usuario autenticado."""
        return request.user.is_authenticated and request.user.role == 'STUDENT'


class IsParent(BasePermission):
    """Permite solo a padres."""

    def has_permission(self, request, view):
        """Comprueba el rol del usuario autenticado."""
        return request.user.is_authenticated and request.user.role == 'PARENT'


class IsStaff(BasePermission):
    """Cualquier rol de staff — no estudiantes ni padres."""
    def has_permission(self, request, view):
        """Comprueba que el rol sea de personal."""
        return request.user.is_authenticated and request.user.role in (
            'SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER'
        )


class IsStaffOrStudent(BasePermission):
    """Permite al personal y a estudiantes."""

    def has_permission(self, request, view):
        """Comprueba el rol del usuario autenticado."""
        return request.user.is_authenticated and request.user.role in (
            'SUPERADMIN', 'RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER', 'STUDENT'
        )


class IsStaffOrParent(BasePermission):
    """Permite al personal y a padres."""

    def has_permission(self, request, view):
        """Comprueba el rol del usuario autenticado."""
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
        """Permite a SUPERADMIN o a quien tenga una membresía activa en la institución indicada."""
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
