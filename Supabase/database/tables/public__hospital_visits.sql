-- =============================================================================
-- Table: public.hospital_visits
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.hospital_visits (
    visit_id uuid DEFAULT gen_random_uuid() NOT NULL,
    session_id uuid,
    trigger_reading_id bigint,
    patient_id uuid NOT NULL,
    hospital_id text NOT NULL,
    doctor_id uuid,
    status text DEFAULT 'ambulance_dispatched'::text NOT NULL,
    discharge_summary text,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);