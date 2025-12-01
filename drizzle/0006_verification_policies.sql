-- Migration: RLS Policies for VERIFICATION table

-- Activer RLS
ALTER TABLE "verification" ENABLE ROW LEVEL SECURITY;

-- AUCUNE POLICY = Accès refusé par défaut (default-deny)
-- Cette table est sensible et ne doit être accessible que via Better Auth
-- Les tokens de vérification email ne doivent pas être exposés via PostgREST

COMMENT ON TABLE "verification" IS 'Table sensible : accès uniquement via Better Auth, jamais via PostgREST';
