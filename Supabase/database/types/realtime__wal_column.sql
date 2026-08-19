-- =============================================================================
-- Type: realtime.wal_column
-- =============================================================================

CREATE TYPE realtime.wal_column AS (
    name text,
    type_name text,
    type_oid oid,
    value jsonb,
    is_pkey boolean,
    is_selectable boolean
);