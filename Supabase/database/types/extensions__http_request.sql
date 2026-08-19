-- =============================================================================
-- Type: extensions.http_request
-- =============================================================================

CREATE TYPE extensions.http_request AS (
    method http_method,
    uri character varying,
    headers http_header[],
    content_type character varying,
    content character varying
);