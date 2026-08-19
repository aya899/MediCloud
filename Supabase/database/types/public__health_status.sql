-- =============================================================================
-- Type: public.health_status
-- =============================================================================

CREATE TYPE public.health_status AS ENUM (
    'normal', 'warning', 'critical', 'calibrating', 'insufficient_data', 'unknown', 'acknowledged'
);