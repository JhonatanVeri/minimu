-- Preferencias de interfaz por usuario (idioma y tema) + avatar.
-- Idempotente: para bases ya creadas con una versión anterior de schema.sql.
ALTER TABLE "user" ADD COLUMN IF NOT EXISTS avatar   TEXT;
ALTER TABLE "user" ADD COLUMN IF NOT EXISTS language VARCHAR(5)  NOT NULL DEFAULT 'es'
    CHECK (language IN ('es','en','fr','pt'));
ALTER TABLE "user" ADD COLUMN IF NOT EXISTS theme    VARCHAR(10) NOT NULL DEFAULT 'system'
    CHECK (theme IN ('light','dark','system'));
