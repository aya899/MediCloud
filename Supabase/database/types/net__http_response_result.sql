-- =============================================================================
-- Type: net.http_response_result
-- =============================================================================

CREATE TYPE net.http_response_result AS (
    status net.request_status,
    message text,
    response net.http_response
);