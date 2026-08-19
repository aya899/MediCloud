-- =============================================================================
-- Table: public.wearable_pairing_attempts
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.wearable_pairing_attempts (
    attempt_id uuid DEFAULT gen_random_uuid() NOT NULL,
    patient_id uuid NOT NULL,
    attempted_pin text NOT NULL,
    was_successful boolean DEFAULT false NOT NULL,
    attempted_at timestamp with time zone DEFAULT now() NOT NULL
);