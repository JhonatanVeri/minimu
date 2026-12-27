"""
Aislamiento entre instituciones (cada colegio es un tenant).

Toda vista que lea o escriba datos de un colegio debe pasar por aquí:

- `scope` recorta un queryset a las instituciones del usuario.
- `require_institution` rechaza escrituras sobre una institución ajena.
- `check_tenant` rechaza referencias a objetos de otra institución en el cuerpo de una petición.

SUPERADMIN no tiene restricción de institución.
"""
from django.core.exceptions import ValidationError as DjangoValidationError
from rest_framework.exceptions import PermissionDenied, ValidationError

from academic.models import Course
from institutions.models import Institution, StaffMembership
from students.models import Student

SUPERADMIN = 'SUPERADMIN'
_DENIED = {'error': 'No tienes acceso a esta institución.'}
_NOT_YOUR_COURSE = {'error': 'Solo puedes trabajar con los cursos que dictas.'}


def institution_ids(user):
    """
    IDs (como texto) de las instituciones del usuario, o None si no tiene restricción.

    El personal pertenece por su membresía activa, el estudiante por su matrícula y el padre por
    las instituciones de sus hijos.
    """
    if user.role == SUPERADMIN:
        return None
    if user.role == 'STUDENT':
        qs = Student.objects.filter(user_id=user.pk)
    elif user.role == 'PARENT':
        qs = Student.objects.filter(parent_id=user.pk)
    else:
        qs = StaffMembership.objects.filter(user_id=user.pk, is_active=True)
    return {str(pk) for pk in qs.values_list('institution_id', flat=True)}


def can_access(user, institution_id):
    """Indica si el usuario pertenece a la institución."""
    ids = institution_ids(user)
    return ids is None or str(institution_id) in ids


def require_institution(user, institution_id):
    """Responde 403 si el usuario no pertenece a la institución."""
    if not can_access(user, institution_id):
        raise PermissionDenied(_DENIED)


def scope(qs, user, field='institution_id'):
    """Recorta el queryset a las instituciones del usuario; `field` es la ruta hasta el ID."""
    ids = institution_ids(user)
    if ids is None:
        return qs
    return qs.filter(**{f'{field}__in': ids})


def taught_only(qs, user, course=''):
    """Si es docente, deja solo lo de sus cursos; `course` es la ruta hasta el curso (p. ej. 'course__')."""
    if user.role == 'TEACHER':
        qs = qs.filter(**{f'{course}teacher_id': user.pk})
    return qs


def taught_students(qs, user):
    """Si es docente, deja solo los estudiantes de los grupos donde dicta."""
    if user.role == 'TEACHER':
        qs = qs.filter(group_id__in=Course.objects.filter(teacher_id=user.pk).values('group_id'))
    return qs


def first_or_none(qs, pk):
    """El objeto con ese ID dentro del queryset, o None si no existe o el ID está mal formado."""
    try:
        return qs.filter(pk=pk).first()
    except (ValueError, TypeError, DjangoValidationError):
        return None


def check_tenant(user, data, instance=None):
    """
    Exige que todo lo que se va a guardar sea de una sola institución, y que sea del usuario.
    A un docente le exige además que los cursos referidos sean suyos.

    `data` es normalmente `serializer.validated_data` e `instance` el objeto que se edita.
    """
    found = set()
    for value in [instance, *data.values()]:
        if user.role == 'TEACHER':
            course = value if isinstance(value, Course) else getattr(value, 'course', None)
            if course is not None and course.teacher_id != user.pk:
                raise PermissionDenied(_NOT_YOUR_COURSE)
        if isinstance(value, Institution):
            found.add(str(value.pk))
        elif getattr(value, 'institution_id', None):
            found.add(str(value.institution_id))

    for institution_id in found:
        require_institution(user, institution_id)
    if len(found) > 1:
        raise ValidationError({'error': 'Los datos mezclan instituciones distintas.'})


def belongs_to(person, institution_id):
    """Indica si la persona (destinatario, docente...) pertenece a la institución."""
    return can_access(person, institution_id)
