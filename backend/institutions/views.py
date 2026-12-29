"""
Archivo      : institutions/views.py
Descripción  : Vistas REST para instituciones, configuración académica y membresías
               de staff. Filtra datos por institución del usuario autenticado.
               Solo SUPERADMIN puede crear instituciones; el resto accede a la suya.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, config.permissions, institutions.models
"""

import logging
from django.db import transaction
from rest_framework.views import APIView
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework import status
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes

from .models import Institution, StaffMembership, AcademicConfig
from .serializers import (
    InstitutionSerializer,
    StaffMembershipSerializer,
    AcademicConfigSerializer,
)
from config.passwords import generate_temp_password
from config.passwords_check import password_error
from config.permissions import IsSuperAdmin, IsRector, IsAdmin, IsStaff
from config.tenancy import require_institution, scope

logger = logging.getLogger(__name__)


class InstitutionListView(APIView):
    """Listado y creación de instituciones."""

    def get_permissions(self):
        """Crear exige SUPERADMIN; el resto depende del método."""
        if self.request.method == 'POST':
            return [IsSuperAdmin()]
        return [IsStaff()]

    @extend_schema(
        summary='Listar instituciones',
        description='SUPERADMIN ve todas. Staff ve solo las suyas.',
        responses={200: InstitutionSerializer(many=True)},
        tags=['institutions'],
    )
    def get(self, request):
        """
        Lista las instituciones visibles: todas para SUPERADMIN, y para los demás las de sus
        membresías activas.
        """
        user = request.user
        if user.role == 'SUPERADMIN':
            institutions = Institution.objects.all()
        else:
            memberships = StaffMembership.objects.filter(user=user, is_active=True)
            institution_ids = memberships.values_list('institution_id', flat=True)
            institutions = Institution.objects.filter(id__in=institution_ids)
        return Response(InstitutionSerializer(institutions, many=True).data)

    @extend_schema(
        summary='Crear institución',
        description='Solo SUPERADMIN puede crear instituciones.',
        request=InstitutionSerializer,
        responses={201: InstitutionSerializer, 400: OpenApiTypes.OBJECT},
        tags=['institutions'],
    )
    def post(self, request):
        """Crea una institución."""
        serializer = InstitutionSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class InstitutionDetailView(APIView):
    """Consulta y edición de una institución."""

    def get_permissions(self):
        """Editar exige rol ADMIN o superior."""
        if self.request.method == 'PATCH':
            return [IsAdmin()]
        return [IsAuthenticated()]

    def _get_institution(self, pk):
        """Devuelve la institución o None si no existe."""
        try:
            return scope(Institution.objects, self.request.user, 'id').get(pk=pk)
        except Institution.DoesNotExist:
            return None

    @extend_schema(
        summary='Detalle de institución',
        responses={200: InstitutionSerializer, 404: OpenApiTypes.OBJECT},
        tags=['institutions'],
    )
    def get(self, request, pk):
        """Devuelve el detalle de la institución."""
        institution = self._get_institution(pk)
        if not institution:
            return Response({'error': 'No encontrada'}, status=status.HTTP_404_NOT_FOUND)
        return Response(InstitutionSerializer(institution).data)

    @extend_schema(
        summary='Actualizar institución',
        request=InstitutionSerializer,
        responses={200: InstitutionSerializer, 400: OpenApiTypes.OBJECT, 404: OpenApiTypes.OBJECT},
        tags=['institutions'],
    )
    def patch(self, request, pk):
        """Actualiza parcialmente la institución."""
        institution = self._get_institution(pk)
        if not institution:
            return Response({'error': 'No encontrada'}, status=status.HTTP_404_NOT_FOUND)
        serializer = InstitutionSerializer(institution, data=request.data, partial=True)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class AcademicConfigView(APIView):
    """Configuración académica de una institución."""

    def get_permissions(self):
        """La lectura está abierta al personal; los cambios exigen más privilegios."""
        if self.request.method == 'GET':
            return [IsStaff()]
        return [IsRector()]

    def initial(self, request, *args, **kwargs):
        """Tras autenticar y comprobar el rol, exige pertenecer a la institución de la URL."""
        super().initial(request, *args, **kwargs)
        require_institution(request.user, kwargs['pk'])

    def _get_or_none(self, institution_id):
        """Devuelve la configuración académica de la institución o None."""
        try:
            return AcademicConfig.objects.get(institution_id=institution_id)
        except AcademicConfig.DoesNotExist:
            return None

    @extend_schema(
        summary='Ver configuración académica',
        responses={200: AcademicConfigSerializer, 404: OpenApiTypes.OBJECT},
        tags=['institutions'],
    )
    def get(self, request, pk):
        """Devuelve la configuración académica."""
        config = self._get_or_none(pk)
        if not config:
            return Response({'error': 'Configuración no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        return Response(AcademicConfigSerializer(config).data)

    @extend_schema(
        summary='Crear configuración académica',
        request=AcademicConfigSerializer,
        responses={201: AcademicConfigSerializer, 400: OpenApiTypes.OBJECT},
        tags=['institutions'],
    )
    def post(self, request, pk):
        """Crea la configuración académica."""
        data = {**request.data, 'institution': str(pk)}
        serializer = AcademicConfigSerializer(data=data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @extend_schema(
        summary='Actualizar configuración académica',
        request=AcademicConfigSerializer,
        responses={200: AcademicConfigSerializer, 400: OpenApiTypes.OBJECT},
        tags=['institutions'],
    )
    def patch(self, request, pk):
        """Actualiza parcialmente la configuración académica."""
        config = self._get_or_none(pk)
        if not config:
            return Response({'error': 'Configuración no encontrada'}, status=status.HTTP_404_NOT_FOUND)
        serializer = AcademicConfigSerializer(config, data=request.data, partial=True)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class StaffMembershipListView(APIView):
    """Personal de una institución."""

    def get_permissions(self):
        """Agregar personal exige rol RECTOR o superior."""
        if self.request.method == 'POST':
            return [IsRector()]
        return [IsAdmin()]

    @extend_schema(
        summary='Listar membresías de staff',
        parameters=[
            OpenApiParameter('institution_id', OpenApiTypes.UUID, description='Filtrar por institución'),
        ],
        responses={200: StaffMembershipSerializer(many=True)},
        tags=['institutions'],
    )
    def get(self, request):
        """Lista las membresías de personal, con filtro opcional por institución."""
        institution_id = request.query_params.get('institution_id')
        qs = scope(StaffMembership.objects.select_related('user'), request.user)
        if institution_id:
            qs = qs.filter(institution_id=institution_id)
        return Response(StaffMembershipSerializer(qs, many=True).data)

    @extend_schema(
        summary='Agregar miembro al staff',
        description='Requiere rol RECTOR o superior. El usuario debe tener 2FA activo para roles RECTOR/ADMIN/DIRECTOR.',
        request=StaffMembershipSerializer,
        responses={201: StaffMembershipSerializer, 400: OpenApiTypes.OBJECT},
        tags=['institutions'],
    )
    def post(self, request):
        """
        Vincula a la institución un usuario existente o crea uno nuevo como ADMIN, DIRECTOR o
        TEACHER, y le envía sus credenciales por correo.
        """
        import bcrypt as bcrypt_lib
        from accounts.models import User

        user_id        = request.data.get('user')
        name           = (request.data.get('name') or '').strip()
        email          = (request.data.get('email') or '').strip().lower()
        password       = request.data.get('password') or ''
        role           = (request.data.get('role') or 'TEACHER').strip().upper()
        institution_id = request.data.get('institution')
        is_active      = request.data.get('is_active', True)

        if not institution_id:
            return Response({'error': 'El campo institution es obligatorio.'}, status=status.HTTP_400_BAD_REQUEST)

        require_institution(request.user, institution_id)
        try:
            institution = Institution.objects.get(pk=institution_id)
        except Institution.DoesNotExist:
            return Response({'error': 'Institución no encontrada.'}, status=status.HTTP_404_NOT_FOUND)

        valid_roles = {'ADMIN', 'DIRECTOR', 'TEACHER'}
        if role not in valid_roles:
            return Response(
                {'error': f'Rol inválido. Opciones: {", ".join(sorted(valid_roles))}'},
                status=status.HTTP_400_BAD_REQUEST,
            )

        # Todo o nada: un fallo al vincular no deja un usuario suelto
        with transaction.atomic():
            if user_id:
                # Vincular usuario existente
                try:
                    user = User.objects.get(pk=user_id)
                except User.DoesNotExist:
                    return Response({'error': 'Usuario no encontrado.'}, status=status.HTTP_404_NOT_FOUND)
            elif name and email:
                # Crear nuevo usuario
                if not password or len(password) < 8:
                    return Response(
                        {'error': 'La contraseña debe tener al menos 8 caracteres.'},
                        status=status.HTTP_400_BAD_REQUEST,
                    )
                error = password_error(password, User(email=email, name=name))
                if error:
                    return Response({'error': error}, status=status.HTTP_400_BAD_REQUEST)
                if User.objects.find_by_email(email):
                    return Response({'error': 'Ya existe un usuario con ese correo.'}, status=status.HTTP_400_BAD_REQUEST)

                hashed = bcrypt_lib.hashpw(password.encode('utf-8'), bcrypt_lib.gensalt(12)).decode('utf-8')
                user = User.objects.create(
                    name=name,
                    email=email,
                    password=hashed,
                    role=role,
                    is_active=True,
                )
            else:
                return Response(
                    {'error': 'Se requiere user (UUID) o los campos name, email y password.'},
                    status=status.HTTP_400_BAD_REQUEST,
                )

            if StaffMembership.objects.filter(user=user, institution=institution).exists():
                return Response({'error': 'El usuario ya pertenece a esta institución.'}, status=status.HTTP_400_BAD_REQUEST)

            # La base exige 2FA para estos roles
            if role in ('ADMIN', 'DIRECTOR') and not user.requires_2fa:
                user.requires_2fa = True
                user.save(update_fields=['requires_2fa'])

            membership = StaffMembership.objects.create(
                user=user,
                institution=institution,
                role=role,
                is_active=is_active,
            )

        # Enviar correo de bienvenida (no bloquea la respuesta)
        try:
            from django.core.mail import EmailMultiAlternatives
            msg = EmailMultiAlternatives(
                subject='Bienvenido a MINIMU',
                body=f'Hola {user.name},\n\nTu cuenta ha sido creada.\nCorreo: {user.email}\nContraseña: {password}\n\n— Equipo MINIMU',
                from_email=None,
                to=[user.email],
            )
            msg.send(fail_silently=False)
        except Exception as exc:
            logger.error('Error enviando correo a nuevo staff %s: %s', user.email, exc)

        return Response(StaffMembershipSerializer(membership).data, status=status.HTTP_201_CREATED)


class StaffMembershipDetailView(APIView):
    """Activar o desactivar a un miembro del personal."""

    permission_classes = [IsAdmin]

    def patch(self, request, pk):
        """Cambia `is_active`. Nadie cambia su propio acceso ni el de un rol igual o superior."""
        membership = StaffMembership.objects.select_related('user').filter(pk=pk).first()
        if membership is None:
            return Response({'error': 'Miembro no encontrado.'}, status=status.HTTP_404_NOT_FOUND)
        require_institution(request.user, membership.institution_id)
        allowed = {'SUPERADMIN': ('RECTOR', 'ADMIN', 'DIRECTOR', 'TEACHER'),
                   'RECTOR': ('ADMIN', 'DIRECTOR', 'TEACHER'),
                   'ADMIN': ('DIRECTOR', 'TEACHER')}.get(request.user.role, ())
        if membership.user_id == request.user.pk or membership.role not in allowed:
            return Response({'error': 'No puedes cambiar a este miembro.'}, status=status.HTTP_403_FORBIDDEN)
        active = request.data.get('is_active')
        if not isinstance(active, bool):
            return Response({'error': 'is_active debe ser true o false.'}, status=status.HTTP_400_BAD_REQUEST)
        membership.is_active = active
        membership.save(update_fields=['is_active'])
        return Response(StaffMembershipSerializer(membership).data)


class TeacherCreateView(APIView):
    """Alta rápida de docentes por el rector."""

    permission_classes = [IsRector]

    def post(self, request):
        """
        Crea el usuario docente y su membresía con una contraseña temporal derivada del correo, la
        envía por correo y la devuelve en la respuesta.
        """
        import bcrypt as bcrypt_lib
        from django.core.mail import send_mail
        from django.conf import settings
        from accounts.models import User

        name           = request.data.get('name', '').strip()
        email          = request.data.get('email', '').strip()
        institution_id = request.data.get('institution_id')

        if not name or not email:
            return Response({'error': 'Nombre y email son obligatorios'}, status=status.HTTP_400_BAD_REQUEST)

        if not institution_id:
            membership = StaffMembership.objects.filter(user=request.user, is_active=True).first()
            if not membership:
                return Response({'error': 'Sin institución asociada'}, status=status.HTTP_400_BAD_REQUEST)
            institution_id = membership.institution_id

        require_institution(request.user, institution_id)
        try:
            institution = Institution.objects.get(pk=institution_id)
        except Institution.DoesNotExist:
            return Response({'error': 'Institución no encontrada'}, status=status.HTTP_404_NOT_FOUND)

        if User.objects.find_by_email(email):
            return Response({'error': 'Ya existe un usuario con ese email'}, status=status.HTTP_400_BAD_REQUEST)

        # 🔐 contraseña temporal
        temp_password = generate_temp_password()
        hashed = bcrypt_lib.hashpw(
            temp_password.encode('utf-8'),
            bcrypt_lib.gensalt(12)
        ).decode('utf-8')

        # 👤 crear usuario docente
        teacher = User.objects.create(
            name=name,
            email=email,
            password=hashed,
            role='TEACHER',
            is_active=True,
        )

        # 🏫 vincular a institución
        StaffMembership.objects.create(
            user=teacher,
            institution=institution,
            role='TEACHER',
            is_active=True,
        )

        # 📧 enviar correo
        email_sent = False
        try:
            send_mail(
                subject='Tus credenciales de acceso a MINIMU',
                message=f"""Hola {name},

Tu cuenta en MINIMU ha sido creada correctamente.

Rol: Docente
Correo: {email}
Contraseña temporal: {temp_password}

Accede aquí:
{settings.FRONTEND_URL.rstrip('/')}/login

Por seguridad, debes cambiar esta contraseña en tu primer inicio de sesión.

Equipo MINIMU
""",
                from_email=settings.DEFAULT_FROM_EMAIL,
                recipient_list=[email],
                fail_silently=False,
            )
            email_sent = True
        except Exception as e:
            logger.error('Error enviando correo a docente %s: %s', email, str(e))

        return Response({
            'id': str(teacher.id),
            'name': teacher.name,
            'email': teacher.email,
            'temp_password': temp_password,
            'email_sent': email_sent,
        }, status=status.HTTP_201_CREATED)
