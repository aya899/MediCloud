-- =============================================================================
-- Type: extensions.http_response
-- =============================================================================

CREATE TYPE extensions.http_response AS (
    status integer,
    content_type character varying,
    headers http_header[],
    content character varying
);