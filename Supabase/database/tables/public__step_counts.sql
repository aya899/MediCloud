-- =============================================================================
-- Table: public.step_counts
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.step_counts (
    id bigint GENERATED ALWAYS AS IDENTITY,
    device_id uuid NOT NULL,
    patient_id uuid NOT NULL,
    step_count integer DEFAULT 0 NOT NULL,
    recorded_date date DEFAULT CURRENT_DATE NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);