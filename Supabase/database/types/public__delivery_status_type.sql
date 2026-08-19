-- =============================================================================
-- Type: public.delivery_status_type
-- =============================================================================

CREATE TYPE public.delivery_status_type AS ENUM (
    'pending', 'sent', 'delivered', 'failed'
);