-- =============================================================================
-- Type: storage.buckettype
-- =============================================================================

CREATE TYPE storage.buckettype AS ENUM (
    'STANDARD', 'ANALYTICS', 'VECTOR'
);