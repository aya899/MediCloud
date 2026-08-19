-- =============================================================================
-- Type: public.severity_level
-- =============================================================================

CREATE TYPE public.severity_level AS ENUM (
    'low', 'medium', 'high', 'critical'
);