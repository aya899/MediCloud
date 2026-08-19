-- =============================================================================
-- Table: public.fall_events
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.fall_events (
    id bigint GENERATED ALWAYS AS IDENTITY,
    device_id uuid NOT NULL,
    patient_id uuid NOT NULL,
    impact_force_g double precision NOT NULL,
    detected_at timestamp with time zone DEFAULT now() NOT NULL,
    alert_created boolean DEFAULT false NOT NULL
);