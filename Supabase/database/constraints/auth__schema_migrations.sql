-- =============================================================================
-- Constraints for: auth.schema_migrations
-- =============================================================================

ALTER TABLE auth.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);