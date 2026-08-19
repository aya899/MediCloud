-- =============================================================================
-- Type: net.http_method
-- =============================================================================

CREATE DOMAIN net.http_method
    AS text
    CONSTRAINT http_method_check CHECK (((VALUE ~~* 'get'::text) OR (VALUE ~~* 'post'::text) OR (VALUE ~~* 'delete'::text)));