-- =============================================================================
-- Indexes for: auth.oauth_clients
-- =============================================================================

CREATE INDEX oauth_clients_deleted_at_idx ON auth.oauth_clients USING btree (deleted_at);