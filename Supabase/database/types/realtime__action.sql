-- =============================================================================
-- Type: realtime.action
-- =============================================================================

CREATE TYPE realtime.action AS ENUM (
    'INSERT', 'UPDATE', 'DELETE', 'TRUNCATE', 'ERROR'
);