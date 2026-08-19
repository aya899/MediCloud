-- =============================================================================
-- Constraints for: auth.sessions
-- =============================================================================

ALTER TABLE auth.sessions
    ADD CONSTRAINT sessions_scopes_length CHECK (char_length(scopes) <= 4096);

ALTER TABLE auth.sessions
    ADD CONSTRAINT sessions_oauth_client_id_fkey FOREIGN KEY (oauth_client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;

ALTER TABLE auth.sessions
    ADD CONSTRAINT sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE auth.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);