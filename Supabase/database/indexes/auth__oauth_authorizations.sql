-- =============================================================================
-- Indexes for: auth.oauth_authorizations
-- =============================================================================

CREATE INDEX oauth_auth_pending_exp_idx ON auth.oauth_authorizations USING btree (expires_at) WHERE (status = 'pending'::auth.oauth_authorization_status);