-- =============================================================================
-- Type: realtime.wal_rls
-- =============================================================================

CREATE TYPE realtime.wal_rls AS (
    wal jsonb,
    is_rls_enabled boolean,
    subscription_ids uuid[],
    errors text[]
);