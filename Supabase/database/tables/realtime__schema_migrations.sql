-- =============================================================================
-- Table: realtime.schema_migrations
-- =============================================================================

CREATE TABLE IF NOT EXISTS realtime.schema_migrations (
    version bigint NOT NULL,
    inserted_at timestamp(0) without time zone
);