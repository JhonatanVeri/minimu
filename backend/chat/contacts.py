"""
Con quién puede conversar cada rol. Las parejas estudiante-estudiante y padre-estudiante quedan fuera.
"""
from django.db.models import Q

from academic.models import Course
from config.tenancy import institution_ids
from institutions.models import StaffMembership
from students.models import Student

_MANAGERS = ('RECTOR', 'ADMIN', 'DIRECTOR')


def contacts_for(user):
    """Lista de {id, name, role, institution} con quienes el usuario puede abrir una conversación."""
    staff = StaffMembership.objects.filter(is_active=True, user__is_active=True).select_related('user')
    students = Student.objects.filter(user__is_active=True).select_related('user', 'parent__user')
    ids = institution_ids(user)
    if ids is None:
        staff, students = staff.filter(role='RECTOR'), students.none()
    else:
        staff, students = staff.filter(institution_id__in=ids), students.filter(institution_id__in=ids)

    parents = students.filter(parent__isnull=False, parent__user__is_active=True)
    if user.role == 'TEACHER':
        groups = Course.objects.filter(teacher_id=user.pk).values('group_id')
        students, parents = students.filter(group_id__in=groups), parents.filter(group_id__in=groups)
    elif user.role in ('STUDENT', 'PARENT'):
        own = Q(user_id=user.pk) if user.role == 'STUDENT' else Q(parent_id=user.pk)
        groups = Student.objects.filter(own).values('group_id')
        teachers = Course.objects.filter(group_id__in=groups).values('teacher_id')
        staff = staff.filter(Q(role__in=_MANAGERS) | Q(user_id__in=teachers))
        students, parents = students.none(), parents.none()

    found = {}

    def add(person, role, institution_id):
        if person.pk != user.pk:
            found.setdefault((person.pk, institution_id), {
                'id': str(person.pk), 'name': person.name, 'role': role, 'institution': str(institution_id),
            })

    for member in staff:
        add(member.user, member.role, member.institution_id)
    for student in students:
        add(student.user, 'STUDENT', student.institution_id)
    for student in parents:
        add(student.parent.user, 'PARENT', student.institution_id)
    return sorted(found.values(), key=lambda c: c['name'].lower())


def can_message(user, other_id, institution_id):
    """Indica si `other_id` está entre los contactos del usuario en esa institución."""
    return any(c['id'] == str(other_id) and c['institution'] == str(institution_id) for c in contacts_for(user))
