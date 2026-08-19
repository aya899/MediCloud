-- =============================================================================
-- Constraints for: auth.refresh_tokens
-- =============================================================================

ALTER TABLE auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_session_id_fkey FOREIGN KEY (session_id) REFERENCES auth.sessions(id) ON DELETE CASCADE;

ALTER TABLE auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);

ALTER TABLE auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_unique UNIQUE (token);