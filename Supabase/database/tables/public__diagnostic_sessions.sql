-- =============================================================================
-- Table: public.diagnostic_sessions
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.diagnostic_sessions (
    session_id uuid DEFAULT gen_random_uuid() NOT NULL,
    patient_id uuid,
    status session_status DEFAULT 'in_progress'::session_status,
    overall_severity severity_level DEFAULT 'low'::severity_level,
    final_diagnosis_id integer,
    started_at timestamp with time zone DEFAULT now(),
    completed_at timestamp with time zone,
    probability_score double precision,
    trigger_source text DEFAULT 'manual'::text NOT NULL,
    trigger_reading_id bigint,
    doctor_decision text,
    doctor_notes text,
    symptoms_summary text
);