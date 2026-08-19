-- =============================================================================
-- Type: public.request_status
-- =============================================================================

CREATE TYPE public.request_status AS ENUM (
    'pending', 'processing', 'sent', 'rejected', 'cancelled', 'approved'
);