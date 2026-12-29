-- ============================================================
-- MINIMU — SISTEMA DE GESTIÓN ACADÉMICA MULTI-TENANT
-- PostgreSQL — Schema Final Consolidado y Corregido
-- Versión: 1.1.0
--
-- CORRECCIONES APLICADAS vs v1.0.0:
--   1. direct_message.expires_at: eliminada columna GENERATED ALWAYS
--      (incompatible con el trigger trg_validate_dm_update que modifica
--      campos de la fila — PostgreSQL no permite UPDATE sobre columnas
--      generadas). Se reemplaza por columna normal + trigger BEFORE INSERT.
--   2. idx_activity_calendar: eliminado predicado WHERE closes_at > NOW()
--      (NOW() es STABLE, no IMMUTABLE — PostgreSQL rechaza su uso en
--      predicados de índice). Reemplazado por índice sin predicado;
--      el filtro dinámico se aplica en las queries desde Django.
--   3. Trigger trg_set_expires_at: añadido explícitamente para poblar
--      expires_at en direct_message al momento del INSERT.
-- ============================================================


-- ============================================================
-- 1. EXTENSIONES
-- ============================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";


-- ============================================================
-- 2. ENUMS
-- ============================================================

CREATE TYPE user_role AS ENUM (
    'SUPERADMIN',
    'RECTOR',
    'ADMIN',
    'DIRECTOR',
    'TEACHER',
    'STUDENT',
    'PARENT'
);

CREATE TYPE period_mode AS ENUM (
    'ANNUAL',
    'SEMESTER'
);

CREATE TYPE institution_status AS ENUM (
    'ACTIVE',
    'SUSPENDED'
);

CREATE TYPE import_status AS ENUM (
    'PENDING',
    'SUCCESS',
    'FAILED',
    'PARTIAL'
);

CREATE TYPE notification_type AS ENUM (
    'USER_CREATED',
    'CREDENTIALS_SENT',
    'GRADE_PUBLISHED'
);

CREATE TYPE message_context AS ENUM (
    'direct',
    'channel'
);

CREATE TYPE message_action AS ENUM (
    'edit',
    'delete'
);

CREATE TYPE activity_type AS ENUM (
    'FORM',
    'PDF',
    'FORUM',
    'TASK'
);

CREATE TYPE submission_status AS ENUM (
    'PENDING',
    'SUBMITTED',
    'LATE',
    'MISSING',
    'GRADED'
);

CREATE TYPE forum_type AS ENUM (
    'GRADED',
    'OPEN'
);

CREATE TYPE course_status AS ENUM (
    'ACTIVE',
    'AT_RISK',
    'FAILED'
);

CREATE TYPE resource_type AS ENUM (
    'PDF',
    'VIDEO_LINK',
    'IMAGE',
    'OTHER'
);

CREATE TYPE calendar_event_type AS ENUM (
    'INSTITUTIONAL',
    'GRADE_DEADLINE',
    'PROGRAM'
);

CREATE TYPE calendar_audience AS ENUM (
    'ALL',
    'GRADE',
    'GROUP',
    'ROLE'
);


-- ============================================================
-- 3. INSTITUCIÓN
-- ============================================================

CREATE TABLE institution (
    id              UUID                PRIMARY KEY DEFAULT uuid_generate_v4(),
    name            VARCHAR(200)        NOT NULL,
    nit             VARCHAR(20)         NOT NULL UNIQUE,
    logo_url        TEXT,
    primary_color   VARCHAR(7),
    secondary_color VARCHAR(7),
    grading_min     NUMERIC(5,2)        NOT NULL DEFAULT 0,
    grading_max     NUMERIC(5,2)        NOT NULL DEFAULT 5,
    period_mode     period_mode         NOT NULL DEFAULT 'SEMESTER',
    status          institution_status  NOT NULL DEFAULT 'ACTIVE',
    created_at      TIMESTAMPTZ         NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ         NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_grading_range CHECK (grading_min < grading_max)
);


-- ============================================================
-- 4. USUARIO (identidad global)
-- ============================================================

