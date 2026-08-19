-- =============================================================================
-- Type: public.device_status
-- =============================================================================

CREATE TYPE public.device_status AS ENUM (
    'online', 'offline', 'malfunction'
);