-- =============================================================================
-- Table: public.pin_attempt_logs
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.pin_attempt_logs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    doctor_id uuid NOT NULL,
    patient_id uuid NOT NULL,
    attempted_at timestamp with time zone DEFAULT now() NOT NULL
);