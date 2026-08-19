-- =============================================================================
-- Table: public.doctor_complaints
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.doctor_complaints (
    id integer NOT NULL,
    com_doctor_id uuid,
    patient_id uuid,
    complaint_phone text,
    complaint_email text,
    created_at timestamp with time zone DEFAULT now()
);