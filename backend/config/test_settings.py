from .settings import *  # noqa: F401, F403

# Base de datos de pruebas — se crea y destruye automáticamente por pytest-django
DATABASES = {
    'default': {
        'ENGINE':   'django.db.backends.postgresql',
        'NAME':     'minimu_test',
        'USER':     env('DB_USER'),
        'PASSWORD': env('DB_PASSWORD'),
        'HOST':     env('DB_HOST', default='localhost'),
        'PORT':     env('DB_PORT', default='5432'),
        'TEST': {
            'NAME': 'minimu_test',
        },
    }
}

# Sin límites de peticiones: las pruebas que los verifican los ponen ellas
REST_FRAMEWORK = {**REST_FRAMEWORK, 'DEFAULT_THROTTLE_RATES': {  # noqa: F405
    k: None for k in REST_FRAMEWORK['DEFAULT_THROTTLE_RATES']}}  # noqa: F405

# Usar backend en memoria para no enviar correos reales en tests
EMAIL_BACKEND = 'django.core.mail.backends.locmem.EmailBackend'

# Acelerar hashing de contraseñas en tests
PASSWORD_HASHERS = ['django.contrib.auth.hashers.MD5PasswordHasher']
