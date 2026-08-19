-- =============================================================================
-- Type: public.session_status
-- =============================================================================

CREATE TYPE public.session_status AS ENUM (
    'in_progress', 'completed', 'emergency_stop', 'cancelled', 'awaiting_ai', 'declined'
);