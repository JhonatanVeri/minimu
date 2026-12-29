-- Cambios de base para los hallazgos medios. Se puede ejecutar varias veces.

-- El código de verificación ahora se guarda como huella de 64 caracteres
ALTER TABLE email_otp ALTER COLUMN code TYPE VARCHAR(64);

-- Importaciones con algunas filas fallidas
ALTER TYPE import_status ADD VALUE IF NOT EXISTS 'PARTIAL';

-- Un solo período activo por institución: queda el más reciente
UPDATE academic_period p SET is_active = FALSE
 WHERE p.is_active AND EXISTS (
     SELECT 1 FROM academic_period q
      WHERE q.institution_id = p.institution_id AND q.is_active
        AND (q.year, q.number) > (p.year, p.number)
 );
CREATE UNIQUE INDEX IF NOT EXISTS ux_academic_period_active
    ON academic_period (institution_id) WHERE is_active;
