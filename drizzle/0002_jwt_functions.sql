-- Migration: Setup JWT utility functions for PostgREST

-- Créer un schéma dédié pour les fonctions d'authentification
CREATE SCHEMA IF NOT EXISTS auth;

-- Fonction pour récupérer l'ID de l'utilisateur connecté depuis le JWT
CREATE OR REPLACE FUNCTION auth.user_id()
RETURNS TEXT AS $$
BEGIN
    RETURN COALESCE(
        current_setting('request.jwt.claims', true)::json->>'sub',
        current_setting('request.jwt.claims', true)::json->>'userId'
    );
EXCEPTION
    WHEN OTHERS THEN
        RETURN NULL;
END;
$$ LANGUAGE plpgsql STABLE SECURITY DEFINER;

-- Fonction pour récupérer l'email de l'utilisateur depuis le JWT
CREATE OR REPLACE FUNCTION auth.user_email()
RETURNS TEXT AS $$
BEGIN
    RETURN current_setting('request.jwt.claims', true)::json->>'email';
EXCEPTION
    WHEN OTHERS THEN
        RETURN NULL;
END;
$$ LANGUAGE plpgsql STABLE SECURITY DEFINER;

-- Fonction pour récupérer le rôle de l'utilisateur depuis le JWT
CREATE OR REPLACE FUNCTION auth.user_role()
RETURNS TEXT AS $$
BEGIN
    RETURN COALESCE(
        current_setting('request.jwt.claims', true)::json->>'role',
        'authenticated'
    );
EXCEPTION
    WHEN OTHERS THEN
        RETURN 'anon';
END;
$$ LANGUAGE plpgsql STABLE SECURITY DEFINER;

-- Fonction pour vérifier si l'utilisateur est authentifié
CREATE OR REPLACE FUNCTION auth.is_authenticated()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN auth.user_id() IS NOT NULL;
END;
$$ LANGUAGE plpgsql STABLE SECURITY DEFINER;

-- Fonction pour récupérer toutes les claims du JWT (debug)
CREATE OR REPLACE FUNCTION auth.jwt_claims()
RETURNS JSON AS $$
BEGIN
    RETURN current_setting('request.jwt.claims', true)::json;
EXCEPTION
    WHEN OTHERS THEN
        RETURN '{}'::json;
END;
$$ LANGUAGE plpgsql STABLE SECURITY DEFINER;

-- Accorder les permissions d'exécution
GRANT USAGE ON SCHEMA auth TO anon, authenticated;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA auth TO anon, authenticated;

COMMENT ON FUNCTION auth.user_id() IS 'Récupère l''ID de l''utilisateur connecté depuis le JWT';
COMMENT ON FUNCTION auth.user_email() IS 'Récupère l''email de l''utilisateur depuis le JWT';
COMMENT ON FUNCTION auth.user_role() IS 'Récupère le rôle de l''utilisateur depuis le JWT';
COMMENT ON FUNCTION auth.is_authenticated() IS 'Vérifie si l''utilisateur est authentifié';
COMMENT ON FUNCTION auth.jwt_claims() IS 'Récupère toutes les claims du JWT (pour debug)';
