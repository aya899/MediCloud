-- =============================================================================
-- Type: auth.oauth_authorization_status
-- =============================================================================

CREATE TYPE auth.oauth_authorization_status AS ENUM (
    'pending', 'approved', 'denied', 'expired'
);