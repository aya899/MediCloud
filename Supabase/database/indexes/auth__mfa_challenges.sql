-- =============================================================================
-- Indexes for: auth.mfa_challenges
-- =============================================================================

CREATE INDEX mfa_challenge_created_at_idx ON auth.mfa_challenges USING btree (created_at DESC);