-- Estudiantes sin padre asignado, chat de padres y alerta de riesgo académico. Idempotente.

ALTER TABLE student ALTER COLUMN parent_id DROP NOT NULL;

CREATE OR REPLACE VIEW v_user_institutions AS
    SELECT u.id AS user_id, u.name, u.email,
           sm.institution_id, sm.role, sm.is_active
    FROM "user" u
    JOIN staff_membership sm ON sm.user_id = u.id
    UNION ALL
    SELECT u.id AS user_id, u.name, u.email,
           s.institution_id, 'STUDENT'::user_role AS role, u.is_active
    FROM "user" u
    JOIN student s ON s.user_id = u.id
    UNION ALL
    SELECT DISTINCT u.id AS user_id, u.name, u.email,
           s.institution_id, 'PARENT'::user_role AS role, u.is_active
    FROM "user" u
    JOIN student s ON s.parent_id = u.id;

CREATE OR REPLACE FUNCTION update_student_course_status()
RETURNS TRIGGER AS $$
DECLARE
    v_missing_count  SMALLINT;
    v_loss_threshold SMALLINT;
    v_risk_threshold SMALLINT;
    v_new_status     course_status;
    v_institution_id UUID;
    v_course_id      UUID;
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF NEW.status = OLD.status THEN
            RETURN NEW;
        END IF;
    END IF;

    v_institution_id := NEW.institution_id;

    SELECT course_id INTO v_course_id
    FROM activity WHERE id = NEW.activity_id;

    SELECT ac.activity_loss_threshold, ac.at_risk_threshold
    INTO v_loss_threshold, v_risk_threshold
    FROM academic_config ac
    WHERE ac.institution_id = v_institution_id;

    SELECT COUNT(*) INTO v_missing_count
    FROM submission s
    JOIN activity a ON a.id = s.activity_id
    WHERE s.student_id = NEW.student_id
      AND a.course_id  = v_course_id
      AND a.is_graded  = TRUE
      AND s.status     = 'MISSING';

    v_new_status := CASE
        WHEN v_missing_count >= v_loss_threshold THEN 'FAILED'
        WHEN v_missing_count >= v_risk_threshold THEN 'AT_RISK'
        ELSE 'ACTIVE'
    END;

    INSERT INTO student_course_status
        (student_id, course_id, institution_id, missing_count, status, status_changed_at)
    VALUES (
        NEW.student_id,
        v_course_id,
        v_institution_id,
        v_missing_count,
        v_new_status,
        NOW()
    )
    ON CONFLICT (student_id, course_id) DO UPDATE
        SET missing_count     = EXCLUDED.missing_count,
            status            = EXCLUDED.status,
            status_changed_at = CASE
                WHEN student_course_status.status <> EXCLUDED.status
                THEN NOW()
                ELSE student_course_status.status_changed_at
            END,
            updated_at        = NOW();

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_update_course_status ON submission;
CREATE TRIGGER trg_update_course_status
    AFTER INSERT OR UPDATE ON submission
    FOR EACH ROW EXECUTE FUNCTION update_student_course_status();
