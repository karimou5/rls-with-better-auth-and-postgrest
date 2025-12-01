-- Migration: RLS Policies for USER table

-- Activer RLS
ALTER TABLE "user" ENABLE ROW LEVEL SECURITY;

-- Policy: SELECT - Un utilisateur peut voir uniquement son propre profil
DROP POLICY IF EXISTS user_select_own ON "user";
CREATE POLICY user_select_own ON "user"
    FOR SELECT
    TO authenticated
    USING (id = auth.user_id());

-- Policy: UPDATE - Un utilisateur peut modifier uniquement son propre profil
DROP POLICY IF EXISTS user_update_own ON "user";
CREATE POLICY user_update_own ON "user"
    FOR UPDATE
    TO authenticated
    USING (id = auth.user_id())
    WITH CHECK (id = auth.user_id());

COMMENT ON POLICY user_select_own ON "user" IS 'Permet à un utilisateur de voir son propre profil';
COMMENT ON POLICY user_update_own ON "user" IS 'Permet à un utilisateur de modifier son propre profil';
