-- Migration: RLS Policies for SESSION table

-- Activer RLS
ALTER TABLE "session" ENABLE ROW LEVEL SECURITY;

-- Policy: SELECT - Un utilisateur peut voir uniquement ses propres sessions
DROP POLICY IF EXISTS session_select_own ON "session";
CREATE POLICY session_select_own ON "session"
    FOR SELECT
    TO authenticated
    USING ("userId" = auth.user_id());

-- Policy: DELETE - Un utilisateur peut supprimer ses propres sessions (logout)
DROP POLICY IF EXISTS session_delete_own ON "session";
CREATE POLICY session_delete_own ON "session"
    FOR DELETE
    TO authenticated
    USING ("userId" = auth.user_id());

COMMENT ON POLICY session_select_own ON "session" IS 'Permet à un utilisateur de voir ses sessions actives';
COMMENT ON POLICY session_delete_own ON "session" IS 'Permet à un utilisateur de supprimer ses sessions (logout)';
