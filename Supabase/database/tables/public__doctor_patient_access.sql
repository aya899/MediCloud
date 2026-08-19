-- =============================================================================
-- Table: public.doctor_patient_access
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.doctor_patient_access (
    id uuid DEFAULT uuid_generate_v4() NOT NULL,
    doctor_id uuid,
    patient_id uuid,
    granted_at timestamp with time zone DEFAULT now(),
    expires_at timestamp with time zone DEFAULT (now() + '30 days'::interval)
);