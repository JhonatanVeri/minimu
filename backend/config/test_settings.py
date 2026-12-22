from .settings import *  # noqa: F401, F403

# Base de datos de pruebas — se crea y destruye automáticamente por pytest-django
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': 'minimu_test',
        'USER': env('DB_USER'),  # noqa: F405
        'PASSWORD': env('DB_PASSWORD'),  # noqa: F405
        'HOST': env('DB_HOST', default='localhost'),  # noqa: F405
        'PORT': env('DB_PORT', default='5432'),  # noqa: F405
        'TEST': {
            'NAME': 'minimu_test',
        },
    }
}

# Usar backend en memoria para no enviar correos reales en tests
EMAIL_BACKEND = 'django.core.mail.backends.locmem.EmailBackend'

# Acelerar hashing de contraseñas en tests
PASSWORD_HASHERS = ['django.contrib.auth.hashers.MD5PasswordHasher']
