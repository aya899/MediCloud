-- =============================================================================
-- Indexes for: auth.identities
-- =============================================================================

CREATE INDEX identities_email_idx ON auth.identities USING btree (email text_pattern_ops);

CREATE INDEX identities_user_id_idx ON auth.identities USING btree (user_id);