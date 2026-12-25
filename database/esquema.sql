-- CMS Multipaís: esquema para un proyecto nuevo de Supabase.
-- Ejecútalo una vez en el SQL Editor.

CREATE TABLE roles (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre TEXT NOT NULL UNIQUE,
    descripcion TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE paises (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre TEXT NOT NULL,
    codigo TEXT NOT NULL UNIQUE,
    slug TEXT NOT NULL UNIQUE,
    estado TEXT NOT NULL DEFAULT 'activo',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE usuarios (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre TEXT NOT NULL,
    apellido TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    username TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    rol_id BIGINT NOT NULL REFERENCES roles(id),
    pais_id BIGINT REFERENCES paises(id),
    estado TEXT NOT NULL DEFAULT 'activo',
    ultimo_acceso TIMESTAMPTZ,
    pregunta_seguridad TEXT,
    respuesta_seguridad_hash TEXT,
    login_intentos INTEGER DEFAULT 0,
    login_bloqueado_hasta TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE noticias (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pais_id BIGINT NOT NULL REFERENCES paises(id),
    titulo TEXT NOT NULL,
    slug TEXT NOT NULL,
    resumen TEXT NOT NULL,
    contenido TEXT NOT NULL,
    imagen_principal_url TEXT,
    autor_id BIGINT NOT NULL REFERENCES usuarios(id),
    estado TEXT NOT NULL DEFAULT 'borrador' CHECK (estado IN ('borrador', 'publicado', 'despublicado')),
    fecha_publicacion TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE testimonios (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pais_id BIGINT NOT NULL REFERENCES paises(id),
    nombre TEXT NOT NULL,
    cargo TEXT,
    empresa TEXT,
    contenido TEXT NOT NULL,
    foto_url TEXT NOT NULL,
    instagram_url TEXT,
    facebook_url TEXT,
    estado TEXT NOT NULL DEFAULT 'borrador' CHECK (estado IN ('borrador', 'publicado', 'despublicado')),
    destacado BOOLEAN NOT NULL DEFAULT FALSE,
    autor_id BIGINT NOT NULL REFERENCES usuarios(id),
    fecha_publicacion TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE solicitudes_contacto (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pais_id BIGINT NOT NULL REFERENCES paises(id),
    nombre TEXT NOT NULL,
    correo TEXT NOT NULL,
    telefono TEXT NOT NULL,
    finalidad TEXT NOT NULL,
    mensaje TEXT,
    estado TEXT NOT NULL DEFAULT 'pendiente' CHECK (estado IN ('pendiente', 'en_proceso', 'gestionada', 'cerrada')),
    observaciones_admin TEXT,
    fecha_gestion TIMESTAMPTZ,
    gestionado_por BIGINT REFERENCES usuarios(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE archivos (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_archivo TEXT NOT NULL,
    url TEXT NOT NULL,
    tipo_archivo TEXT NOT NULL,
    modulo TEXT NOT NULL,
    referencia_id BIGINT,
    bucket TEXT NOT NULL DEFAULT 'cms-media',
    storage_path TEXT,
    subido_por BIGINT REFERENCES usuarios(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE bitacora_auditoria (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id BIGINT REFERENCES usuarios(id) ON DELETE SET NULL,
    accion TEXT NOT NULL,
    modulo TEXT NOT NULL,
    registro_id BIGINT,
    descripcion TEXT,
    ip TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX ON noticias (pais_id, estado);
CREATE INDEX ON testimonios (pais_id, estado);
CREATE INDEX ON solicitudes_contacto (pais_id, estado);
CREATE INDEX ON bitacora_auditoria (created_at DESC);

-- RLS sin políticas: nadie entra con la llave anónima; todo pasa por el backend.
ALTER TABLE roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE paises ENABLE ROW LEVEL SECURITY;
ALTER TABLE usuarios ENABLE ROW LEVEL SECURITY;
ALTER TABLE noticias ENABLE ROW LEVEL SECURITY;
ALTER TABLE testimonios ENABLE ROW LEVEL SECURITY;
ALTER TABLE solicitudes_contacto ENABLE ROW LEVEL SECURITY;
ALTER TABLE archivos ENABLE ROW LEVEL SECURITY;
ALTER TABLE bitacora_auditoria ENABLE ROW LEVEL SECURITY;

INSERT INTO roles (nombre, descripcion) VALUES
    ('superadmin', 'Administra todos los países'),
    ('admin_pais', 'Administra el contenido de su país'),
    ('editor', 'Crea y edita contenido de su país');

INSERT INTO paises (nombre, codigo, slug) VALUES
    ('Argentina', 'AR', 'argentina'),
    ('Chile', 'CL', 'chile'),
    ('Ecuador', 'EC', 'ecuador');

-- Imágenes del portal: lectura pública, escritura solo desde el backend.
INSERT INTO storage.buckets (id, name, public) VALUES ('cms-media', 'cms-media', TRUE)
ON CONFLICT (id) DO NOTHING;
