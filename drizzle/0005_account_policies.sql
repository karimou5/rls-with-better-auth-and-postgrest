-- Migration: RLS Policies for ACCOUNT table

-- Activer RLS
ALTER TABLE "account" ENABLE ROW LEVEL SECURITY;

-- Policy: SELECT - Un utilisateur peut voir uniquement ses propres comptes liés (OAuth, etc.)
DROP POLICY IF EXISTS account_select_own ON "account";
CREATE POLICY account_select_own ON "account"
    FOR SELECT
    TO authenticated
    USING ("userId" = auth.user_id());

COMMENT ON POLICY account_select_own ON "account" IS 'Permet à un utilisateur de voir ses comptes OAuth liés';
