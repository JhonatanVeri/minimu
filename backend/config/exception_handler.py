"""
Archivo      : config/exception_handler.py
Descripción  : Handler global de excepciones DRF que intercepta errores de
               PostgreSQL (psycopg2) y los convierte en respuestas HTTP legibles:
               RAISE EXCEPTION de triggers → 400, UniqueViolation → 409,
               ForeignKeyViolation/CheckViolation → 400, OperationalError → 503.
Autor        : Jhonatan Felipe Vera Rico
Creado       : 2026-05-25
Dependencias : djangorestframework, psycopg2, django.db
"""

from rest_framework.views import exception_handler
from rest_framework.response import Response
from rest_framework import status
from django.db import IntegrityError, OperationalError, InternalError
import psycopg2.errors
import logging
import uuid

logger = logging.getLogger(__name__)


def _fallo(exc, codigo, mensaje):
    """Registra el error completo y entrega solo un identificador para buscarlo."""
    referencia = uuid.uuid4().hex[:8]
    logger.error('Error %s', referencia, exc_info=exc)
    return Response({'error': mensaje, 'ref': referencia}, status=codigo)


def custom_exception_handler(exc, context):
    response = exception_handler(exc, context)
    if response is not None:
        return response

    # RAISE EXCEPTION de triggers PostgreSQL → InternalError
    if isinstance(exc, InternalError):
        pg_error = exc.__cause__
        if isinstance(pg_error, psycopg2.errors.RaiseException):
            message = str(pg_error).split('\n')[0].replace('ERROR:  ', '').strip()
            return Response(
                {'error': message},
                status=status.HTTP_400_BAD_REQUEST
            )
        return _fallo(exc, status.HTTP_400_BAD_REQUEST, 'La base de datos rechazó la operación.')

    # IntegrityError → UNIQUE, FK, NOT NULL, CHECK
    if isinstance(exc, IntegrityError):
        pg_error = exc.__cause__

        if isinstance(pg_error, psycopg2.errors.UniqueViolation):
            return Response(
                {'error': 'Ya existe un registro con esos datos.'},
                status=status.HTTP_409_CONFLICT
            )
        if isinstance(pg_error, psycopg2.errors.ForeignKeyViolation):
            return Response(
                {'error': 'Referencia inválida. El recurso relacionado no existe.'},
                status=status.HTTP_400_BAD_REQUEST
            )
        if isinstance(pg_error, psycopg2.errors.NotNullViolation):
            return Response(
                {'error': 'Campo obligatorio faltante.'},
                status=status.HTTP_400_BAD_REQUEST
            )
        if isinstance(pg_error, psycopg2.errors.CheckViolation):
            return Response(
                {'error': 'Los datos no cumplen las reglas de negocio.'},
                status=status.HTTP_400_BAD_REQUEST
            )
        return Response(
            {'error': 'Error de integridad en la base de datos.'},
            status=status.HTTP_400_BAD_REQUEST
        )

    # OperationalError → conexión caída, timeout
    if isinstance(exc, OperationalError):
        return Response(
            {'error': 'Error de conexión con la base de datos. Intenta nuevamente.'},
            status=status.HTTP_503_SERVICE_UNAVAILABLE
        )

    return _fallo(exc, status.HTTP_500_INTERNAL_SERVER_ERROR, 'Error interno del servidor.')
