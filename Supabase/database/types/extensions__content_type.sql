-- =============================================================================
-- Type: extensions.content_type
-- =============================================================================

CREATE DOMAIN extensions.content_type
    AS text
    CONSTRAINT content_type_check CHECK ((VALUE ~ '^\S+\/\S+'::text));