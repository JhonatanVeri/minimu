"""
Archivo      : accounts/models.py
Descripción  : Modelos de usuario del sistema — User, TOTPDevice y UserRole.
               Todos usan managed=False; la estructura real vive en schema.sql.
               La contraseña se almacena en la columna password_hash con bcrypt.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : django, uuid
"""

import uuid

import bcrypt
from django.db import models
from django.contrib.auth.models import AbstractBaseUser, BaseUserManager


class UserRole(models.TextChoices):
    SUPERADMIN = 'SUPERADMIN'
    RECTOR     = 'RECTOR'
    ADMIN      = 'ADMIN'
    DIRECTOR   = 'DIRECTOR'
    TEACHER    = 'TEACHER'
    STUDENT    = 'STUDENT'
    PARENT     = 'PARENT'


class UserManager(BaseUserManager):

    def find_by_email(self, email):
        """Busca sin distinguir mayúsculas; si hay varias cuentas, gana la escrita en minúsculas."""
        email = (email or '').strip().lower()
        return self.filter(email=email).first() or self.filter(email__iexact=email).order_by('created_at').first()

    def create_user(self, email, name, password, role, **extra):
        if not email:
            raise ValueError('Email obligatorio')
        email = self.normalize_email(email)
        user  = self.model(email=email, name=name, role=role, **extra)
        user.set_password(password)
        user.save(using=self._db)
        return user

    def create_superuser(self, email, name, password, **extra):
        extra.pop('role', None)  # createsuperuser lo envía por estar en REQUIRED_FIELDS
        return self.create_user(email, name, password, UserRole.SUPERADMIN, **extra)


class User(AbstractBaseUser):

    id              = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    name            = models.CharField(max_length=200)
    email           = models.EmailField(max_length=254, unique=True)
    role            = models.CharField(max_length=20, choices=UserRole.choices)
    is_active       = models.BooleanField(default=True)
    requires_2fa    = models.BooleanField(default=False)
    failed_attempts = models.SmallIntegerField(default=0)
    locked_until    = models.DateTimeField(null=True, blank=True)
    last_login      = models.DateTimeField(null=True, blank=True)
    created_at      = models.DateTimeField(auto_now_add=True)
    updated_at      = models.DateTimeField(auto_now=True)

    # Mapeamos password al campo password_hash de la DB
    password = models.TextField(db_column='password_hash')
    avatar   = models.TextField(null=True, blank=True)
    language = models.CharField(max_length=5, default='es')
    theme    = models.CharField(max_length=10, default='system')

    # Las vistas verifican con bcrypt directo: el modelo debe guardar el mismo formato
    def set_password(self, raw_password):
        self.password = bcrypt.hashpw(raw_password.encode('utf-8'), bcrypt.gensalt(12)).decode('utf-8')

    def check_password(self, raw_password):
        try:
            return bcrypt.checkpw(raw_password.encode('utf-8'), self.password.encode('utf-8'))
        except ValueError:
            return False

    objects = UserManager()

    USERNAME_FIELD  = 'email'
    REQUIRED_FIELDS = ['name', 'role']

    class Meta:
        db_table = 'user'
        managed  = False

    def save(self, *args, **kwargs):
        """El correo se guarda en minúsculas, igual que se busca al iniciar sesión."""
        if self.email:
            self.email = self.email.strip().lower()
        super().save(*args, **kwargs)

    def __str__(self):
        return f'{self.name} [{self.role}]'


class TOTPDevice(models.Model):
    user        = models.OneToOneField(User, on_delete=models.CASCADE, primary_key=True, db_column='user_id')
    secret      = models.TextField()
    is_verified = models.BooleanField(default=False)
    created_at  = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'totp_device'
        managed  = False

    def __str__(self):
        return f'TOTP: {self.user.email}'
