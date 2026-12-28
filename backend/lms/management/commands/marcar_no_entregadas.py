"""
Marca como no entregadas las actividades calificables ya cerradas, para que se active la alerta de
riesgo académico. Se programa para correr a diario.
"""
from django.core.management.base import BaseCommand
from django.db import connection

# En los foros se participa con publicaciones, no con entregas
_SQL = """
    INSERT INTO submission (activity_id, student_id, institution_id, status)
    SELECT a.id, s.user_id, a.institution_id, 'MISSING'
    FROM activity a
    JOIN course_week cw ON cw.id = a.course_week_id AND cw.is_enabled
    JOIN course c ON c.id = a.course_id
    JOIN student s ON s.group_id = c.group_id AND s.enrolled_at <= a.closes_at::date
    WHERE a.is_graded AND a.closes_at < NOW()
      AND NOT EXISTS (
          SELECT 1 FROM forum f JOIN forum_post p ON p.forum_id = f.id
          WHERE f.activity_id = a.id AND p.author_id = s.user_id
      )
    ON CONFLICT (activity_id, student_id) DO NOTHING
"""


class Command(BaseCommand):
    help = 'Marca como no entregadas las actividades calificables cerradas.'

    def handle(self, *args, **options):
        with connection.cursor() as cursor:
            cursor.execute(_SQL)
            self.stdout.write(f'{cursor.rowcount} entrega(s) marcadas como no entregadas.')