CREATE TABLE "user" (
    id              UUID         PRIMARY KEY DEFAULT uuid_generate_v4(),
    name            VARCHAR(200) NOT NULL,
    email           VARCHAR(254) NOT NULL UNIQUE,
    password_hash   TEXT         NOT NULL,
    role            user_role    NOT NULL,
    is_active       BOOLEAN      NOT NULL DEFAULT TRUE,
    requires_2fa    BOOLEAN      NOT NULL DEFAULT FALSE,
    failed_attempts SMALLINT     NOT NULL DEFAULT 0,
    locked_until    TIMESTAMPTZ,
    last_login      TIMESTAMPTZ,
    avatar          TEXT,
    language        VARCHAR(5)   NOT NULL DEFAULT 'es' CHECK (language IN ('es','en','fr','pt')),
    theme           VARCHAR(10)  NOT NULL DEFAULT 'system' CHECK (theme IN ('light','dark','system')),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_user_email ON "user"(email);
CREATE INDEX idx_user_role  ON "user"(role);


-- ============================================================
-- 5. MEMBRESÍA DE STAFF (rector, admin, director, teacher)
-- ============================================================

CREATE TABLE staff_membership (
    id              UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id         UUID        NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    institution_id  UUID        NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    role            user_role   NOT NULL,
    is_active       BOOLEAN     NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (user_id, institution_id, role),

    CONSTRAINT chk_staff_role CHECK (
        role IN ('RECTOR','ADMIN','DIRECTOR','TEACHER')
    )
);

CREATE INDEX idx_staff_user        ON staff_membership(user_id);
CREATE INDEX idx_staff_institution ON staff_membership(institution_id);
CREATE INDEX idx_staff_role        ON staff_membership(role);


-- ============================================================
-- 6. 2FA — DISPOSITIVOS TOTP
-- ============================================================

CREATE TABLE totp_device (
    id          UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id     UUID        NOT NULL UNIQUE REFERENCES "user"(id) ON DELETE CASCADE,
    secret      TEXT        NOT NULL,
    is_verified BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- ============================================================
-- 7. PERÍODOS ACADÉMICOS
-- ============================================================

CREATE TABLE academic_period (
    id              UUID         PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id  UUID         NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    year            SMALLINT     NOT NULL,
    number          SMALLINT     NOT NULL,
    name            VARCHAR(100) NOT NULL,
    start_date      DATE         NOT NULL,
    end_date        DATE         NOT NULL,
    is_active       BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    UNIQUE (institution_id, year, number),

    CONSTRAINT chk_period_dates  CHECK (start_date < end_date),
    CONSTRAINT chk_period_number CHECK (number IN (1, 2))
);

CREATE INDEX idx_academic_period_institution ON academic_period(institution_id);
CREATE UNIQUE INDEX ux_academic_period_active ON academic_period(institution_id) WHERE is_active;


-- ============================================================
-- 8. ESTRUCTURA ACADÉMICA
-- ============================================================

CREATE TABLE grade (
    id              UUID         PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id  UUID         NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    name            VARCHAR(100) NOT NULL,
    order_index     SMALLINT     NOT NULL DEFAULT 0,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    UNIQUE (institution_id, name)
);

CREATE INDEX idx_grade_institution ON grade(institution_id);


CREATE TABLE "group" (
    id              UUID         PRIMARY KEY DEFAULT uuid_generate_v4(),
    grade_id        UUID         NOT NULL REFERENCES grade(id) ON DELETE CASCADE,
    institution_id  UUID         NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    name            VARCHAR(100) NOT NULL,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    UNIQUE (grade_id, name)
);

CREATE INDEX idx_group_grade       ON "group"(grade_id);
CREATE INDEX idx_group_institution ON "group"(institution_id);


CREATE TABLE subject (
    id              UUID         PRIMARY KEY DEFAULT uuid_generate_v4(),
    grade_id        UUID         NOT NULL REFERENCES grade(id) ON DELETE CASCADE,
    institution_id  UUID         NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    name            VARCHAR(200) NOT NULL,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    UNIQUE (grade_id, name)
);

CREATE INDEX idx_subject_grade       ON subject(grade_id);
CREATE INDEX idx_subject_institution ON subject(institution_id);


-- ============================================================
-- 9. PERFIL PADRE
-- ============================================================

CREATE TABLE parent (
    user_id    UUID        PRIMARY KEY REFERENCES "user"(id) ON DELETE CASCADE,
    phone      VARCHAR(20),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- ============================================================
-- 10. PERFIL ESTUDIANTE
-- ============================================================

CREATE TABLE student (
    user_id         UUID        PRIMARY KEY REFERENCES "user"(id) ON DELETE CASCADE,
    parent_id       UUID        REFERENCES parent(user_id) ON DELETE RESTRICT,
    group_id        UUID        NOT NULL REFERENCES "group"(id) ON DELETE RESTRICT,
    grade_id        UUID        NOT NULL REFERENCES grade(id) ON DELETE RESTRICT,
    institution_id  UUID        NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    document_number VARCHAR(30) NOT NULL,
    enrolled_at     DATE        NOT NULL DEFAULT CURRENT_DATE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (institution_id, document_number)
);

CREATE INDEX idx_student_institution ON student(institution_id);
CREATE INDEX idx_student_group       ON student(group_id);
CREATE INDEX idx_student_parent      ON student(parent_id);


-- ============================================================
-- 11. CURSO (materia + grupo + docente + período)
-- ============================================================

CREATE TABLE course (
    id                 UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    subject_id         UUID        NOT NULL REFERENCES subject(id) ON DELETE RESTRICT,
    group_id           UUID        NOT NULL REFERENCES "group"(id) ON DELETE RESTRICT,
    teacher_id         UUID        NOT NULL REFERENCES "user"(id) ON DELETE RESTRICT,
    institution_id     UUID        NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    academic_period_id UUID        NOT NULL REFERENCES academic_period(id) ON DELETE RESTRICT,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (subject_id, group_id, academic_period_id)
);

CREATE INDEX idx_course_teacher     ON course(teacher_id);
CREATE INDEX idx_course_group       ON course(group_id);
CREATE INDEX idx_course_institution ON course(institution_id);
CREATE INDEX idx_course_period      ON course(academic_period_id);
CREATE INDEX idx_course_teacher_id  ON course(id, teacher_id);


-- ============================================================
-- 12. NOTAS
-- ============================================================

CREATE TABLE grade_record (
    id                 UUID         PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id         UUID         NOT NULL REFERENCES student(user_id) ON DELETE CASCADE,
    course_id          UUID         NOT NULL REFERENCES course(id) ON DELETE CASCADE,
    academic_period_id UUID         NOT NULL REFERENCES academic_period(id) ON DELETE RESTRICT,
    institution_id     UUID         NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    score              NUMERIC(6,2) NOT NULL,
    notes              TEXT,
    created_by         UUID         NOT NULL REFERENCES "user"(id) ON DELETE RESTRICT,
    created_at         TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at         TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    UNIQUE (student_id, course_id, academic_period_id),
    CONSTRAINT chk_score_positive CHECK (score >= 0)
);

CREATE INDEX idx_grade_record_student     ON grade_record(student_id);
CREATE INDEX idx_grade_record_course      ON grade_record(course_id);
CREATE INDEX idx_grade_record_period      ON grade_record(academic_period_id);
CREATE INDEX idx_grade_record_institution ON grade_record(institution_id);


-- ============================================================
-- 13. CARGA MASIVA EXCEL
-- ============================================================

CREATE TABLE student_import (
    id              UUID          PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id  UUID          NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    uploaded_by     UUID          NOT NULL REFERENCES "user"(id) ON DELETE RESTRICT,
    file_name       VARCHAR(255)  NOT NULL,
    total_rows      INTEGER,
    status          import_status NOT NULL DEFAULT 'PENDING',
    error_detail    JSONB,
    created_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    processed_at    TIMESTAMPTZ
);

CREATE INDEX idx_import_institution ON student_import(institution_id);


-- ============================================================
-- 14. NOTIFICACIONES
-- ============================================================

CREATE TABLE notification_log (
    id             UUID              PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID              NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    recipient_id   UUID              NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    type           notification_type NOT NULL,
    payload        JSONB,
    sent_at        TIMESTAMPTZ       NOT NULL DEFAULT NOW(),
    success        BOOLEAN           NOT NULL DEFAULT TRUE,
    error_msg      TEXT
);

CREATE INDEX idx_notification_recipient   ON notification_log(recipient_id);
CREATE INDEX idx_notification_institution ON notification_log(institution_id);


-- ============================================================
-- 15. PERMISOS DE CHAT
-- ============================================================

CREATE TABLE chat_permission (
    role_from user_role NOT NULL,
    role_to   user_role NOT NULL,
    PRIMARY KEY (role_from, role_to)
);

INSERT INTO chat_permission (role_from, role_to) VALUES
    ('RECTOR',   'TEACHER'),
    ('RECTOR',   'ADMIN'),
    ('RECTOR',   'DIRECTOR'),
    ('RECTOR',   'PARENT'),
    ('DIRECTOR', 'RECTOR'),
    ('DIRECTOR', 'DIRECTOR'),
    ('DIRECTOR', 'TEACHER'),
    ('DIRECTOR', 'PARENT'),
    ('DIRECTOR', 'STUDENT'),
    ('TEACHER',  'RECTOR'),
    ('TEACHER',  'DIRECTOR'),
    ('TEACHER',  'PARENT'),
    ('TEACHER',  'STUDENT'),
    ('ADMIN',    'RECTOR'),
    ('ADMIN',    'PARENT'),
    ('ADMIN',    'STUDENT'),
    ('PARENT',   'RECTOR'),
    ('PARENT',   'DIRECTOR'),
    ('PARENT',   'TEACHER'),
    ('PARENT',   'ADMIN'),
    ('STUDENT',  'DIRECTOR'),
    ('STUDENT',  'TEACHER'),
    ('STUDENT',  'STUDENT');

CREATE OR REPLACE FUNCTION can_chat(p_from user_role, p_to user_role)
RETURNS BOOLEAN AS $$
    SELECT EXISTS (
        SELECT 1 FROM chat_permission
        WHERE role_from = p_from AND role_to = p_to
    );
$$ LANGUAGE sql STABLE;


-- ============================================================
-- 16. CHAT 1 A 1
-- ============================================================

CREATE TABLE conversation (
    id              UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id  UUID        NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    user_a          UUID        NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    user_b          UUID        NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    last_message_at TIMESTAMPTZ,

    UNIQUE (institution_id, user_a, user_b),
    CONSTRAINT chk_no_self_chat CHECK (user_a <> user_b)
    -- Orden user_a < user_b se garantiza en Django:
    -- user_a, user_b = sorted([u1, u2], key=lambda u: str(u.id))
);

CREATE INDEX idx_conv_user_a      ON conversation(user_a);
CREATE INDEX idx_conv_user_b      ON conversation(user_b);
CREATE INDEX idx_conv_institution ON conversation(institution_id);
CREATE INDEX idx_conv_last_msg    ON conversation(last_message_at DESC);


-- ============================================================
-- CORRECCIÓN 1: direct_message.expires_at
--
-- La versión original usaba:
--   expires_at TIMESTAMPTZ NOT NULL
--       GENERATED ALWAYS AS (sent_at + INTERVAL '15 days') STORED
--
-- Problema: PostgreSQL no permite que un trigger BEFORE UPDATE
-- modifique filas que contienen columnas generadas (GENERATED ALWAYS).
-- El trigger trg_validate_dm_update necesita reescribir body, deleted_at,
-- etc., lo que falla con el error:
--   "column expires_at is a generated column"
--
-- Solución: expires_at como columna normal (NOT NULL, sin DEFAULT aquí)
-- poblada por el trigger trg_set_expires_at (BEFORE INSERT).
-- El valor es idéntico: sent_at + 15 días.
-- ============================================================

CREATE TABLE direct_message (
    id              UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID        NOT NULL REFERENCES conversation(id) ON DELETE CASCADE,
    sender_id       UUID        NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    body            TEXT        NOT NULL,
    is_deleted      BOOLEAN     NOT NULL DEFAULT FALSE,
    deleted_at      TIMESTAMPTZ,
    deleted_by      UUID        REFERENCES "user"(id),
    edited_by       UUID        REFERENCES "user"(id),
    edited_at       TIMESTAMPTZ,
    original_body   TEXT,
    sent_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    -- Valor real asignado por trigger trg_set_expires_at: sent_at + 15 days

    CONSTRAINT chk_dm_deleted_consistency CHECK (
        (is_deleted = FALSE AND deleted_at IS NULL) OR
        (is_deleted = TRUE  AND deleted_at IS NOT NULL)
    )
);

CREATE INDEX idx_dm_conversation ON direct_message(conversation_id);
CREATE INDEX idx_dm_sender       ON direct_message(sender_id);
CREATE INDEX idx_dm_expires      ON direct_message(expires_at);


CREATE TABLE message_read_direct (
    message_id UUID        NOT NULL REFERENCES direct_message(id) ON DELETE CASCADE,
    user_id    UUID        NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    read_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (message_id, user_id)
);

CREATE INDEX idx_mrd_user ON message_read_direct(user_id);


-- ============================================================
-- 17. CANALES DE CURSO
-- ============================================================

CREATE TABLE channel (
    id             UUID         PRIMARY KEY DEFAULT uuid_generate_v4(),
    course_id      UUID         NOT NULL UNIQUE REFERENCES course(id) ON DELETE CASCADE,
    institution_id UUID         NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    created_by     UUID         NOT NULL REFERENCES "user"(id) ON DELETE RESTRICT,
    name           VARCHAR(200) NOT NULL,
    is_active      BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_channel_institution ON channel(institution_id);
CREATE INDEX idx_channel_course      ON channel(id, course_id);


CREATE TABLE channel_member (
    channel_id UUID        NOT NULL REFERENCES channel(id) ON DELETE CASCADE,
    user_id    UUID        NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    joined_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (channel_id, user_id)
);

CREATE INDEX idx_channel_member_lookup ON channel_member(channel_id, user_id);


CREATE TABLE channel_message (
    id            UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    channel_id    UUID        NOT NULL REFERENCES channel(id) ON DELETE CASCADE,
    sender_id     UUID        NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    body          TEXT        NOT NULL,
    is_deleted    BOOLEAN     NOT NULL DEFAULT FALSE,
    deleted_at    TIMESTAMPTZ,
    deleted_by    UUID        REFERENCES "user"(id),
    edited_by     UUID        REFERENCES "user"(id),
    edited_at     TIMESTAMPTZ,
    original_body TEXT,
    sent_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_cm_deleted_consistency CHECK (
        (is_deleted = FALSE AND deleted_at IS NULL) OR
        (is_deleted = TRUE  AND deleted_at IS NOT NULL)
    )
);

CREATE INDEX idx_channel_msg_channel ON channel_message(channel_id);
CREATE INDEX idx_channel_msg_sender  ON channel_message(sender_id);
CREATE INDEX idx_channel_msg_sent    ON channel_message(sent_at DESC);


CREATE TABLE message_read_channel (
    message_id UUID        NOT NULL REFERENCES channel_message(id) ON DELETE CASCADE,
    user_id    UUID        NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    read_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (message_id, user_id)
);

CREATE INDEX idx_mrc_user ON message_read_channel(user_id);


-- ============================================================
-- 18. HISTORIAL DE EDICIONES Y BORRADOS
-- ============================================================

CREATE TABLE message_edit_history (
    id          UUID            PRIMARY KEY DEFAULT uuid_generate_v4(),
    message_id  UUID            NOT NULL,
    context     message_context NOT NULL,
    action      message_action  NOT NULL,
    acted_by    UUID            NOT NULL REFERENCES "user"(id),
    body_before TEXT            NOT NULL,
    body_after  TEXT,
    version     INTEGER         NOT NULL DEFAULT 1,
    created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_edit_history_message ON message_edit_history(message_id);
CREATE INDEX idx_edit_history_acted   ON message_edit_history(acted_by);


-- ============================================================
-- 19. LMS — CONFIGURACIÓN ACADÉMICA DE LA INSTITUCIÓN
-- ============================================================

CREATE TABLE academic_config (
    id                      UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id          UUID        NOT NULL UNIQUE
                                        REFERENCES institution(id) ON DELETE CASCADE,
    weeks_per_period        SMALLINT    NOT NULL DEFAULT 16,
    min_graded_activities   SMALLINT    NOT NULL DEFAULT 3,
    activity_loss_threshold SMALLINT    NOT NULL DEFAULT 3,
    at_risk_threshold       SMALLINT    NOT NULL DEFAULT 2,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_loss_gt_risk CHECK (activity_loss_threshold > at_risk_threshold),
    CONSTRAINT chk_min_weeks    CHECK (weeks_per_period BETWEEN 1 AND 52),
    CONSTRAINT chk_min_graded   CHECK (min_graded_activities >= 1)
);


-- ============================================================
-- 20. LMS — SEMANAS DEL CURSO
-- ============================================================

CREATE TABLE course_week (
    id             UUID         PRIMARY KEY DEFAULT uuid_generate_v4(),
    course_id      UUID         NOT NULL REFERENCES course(id) ON DELETE CASCADE,
    institution_id UUID         NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    week_number    SMALLINT     NOT NULL,
    title          VARCHAR(200),
    description    TEXT,
    is_enabled     BOOLEAN      NOT NULL DEFAULT FALSE,
    enabled_at     TIMESTAMPTZ,
    created_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    UNIQUE (course_id, week_number)
);

CREATE INDEX idx_course_week_course ON course_week(course_id);


-- ============================================================
-- 21. LMS — ACTIVIDADES
-- ============================================================

CREATE TABLE activity (
    id             UUID          PRIMARY KEY DEFAULT uuid_generate_v4(),
    course_week_id UUID          NOT NULL REFERENCES course_week(id) ON DELETE CASCADE,
    course_id      UUID          NOT NULL REFERENCES course(id) ON DELETE CASCADE,
    institution_id UUID          NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    created_by     UUID          NOT NULL REFERENCES "user"(id) ON DELETE RESTRICT,
    title          VARCHAR(200)  NOT NULL,
    instructions   TEXT,
    type           activity_type NOT NULL,
    is_graded      BOOLEAN       NOT NULL DEFAULT TRUE,
    opens_at       TIMESTAMPTZ   NOT NULL,
    closes_at      TIMESTAMPTZ   NOT NULL,
    created_at     TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMPTZ   NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_activity_dates CHECK (opens_at < closes_at)
);

CREATE INDEX idx_activity_course_week ON activity(course_week_id);
CREATE INDEX idx_activity_course      ON activity(course_id);
CREATE INDEX idx_activity_closes      ON activity(closes_at);

-- CORRECCIÓN 2: eliminado WHERE closes_at > NOW()
-- NOW() es STABLE, no IMMUTABLE — PostgreSQL rechaza su uso en
-- predicados de índice. El filtro dinámico se aplica en los queries
-- de Django: Activity.objects.filter(closes_at__gt=timezone.now())
CREATE INDEX idx_activity_calendar ON activity(institution_id, closes_at);


-- ============================================================
-- 22. LMS — RECURSOS DE ACTIVIDAD
-- ============================================================

CREATE TABLE activity_resource (
    id          UUID          PRIMARY KEY DEFAULT uuid_generate_v4(),
    activity_id UUID          NOT NULL REFERENCES activity(id) ON DELETE CASCADE,
    type        resource_type NOT NULL,
    label       VARCHAR(200),
    url         TEXT          NOT NULL,
    created_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_resource_activity ON activity_resource(activity_id);


-- ============================================================
-- 23. LMS — FORMULARIOS
-- ============================================================

CREATE TABLE form (
    id             UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    activity_id    UUID        NOT NULL UNIQUE REFERENCES activity(id) ON DELETE CASCADE,
    time_limit_min SMALLINT,
    shuffle_q      BOOLEAN     NOT NULL DEFAULT FALSE,
    shuffle_a      BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


CREATE TABLE form_question (
    id          UUID         PRIMARY KEY DEFAULT uuid_generate_v4(),
    form_id     UUID         NOT NULL REFERENCES form(id) ON DELETE CASCADE,
    order_index SMALLINT     NOT NULL DEFAULT 0,
    question    TEXT         NOT NULL,
    points      NUMERIC(5,2) NOT NULL DEFAULT 1,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    UNIQUE (form_id, order_index)
);

CREATE INDEX idx_form_question_form ON form_question(form_id);


CREATE TABLE form_option (
    id          UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    question_id UUID        NOT NULL REFERENCES form_question(id) ON DELETE CASCADE,
    order_index SMALLINT    NOT NULL DEFAULT 0,
    text        TEXT        NOT NULL,
    is_correct  BOOLEAN     NOT NULL DEFAULT FALSE,

    UNIQUE (question_id, order_index)
);

CREATE INDEX idx_form_option_question ON form_option(question_id);


-- ============================================================
-- 24. LMS — FOROS
-- ============================================================

CREATE TABLE forum (
    id          UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    activity_id UUID        NOT NULL UNIQUE REFERENCES activity(id) ON DELETE CASCADE,
    type        forum_type  NOT NULL DEFAULT 'GRADED',
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


CREATE TABLE forum_post (
    id         UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    forum_id   UUID        NOT NULL REFERENCES forum(id) ON DELETE CASCADE,
    author_id  UUID        NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    parent_id  UUID        REFERENCES forum_post(id) ON DELETE CASCADE,
    body       TEXT        NOT NULL,
    is_deleted BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_forum_post_forum  ON forum_post(forum_id);
CREATE INDEX idx_forum_post_author ON forum_post(author_id);
CREATE INDEX idx_forum_post_parent ON forum_post(parent_id);


-- ============================================================
-- 25. LMS — ENTREGAS DE ESTUDIANTES
-- ============================================================

CREATE TABLE submission (
    id             UUID              PRIMARY KEY DEFAULT uuid_generate_v4(),
    activity_id    UUID              NOT NULL REFERENCES activity(id) ON DELETE CASCADE,
    student_id     UUID              NOT NULL REFERENCES student(user_id) ON DELETE CASCADE,
    institution_id UUID              NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    status         submission_status NOT NULL DEFAULT 'PENDING',
    submitted_at   TIMESTAMPTZ,
    body_text      TEXT,
    file_url       TEXT,
    score          NUMERIC(6,2),
    graded_by      UUID              REFERENCES "user"(id),
    graded_at      TIMESTAMPTZ,
    observations   TEXT,
    auto_score     NUMERIC(6,2),
    created_at     TIMESTAMPTZ       NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMPTZ       NOT NULL DEFAULT NOW(),

    UNIQUE (activity_id, student_id),
    CONSTRAINT chk_submission_score CHECK (score IS NULL OR score >= 0)
);

CREATE INDEX idx_submission_activity ON submission(activity_id);
CREATE INDEX idx_submission_student  ON submission(student_id);
CREATE INDEX idx_submission_status   ON submission(status);
CREATE INDEX idx_submission_missing  ON submission(activity_id, status)
    WHERE status = 'MISSING';


-- ============================================================
-- 26. LMS — RESPUESTAS DE FORMULARIO
-- ============================================================

CREATE TABLE form_response (
    id              UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
    submission_id   UUID        NOT NULL REFERENCES submission(id) ON DELETE CASCADE,
    question_id     UUID        NOT NULL REFERENCES form_question(id) ON DELETE CASCADE,
    selected_option UUID        NOT NULL REFERENCES form_option(id) ON DELETE CASCADE,
    is_correct      BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (submission_id, question_id)
);

CREATE INDEX idx_form_response_submission ON form_response(submission_id);


-- ============================================================
-- 27. LMS — ESTADO DEL ESTUDIANTE EN EL CURSO
-- ============================================================

CREATE TABLE student_course_status (
    id                UUID          PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id        UUID          NOT NULL REFERENCES student(user_id) ON DELETE CASCADE,
    course_id         UUID          NOT NULL REFERENCES course(id) ON DELETE CASCADE,
    institution_id    UUID          NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    missing_count     SMALLINT      NOT NULL DEFAULT 0,
    status            course_status NOT NULL DEFAULT 'ACTIVE',
    status_changed_at TIMESTAMPTZ,
    created_at        TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMPTZ   NOT NULL DEFAULT NOW(),

    UNIQUE (student_id, course_id)
);

CREATE INDEX idx_scs_student ON student_course_status(student_id);
CREATE INDEX idx_scs_course  ON student_course_status(course_id);
CREATE INDEX idx_scs_status  ON student_course_status(status)
    WHERE status IN ('AT_RISK', 'FAILED');


-- ============================================================
-- 28. CALENDARIO INSTITUCIONAL
-- ============================================================

CREATE TABLE calendar_event (
    id                UUID                PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id    UUID                NOT NULL REFERENCES institution(id) ON DELETE CASCADE,
    created_by        UUID                REFERENCES "user"(id) ON DELETE SET NULL,
    title             VARCHAR(200)        NOT NULL,
    description       TEXT,
    type              calendar_event_type NOT NULL,
    audience          calendar_audience   NOT NULL DEFAULT 'ALL',
    audience_grade_id UUID                REFERENCES grade(id) ON DELETE CASCADE,
    audience_group_id UUID                REFERENCES "group"(id) ON DELETE CASCADE,
    audience_role     user_role,
    starts_at         TIMESTAMPTZ         NOT NULL,
    ends_at           TIMESTAMPTZ,
    created_at        TIMESTAMPTZ         NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_event_dates CHECK (ends_at IS NULL OR starts_at <= ends_at),
    CONSTRAINT chk_audience_consistency CHECK (
        (audience = 'ALL'   AND audience_grade_id IS NULL AND audience_group_id IS NULL AND audience_role IS NULL) OR
        (audience = 'GRADE' AND audience_grade_id IS NOT NULL) OR
        (audience = 'GROUP' AND audience_group_id IS NOT NULL) OR
        (audience = 'ROLE'  AND audience_role IS NOT NULL)
    )
);

CREATE INDEX idx_cal_event_institution ON calendar_event(institution_id);
CREATE INDEX idx_cal_event_starts      ON calendar_event(institution_id, starts_at);


-- ============================================================
-- 29. VISTAS DE ANALÍTICA
-- ============================================================

CREATE VIEW v_student_avg AS
SELECT
    gr.student_id,
    gr.academic_period_id,
    gr.institution_id,
    ROUND(AVG(gr.score), 2) AS average,
    COUNT(gr.id)            AS total_courses,
    SUM(CASE
        WHEN gr.score >= i.grading_min + ((i.grading_max - i.grading_min) * 0.6)
        THEN 1 ELSE 0
    END)                    AS passed_courses
FROM grade_record gr
JOIN institution i ON i.id = gr.institution_id
GROUP BY gr.student_id, gr.academic_period_id, gr.institution_id;


CREATE VIEW v_group_avg AS
SELECT
    s.group_id,
    gr.academic_period_id,
    gr.institution_id,
    ROUND(AVG(gr.score), 2)           AS average,
    COUNT(DISTINCT gr.student_id)     AS total_students,
    ROUND(
        100.0 * SUM(CASE
            WHEN gr.score >= i.grading_min + ((i.grading_max - i.grading_min) * 0.6)
            THEN 1 ELSE 0
        END) / NULLIF(COUNT(gr.id), 0),
        1
    )                                 AS pass_rate_pct
FROM grade_record gr
JOIN student s     ON s.user_id = gr.student_id
JOIN institution i ON i.id = gr.institution_id
GROUP BY s.group_id, gr.academic_period_id, gr.institution_id;


CREATE VIEW v_teacher_avg AS
SELECT
    c.teacher_id,
    gr.academic_period_id,
    gr.institution_id,
    ROUND(AVG(gr.score), 2) AS average,
    COUNT(DISTINCT c.id)    AS total_courses
FROM grade_record gr
JOIN course c ON c.id = gr.course_id
GROUP BY c.teacher_id, gr.academic_period_id, gr.institution_id;


CREATE VIEW v_student_ranking AS
SELECT
    gr.institution_id,
    gr.academic_period_id,
    gr.student_id,
    u.name                  AS student_name,
    ROUND(AVG(gr.score), 2) AS average,
    RANK() OVER (
        PARTITION BY gr.institution_id, gr.academic_period_id
        ORDER BY AVG(gr.score) DESC
    )                       AS rank
FROM grade_record gr
JOIN "user" u ON u.id = gr.student_id
GROUP BY gr.institution_id, gr.academic_period_id, gr.student_id, u.name;


CREATE VIEW v_user_institutions AS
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


CREATE VIEW v_direct_messages_visible AS
SELECT id, conversation_id, sender_id, body,
       is_deleted, edited_at, sent_at, expires_at
FROM direct_message
WHERE expires_at > NOW();


CREATE VIEW v_channel_messages_visible AS
SELECT id, channel_id, sender_id, body,
       is_deleted, deleted_by, edited_at, sent_at
FROM channel_message;


CREATE VIEW v_student_calendar AS
    SELECT
        a.id                AS event_id,
        'ACTIVITY'          AS event_source,
        a.institution_id,
        s.user_id           AS student_id,
        cw.course_id,
        a.title,
        a.type::TEXT        AS event_type,
        a.opens_at          AS starts_at,
        a.closes_at         AS ends_at,
        sub.status          AS submission_status,
        a.is_graded
    FROM activity a
    JOIN course_week cw ON cw.id = a.course_week_id
    JOIN student s      ON s.group_id = (
        SELECT group_id FROM course WHERE id = cw.course_id
    )
    LEFT JOIN submission sub
        ON sub.activity_id = a.id AND sub.student_id = s.user_id
    WHERE cw.is_enabled = TRUE

    UNION ALL

    SELECT
        ce.id               AS event_id,
        'CALENDAR'          AS event_source,
        ce.institution_id,
        NULL                AS student_id,
        NULL                AS course_id,
        ce.title,
        ce.type::TEXT       AS event_type,
        ce.starts_at,
        ce.ends_at,
        NULL                AS submission_status,
        FALSE               AS is_graded
    FROM calendar_event ce
    WHERE ce.audience = 'ALL';


CREATE VIEW v_upcoming_deadlines AS
SELECT
    a.id            AS activity_id,
    a.course_id,
    a.title,
    a.type,
    a.closes_at,
    a.institution_id,
    s.user_id       AS student_id,
    sub.status      AS submission_status
FROM activity a
JOIN course_week cw ON cw.id = a.course_week_id
JOIN student s      ON s.group_id = (
    SELECT group_id FROM course WHERE id = a.course_id
)
LEFT JOIN submission sub
    ON sub.activity_id = a.id AND sub.student_id = s.user_id
WHERE cw.is_enabled = TRUE
  AND a.closes_at BETWEEN NOW() AND NOW() + INTERVAL '7 days'
  AND (sub.status IS NULL OR sub.status = 'PENDING')
ORDER BY a.closes_at ASC;


-- ============================================================
-- 30. TRIGGERS — TIMESTAMPS AUTOMÁTICOS
-- ============================================================

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_institution_updated_at
    BEFORE UPDATE ON institution
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_user_updated_at
    BEFORE UPDATE ON "user"
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_grade_record_updated_at
    BEFORE UPDATE ON grade_record
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_course_week_updated_at
    BEFORE UPDATE ON course_week
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_activity_updated_at
    BEFORE UPDATE ON activity
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_submission_updated_at
    BEFORE UPDATE ON submission
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_student_course_status_updated_at
    BEFORE UPDATE ON student_course_status
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_academic_config_updated_at
    BEFORE UPDATE ON academic_config
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();


-- ============================================================
-- 31. TRIGGER — expires_at en direct_message (CORRECCIÓN 3)
--
-- Reemplaza la columna GENERATED ALWAYS eliminada.
-- Se ejecuta BEFORE INSERT para que expires_at quede poblado
-- con sent_at + 15 días antes de que el registro se escriba.
-- ============================================================

CREATE OR REPLACE FUNCTION set_dm_expires_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.expires_at := NEW.sent_at + INTERVAL '15 days';
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_set_dm_expires_at
    BEFORE INSERT ON direct_message
    FOR EACH ROW EXECUTE FUNCTION set_dm_expires_at();


-- ============================================================
-- 32. TRIGGERS — VALIDACIONES DE NEGOCIO
-- ============================================================

-- Validar score dentro del rango de la institución
CREATE OR REPLACE FUNCTION validate_score()
RETURNS TRIGGER AS $$
DECLARE
    v_min NUMERIC;
    v_max NUMERIC;
BEGIN
    SELECT grading_min, grading_max INTO v_min, v_max
    FROM institution WHERE id = NEW.institution_id;

    IF NEW.score < v_min OR NEW.score > v_max THEN
        RAISE EXCEPTION 'Score % fuera del rango permitido [%, %]',
            NEW.score, v_min, v_max;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_score
    BEFORE INSERT OR UPDATE ON grade_record
    FOR EACH ROW EXECUTE FUNCTION validate_score();


-- Validar 2FA obligatorio para roles altos
CREATE OR REPLACE FUNCTION validate_2fa_staff()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.role IN ('RECTOR','ADMIN','DIRECTOR') THEN
        IF NOT EXISTS (
            SELECT 1 FROM "user"
            WHERE id = NEW.user_id AND requires_2fa = TRUE
        ) THEN
            RAISE EXCEPTION '2FA obligatorio para el rol %', NEW.role;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_2fa_staff
    BEFORE INSERT OR UPDATE ON staff_membership
    FOR EACH ROW EXECUTE FUNCTION validate_2fa_staff();


-- Validar misma institución en conversación
CREATE OR REPLACE FUNCTION validate_same_institution_chat()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM v_user_institutions a
        JOIN v_user_institutions b ON a.institution_id = b.institution_id
        WHERE a.user_id = NEW.user_a
          AND b.user_id = NEW.user_b
          AND a.institution_id = NEW.institution_id
    ) THEN
        RAISE EXCEPTION 'Ambos usuarios deben pertenecer a la misma institución';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_chat_institution
    BEFORE INSERT ON conversation
    FOR EACH ROW EXECUTE FUNCTION validate_same_institution_chat();


-- Solo el docente asignado puede crear el canal
CREATE OR REPLACE FUNCTION validate_channel_creator()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM course
        WHERE id = NEW.course_id AND teacher_id = NEW.created_by
    ) THEN
        RAISE EXCEPTION 'Solo el docente asignado puede crear el canal';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_channel_creator
    BEFORE INSERT ON channel
    FOR EACH ROW EXECUTE FUNCTION validate_channel_creator();


-- Sender debe ser miembro del canal
CREATE OR REPLACE FUNCTION validate_channel_message_sender()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM channel_member
        WHERE channel_id = NEW.channel_id AND user_id = NEW.sender_id
    ) THEN
        RAISE EXCEPTION 'El usuario no pertenece a este canal';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_channel_sender
    BEFORE INSERT ON channel_message
    FOR EACH ROW EXECUTE FUNCTION validate_channel_message_sender();


-- Auto-poblar miembros al crear canal
CREATE OR REPLACE FUNCTION populate_channel_members()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO channel_member(channel_id, user_id)
    VALUES (NEW.id, NEW.created_by)
    ON CONFLICT DO NOTHING;

    INSERT INTO channel_member(channel_id, user_id)
    SELECT NEW.id, s.user_id
    FROM course c
    JOIN student s ON s.group_id = c.group_id
    WHERE c.id = NEW.course_id
    ON CONFLICT DO NOTHING;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_populate_channel_members
    AFTER INSERT ON channel
    FOR EACH ROW EXECUTE FUNCTION populate_channel_members();


-- Agregar nuevo estudiante a canales activos de su grupo
CREATE OR REPLACE FUNCTION add_student_to_group_channels()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO channel_member(channel_id, user_id)
    SELECT ch.id, NEW.user_id
    FROM channel ch
    JOIN course c ON c.id = ch.course_id
    WHERE c.group_id = NEW.group_id AND ch.is_active = TRUE
    ON CONFLICT DO NOTHING;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_student_to_channels
    AFTER INSERT ON student
    FOR EACH ROW EXECUTE FUNCTION add_student_to_group_channels();


-- ============================================================
-- 33. TRIGGERS — EDICIÓN Y BORRADO DE MENSAJES DIRECTOS
-- ============================================================

CREATE OR REPLACE FUNCTION validate_direct_message_update()
RETURNS TRIGGER AS $$
DECLARE
    v_body_changed BOOLEAN := (NEW.body IS DISTINCT FROM OLD.body);
    v_is_edit      BOOLEAN := (v_body_changed AND NOT NEW.is_deleted);
    v_is_delete    BOOLEAN := (NEW.is_deleted = TRUE AND OLD.is_deleted = FALSE);
    v_version      INTEGER;
BEGIN
    NEW.sender_id := OLD.sender_id;

    IF OLD.is_deleted = TRUE THEN
        RETURN OLD;
    END IF;

    IF NOT v_body_changed AND NOT v_is_delete THEN
        RAISE EXCEPTION 'No hay cambios válidos en la operación';
    END IF;

    IF v_is_edit AND v_is_delete THEN
        RAISE EXCEPTION 'No se puede editar y eliminar en la misma operación';
    END IF;

    IF v_is_edit THEN
        IF NEW.edited_by IS NULL THEN
            RAISE EXCEPTION 'edited_by es requerido para editar';
        END IF;
        IF NEW.edited_by <> OLD.sender_id THEN
            RAISE EXCEPTION 'Solo el autor puede editar este mensaje';
        END IF;
        IF OLD.sent_at < NOW() - INTERVAL '30 minutes' THEN
            RAISE EXCEPTION 'El mensaje ya no puede editarse (límite: 30 minutos)';
        END IF;

        IF OLD.original_body IS NULL THEN
            NEW.original_body := OLD.body;
        END IF;
        NEW.edited_at := NOW();

        SELECT COALESCE(MAX(version), 0) + 1 INTO v_version
        FROM message_edit_history WHERE message_id = OLD.id;

        INSERT INTO message_edit_history
            (message_id, context, action, acted_by, body_before, body_after, version)
        VALUES (OLD.id, 'direct', 'edit', NEW.edited_by, OLD.body, NEW.body, v_version);
    END IF;

    IF v_is_delete THEN
        IF NEW.deleted_by IS NULL THEN
            RAISE EXCEPTION 'deleted_by es requerido al eliminar';
        END IF;
        IF NEW.deleted_by <> OLD.sender_id THEN
            RAISE EXCEPTION 'Solo el autor puede eliminar este mensaje';
        END IF;
        IF OLD.sent_at < NOW() - INTERVAL '30 minutes' THEN
            RAISE EXCEPTION 'El mensaje ya no puede eliminarse (límite: 30 minutos)';
        END IF;

        INSERT INTO message_edit_history
            (message_id, context, action, acted_by, body_before, body_after, version)
        VALUES (OLD.id, 'direct', 'delete', NEW.deleted_by, OLD.body, NULL, 0);

        NEW.deleted_at := NOW();
        NEW.body       := '[mensaje eliminado]';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_dm_update
    BEFORE UPDATE ON direct_message
    FOR EACH ROW EXECUTE FUNCTION validate_direct_message_update();


-- ============================================================
-- 34. TRIGGERS — EDICIÓN Y BORRADO DE MENSAJES DE CANAL
-- ============================================================

CREATE OR REPLACE FUNCTION validate_channel_message_update()
RETURNS TRIGGER AS $$
DECLARE
    v_body_changed BOOLEAN := (NEW.body IS DISTINCT FROM OLD.body);
    v_is_edit      BOOLEAN := (v_body_changed AND NOT NEW.is_deleted);
    v_is_delete    BOOLEAN := (NEW.is_deleted = TRUE AND OLD.is_deleted = FALSE);
    v_deleter      UUID    := NEW.deleted_by;
    v_is_teacher   BOOLEAN := FALSE;
    v_version      INTEGER;
BEGIN
    NEW.sender_id := OLD.sender_id;

    IF OLD.is_deleted = TRUE THEN
        RETURN OLD;
    END IF;

    IF NOT v_body_changed AND NOT v_is_delete THEN
        RAISE EXCEPTION 'No hay cambios válidos en la operación';
    END IF;

    IF v_is_edit AND v_is_delete THEN
        RAISE EXCEPTION 'No se puede editar y eliminar en la misma operación';
    END IF;

    IF v_is_edit THEN
        IF NEW.edited_by IS NULL THEN
            RAISE EXCEPTION 'edited_by es requerido para editar';
        END IF;
        IF NEW.edited_by <> OLD.sender_id THEN
            RAISE EXCEPTION 'Solo el autor puede editar este mensaje';
        END IF;
        IF NOT EXISTS (
            SELECT 1 FROM channel_member
            WHERE channel_id = OLD.channel_id AND user_id = NEW.edited_by
        ) THEN
            RAISE EXCEPTION 'El editor no pertenece a este canal';
        END IF;
        IF OLD.sent_at < NOW() - INTERVAL '30 minutes' THEN
            RAISE EXCEPTION 'El mensaje ya no puede editarse (límite: 30 minutos)';
        END IF;

        IF OLD.original_body IS NULL THEN
            NEW.original_body := OLD.body;
        END IF;
        NEW.edited_at := NOW();

        SELECT COALESCE(MAX(version), 0) + 1 INTO v_version
        FROM message_edit_history WHERE message_id = OLD.id;

        INSERT INTO message_edit_history
            (message_id, context, action, acted_by, body_before, body_after, version)
        VALUES (OLD.id, 'channel', 'edit', NEW.edited_by, OLD.body, NEW.body, v_version);
    END IF;

    IF v_is_delete THEN
        IF v_deleter IS NULL THEN
            RAISE EXCEPTION 'deleted_by es requerido al eliminar';
        END IF;

        SELECT EXISTS (
            SELECT 1 FROM channel ch
            JOIN course c ON c.id = ch.course_id
            WHERE ch.id = OLD.channel_id AND c.teacher_id = v_deleter
        ) INTO v_is_teacher;

        IF v_is_teacher THEN
            INSERT INTO message_edit_history
                (message_id, context, action, acted_by, body_before, body_after, version)
            VALUES (OLD.id, 'channel', 'delete', v_deleter, OLD.body, NULL, 0);

            NEW.deleted_at := NOW();
            NEW.body       := '[mensaje eliminado]';
            RETURN NEW;
        END IF;

        IF NOT EXISTS (
            SELECT 1 FROM channel_member
            WHERE channel_id = OLD.channel_id AND user_id = v_deleter
        ) THEN
            RAISE EXCEPTION 'El usuario no pertenece a este canal';
        END IF;
        IF v_deleter <> OLD.sender_id THEN
            RAISE EXCEPTION 'No tienes permiso para eliminar este mensaje';
        END IF;
        IF OLD.sent_at < NOW() - INTERVAL '30 minutes' THEN
            RAISE EXCEPTION 'El mensaje ya no puede eliminarse (límite: 30 minutos)';
        END IF;

        INSERT INTO message_edit_history
            (message_id, context, action, acted_by, body_before, body_after, version)
        VALUES (OLD.id, 'channel', 'delete', v_deleter, OLD.body, NULL, 0);

        NEW.deleted_at := NOW();
        NEW.body       := '[mensaje eliminado]';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_cm_update
    BEFORE UPDATE ON channel_message
    FOR EACH ROW EXECUTE FUNCTION validate_channel_message_update();


-- ============================================================
-- 35. TRIGGERS — LMS: CALIFICACIÓN AUTOMÁTICA DE FORMULARIOS
-- ============================================================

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

CREATE TRIGGER trg_mark_correct_answer
    BEFORE INSERT ON form_response
    FOR EACH ROW EXECUTE FUNCTION mark_correct_form_answer();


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

CREATE TRIGGER trg_update_form_score
    AFTER INSERT ON form_response
    FOR EACH ROW EXECUTE FUNCTION update_form_auto_score();


-- ============================================================
-- 36. TRIGGER — LMS: ACTUALIZAR student_course_status
--     Ejecutado al cambiar status de una submission
-- ============================================================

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

CREATE TRIGGER trg_update_course_status
    AFTER INSERT OR UPDATE ON submission
    FOR EACH ROW EXECUTE FUNCTION update_student_course_status();


-- ============================================================
-- ACTUALIZACIONES v1.2.0 — sincronización con los modelos
-- (copia de sql/2026-10-09_sync_schema_with_models.sql)
-- ============================================================

-- Sincroniza la base con los modelos Django (managed=False).
-- Estas tablas/columnas existían en producción pero no en schema.sql, por lo que
-- una base creada desde schema.sql (por ejemplo la del CI) no podía servir los tests.
-- Idempotente: se puede aplicar sobre una base existente.

ALTER TABLE institution   ADD COLUMN IF NOT EXISTS enable_parents BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE form_question ADD COLUMN IF NOT EXISTS type VARCHAR(20) NOT NULL DEFAULT 'MULTIPLE';
ALTER TABLE form_question ADD COLUMN IF NOT EXISTS options_per_student SMALLINT;
ALTER TABLE form_response ADD COLUMN IF NOT EXISTS text_answer TEXT;
ALTER TABLE form_response ALTER COLUMN selected_option DROP NOT NULL;

-- Códigos OTP por correo (2FA)
CREATE TABLE IF NOT EXISTS email_otp (
    id         UUID         PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id    UUID         NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    code       VARCHAR(64)  NOT NULL,
    expires_at TIMESTAMPTZ  NOT NULL,
    used       BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_email_otp_user ON email_otp(user_id, used, expires_at);

-- Tokens de restablecimiento de contraseña
CREATE TABLE IF NOT EXISTS password_reset_token (
    id         UUID         PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id    UUID         NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    token      TEXT         NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ  NOT NULL,
    used       BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- Solicitudes de registro de colegios
CREATE TABLE IF NOT EXISTS institution_request (
    id                      UUID          PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_name        VARCHAR(200)  NOT NULL,
    nit                     VARCHAR(20)   NOT NULL UNIQUE,
    rector_name             VARCHAR(200)  NOT NULL,
    rector_email            VARCHAR(254)  NOT NULL UNIQUE,
    rector_phone            VARCHAR(20),
    city                    VARCHAR(100),
    country                 VARCHAR(100)  NOT NULL DEFAULT 'Colombia',
    logo_url                TEXT,
    primary_color           VARCHAR(7)    NOT NULL DEFAULT '#2E5E1E',
    secondary_color         VARCHAR(7)    NOT NULL DEFAULT '#C9A84C',
    grading_min             NUMERIC(5,2)  NOT NULL DEFAULT 0,
    grading_max             NUMERIC(5,2)  NOT NULL DEFAULT 5,
    period_mode             VARCHAR(20)   NOT NULL DEFAULT 'SEMESTER',
    weeks_per_period        SMALLINT      NOT NULL DEFAULT 16,
    min_graded_activities   SMALLINT      NOT NULL DEFAULT 3,
    activity_loss_threshold SMALLINT      NOT NULL DEFAULT 3,
    at_risk_threshold       SMALLINT      NOT NULL DEFAULT 2,
    status                  VARCHAR(20)   NOT NULL DEFAULT 'PENDING',
    rejection_reason        TEXT,
    reviewed_by             UUID          REFERENCES "user"(id) ON DELETE SET NULL,
    reviewed_at             TIMESTAMPTZ,
    enable_parents          BOOLEAN       NOT NULL DEFAULT FALSE,
    created_at              TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_institution_request_status ON institution_request(status);

-- Soporte técnico
CREATE TABLE IF NOT EXISTS support_ticket (
    id         UUID         PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id    UUID         REFERENCES "user"(id) ON DELETE SET NULL,
    name       VARCHAR(120) NOT NULL,
    email      VARCHAR(254) NOT NULL,
    subject    VARCHAR(200) NOT NULL,
    status     VARCHAR(20)  NOT NULL DEFAULT 'OPEN',
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS support_message (
    id          UUID         PRIMARY KEY DEFAULT uuid_generate_v4(),
    ticket_id   UUID         NOT NULL REFERENCES support_ticket(id) ON DELETE CASCADE,
    sender_name VARCHAR(120) NOT NULL,
    is_staff    BOOLEAN      NOT NULL DEFAULT FALSE,
    body        TEXT         NOT NULL,
    sent_at     TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_support_message_ticket ON support_message(ticket_id, sent_at);


-- ============================================================
-- FIN DEL SCHEMA — v1.2.0
-- 28 tablas · 9 vistas · 18 triggers · todos los ENUMs unificados
-- ============================================================