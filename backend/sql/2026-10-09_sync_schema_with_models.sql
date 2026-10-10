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
    code       VARCHAR(6)   NOT NULL,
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
