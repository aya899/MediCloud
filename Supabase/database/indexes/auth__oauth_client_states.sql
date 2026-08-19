-- =============================================================================
-- Indexes for: auth.oauth_client_states
-- =============================================================================

CREATE INDEX idx_oauth_client_states_created_at ON auth.oauth_client_states USING btree (created_at);