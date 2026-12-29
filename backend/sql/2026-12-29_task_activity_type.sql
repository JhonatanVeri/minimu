-- El modelo y la app admiten actividades de tipo tarea y la base no. Idempotente.
ALTER TYPE activity_type ADD VALUE IF NOT EXISTS 'TASK';
