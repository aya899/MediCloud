-- =============================================================================
-- Table: public.medical_report_requests
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.medical_report_requests (
    request_id integer NOT NULL,
    patient_id uuid,
    hospital_id text,
    status request_status DEFAULT 'pending'::request_status,
    request_date timestamp with time zone DEFAULT now(),
    completion_date timestamp with time zone,
    doctor_id uuid,
    rejection_reason text,
    report_pdf_url text,
    report_content text,
    requester_type text DEFAULT 'doctor'::text NOT NULL
);