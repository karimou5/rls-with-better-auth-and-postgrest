-- Migration: Setup PostgreSQL roles for PostgREST with RLS

-- Rôle anonyme (sans authentification)
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'anon') THEN
        CREATE ROLE anon NOLOGIN;
    END IF;
END
$$;

-- Rôle pour les utilisateurs authentifiés (avec JWT valide)
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'authenticated') THEN
        CREATE ROLE authenticated NOLOGIN;
    END IF;
END
$$;

-- Rôle authenticator (utilisé par PostgREST pour se connecter)
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'authenticator') THEN
        CREATE ROLE authenticator NOINHERIT LOGIN PASSWORD 'mysecretpassword';
    END IF;
END
$$;

-- L'authenticator peut devenir anon ou authenticated
GRANT anon TO authenticator;
GRANT authenticated TO authenticator;

-- Permissions sur le schéma public pour anon
GRANT USAGE ON SCHEMA public TO anon;

-- Permissions sur le schéma public pour authenticated
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO authenticated;

-- Permissions sur les séquences
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT USAGE ON SEQUENCES TO authenticated;

COMMENT ON ROLE authenticated IS 'Rôle pour les utilisateurs authentifiés via JWT';
COMMENT ON ROLE anon IS 'Rôle pour les requêtes anonymes (sans JWT)';
COMMENT ON ROLE authenticator IS 'Rôle de connexion PostgREST qui peut devenir anon ou authenticated';
