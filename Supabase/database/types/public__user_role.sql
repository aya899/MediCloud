-- =============================================================================
-- Type: public.user_role
-- =============================================================================

CREATE TYPE public.user_role AS ENUM (
    'Patient', 'Doctor', 'Hospital', 'doctor', 'patient', 'manager', 'Manager'
);