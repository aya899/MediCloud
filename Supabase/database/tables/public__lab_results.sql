-- =============================================================================
-- Table: public.lab_results
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.lab_results (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    patient_id uuid NOT NULL,
    hospital_id text NOT NULL,
    doctor_id uuid,
    test_type_id integer NOT NULL,
    pdf_url text NOT NULL,
    tested_at timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);