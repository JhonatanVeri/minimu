from django.db.models.signals import post_save
from django.dispatch import receiver

from .models import (
    Activity, ActivityType, Forum,
    FormQuestion, FormOption, QuestionType, Form,
)


@receiver(post_save, sender=Activity)
def create_forum_for_activity(sender, instance, created, **kwargs):
    if created and instance.type == ActivityType.FORUM:
        Forum.objects.get_or_create(activity=instance)


@receiver(post_save, sender=Activity)
def create_form_for_activity(sender, instance, **kwargs):
    """Sin su formulario, una actividad de tipo FORM no admite preguntas."""
    if instance.type == ActivityType.FORM:
        Form.objects.get_or_create(activity=instance)


@receiver(post_save, sender=FormQuestion)
def create_true_false_options(sender, instance, created, **kwargs):
    """
    Auto-crea las opciones 'Verdadero' y 'Falso' al crear una pregunta TRUE_FALSE.
    Por defecto 'Verdadero' es la respuesta correcta; el docente puede cambiar
    is_correct vía PATCH /lms/options/<id>/ si la respuesta correcta es 'Falso'.
    """
    if not created or instance.type != QuestionType.TRUE_FALSE:
        return
    if instance.options.exists():
        return
    FormOption.objects.bulk_create([
        FormOption(question=instance, order_index=0, text='Verdadero', is_correct=True),
        FormOption(question=instance, order_index=1, text='Falso',     is_correct=False),
    ])
