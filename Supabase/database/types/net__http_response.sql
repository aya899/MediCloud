-- =============================================================================
-- Type: net.http_response
-- =============================================================================

CREATE TYPE net.http_response AS (
    status_code integer,
    headers jsonb,
    body text
);