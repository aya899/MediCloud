-- =============================================================================
-- Type: public.doctor_status
-- =============================================================================

CREATE TYPE public.doctor_status AS ENUM (
    'active', 'suspended', 'under_investigation', 'retired'
);