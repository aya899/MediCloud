-- =============================================================================
-- Type: auth.oauth_client_type
-- =============================================================================

CREATE TYPE auth.oauth_client_type AS ENUM (
    'public', 'confidential'
);