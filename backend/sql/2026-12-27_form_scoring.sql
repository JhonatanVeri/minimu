-- Corrige la calificación automática de formularios en una base ya creada.
-- Idempotente. Las notas ya calculadas no se recalculan.

-- BEFORE INSERT: marca si la respuesta seleccionada es correcta. Las preguntas abiertas no tienen
-- opción y quedan en FALSE hasta que el docente califique.
CREATE OR REPLACE FUNCTION mark_correct_form_answer()
RETURNS TRIGGER AS $$
BEGIN
    NEW.is_correct := COALESCE(
        (SELECT fo.is_correct FROM form_option fo WHERE fo.id = NEW.selected_option),
        FALSE
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- AFTER INSERT: recalcula la nota automática sobre TODAS las preguntas del formulario, de modo que
-- lo que no se responde cuenta como cero. No toca entregas ya calificadas por el docente y una
-- entrega tardía sigue siendo tardía.
CREATE OR REPLACE FUNCTION update_form_auto_score()
RETURNS TRIGGER AS $$
DECLARE
    v_earned    NUMERIC;
    v_total     NUMERIC;
    v_score     NUMERIC;
    v_max_score NUMERIC;
    v_min_score NUMERIC;
BEGIN
    SELECT COALESCE(SUM(fq.points), 0),
           COALESCE(SUM(fq.points) FILTER (WHERE fr.is_correct), 0)
    INTO v_total, v_earned
    FROM submission s
    JOIN form f ON f.activity_id = s.activity_id
    JOIN form_question fq ON fq.form_id = f.id
    LEFT JOIN form_response fr ON fr.question_id = fq.id AND fr.submission_id = s.id
    WHERE s.id = NEW.submission_id;

    SELECT i.grading_min, i.grading_max INTO v_min_score, v_max_score
    FROM submission s
    JOIN institution i ON i.id = s.institution_id
    WHERE s.id = NEW.submission_id;

    IF v_total = 0 THEN
        v_score := v_min_score;
    ELSE
        v_score := ROUND(v_min_score + (v_earned / v_total) * (v_max_score - v_min_score), 2);
    END IF;

    UPDATE submission
    SET auto_score   = v_score,
        score        = v_score,
        status       = CASE WHEN status = 'LATE' THEN status ELSE 'SUBMITTED'::submission_status END,
        submitted_at = COALESCE(submitted_at, NOW())
    WHERE id = NEW.submission_id AND status <> 'GRADED';

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Actividades tipo FORM creadas antes de que se generara su formulario
INSERT INTO form (activity_id)
SELECT id FROM activity WHERE type = 'FORM'
ON CONFLICT (activity_id) DO NOTHING;
