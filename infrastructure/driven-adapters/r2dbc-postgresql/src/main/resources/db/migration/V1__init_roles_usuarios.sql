-- Habilita UUIDs (una sola vez por BD)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =========================
-- Tabla: rol
-- =========================
CREATE TABLE IF NOT EXISTS rol (
    id_rol          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre          VARCHAR(100) NOT NULL,
    descripcion     VARCHAR(255)
);

-- Nombre de rol único (evita duplicados tipo "ADMIN")
CREATE UNIQUE INDEX IF NOT EXISTS uk_rol_nombre ON rol (LOWER(nombre));

-- =========================
-- Tabla: usuario
-- =========================
CREATE TABLE IF NOT EXISTS usuario (
    id_usuario          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre              VARCHAR(120) NOT NULL,
    apellido            VARCHAR(120) NOT NULL,
    email               VARCHAR(180) NOT NULL,
    documento_identidad VARCHAR(60),
    telefono            VARCHAR(40),
    id_rol              UUID NOT NULL,
    salario_base        NUMERIC(15,2) NOT NULL
        CHECK (salario_base >= 0 AND salario_base <= 1500000000),
    creado_en           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Email único (criterio de aceptación)
CREATE UNIQUE INDEX IF NOT EXISTS uk_usuario_email ON usuario (LOWER(email));

-- FK → rol
ALTER TABLE usuario
    ADD CONSTRAINT fk_usuario_rol
    FOREIGN KEY (id_rol) REFERENCES rol (id_rol);

-- Índices de apoyo
CREATE INDEX IF NOT EXISTS ix_usuario_rol      ON usuario (id_rol);
CREATE INDEX IF NOT EXISTS ix_usuario_documento ON usuario (documento_identidad);

-- =========================
-- Datos semilla (opcional)
-- =========================
INSERT INTO rol (id_rol, nombre, descripcion) VALUES
    (uuid_generate_v4(), 'ADMIN',       'Administrador del sistema'),
    (uuid_generate_v4(), 'SOLICITANTE', 'Usuario solicitante de crédito')
ON CONFLICT DO NOTHING;
