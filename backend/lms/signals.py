from django.db.models.signals import post_save
from django.dispatch import receiver
from django.db.models import Sum

from .models import (
    Activity, ActivityType, Forum,
    FormQuestion, FormOption, QuestionType,
    FormResponse, Submission, SubmissionStatus, Form,
)


@receiver(post_save, sender=Activity)
def create_forum_for_activity(sender, instance, created, **kwargs):
    if created and instance.type == ActivityType.FORUM:
        Forum.objects.get_or_create(activity=instance)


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


@receiver(post_save, sender=FormResponse)
def update_auto_score(sender, instance, created, **kwargs):
    """
    Después de guardar cada respuesta, verifica si el estudiante ya respondió
    todas las preguntas del formulario. Si es así, calcula y guarda auto_score.
    """
    if not created:
        return

    submission = instance.submission

    # Solo aplica a actividades tipo FORM
    try:
        form = Form.objects.get(activity=submission.activity)
    except Form.DoesNotExist:
        return

    total_questions = form.questions.count()
    if total_questions == 0:
        return

    answered = FormResponse.objects.filter(submission=submission).count()
    if answered < total_questions:
        return

    # Todas respondidas: sumar puntos de respuestas correctas
    auto_score = (
        FormResponse.objects
        .filter(submission=submission, is_correct=True)
        .select_related('question')
        .aggregate(total=Sum('question__points'))['total']
    ) or 0

    Submission.objects.filter(pk=submission.pk).update(
        auto_score=auto_score,
        status=SubmissionStatus.SUBMITTED,
    )
