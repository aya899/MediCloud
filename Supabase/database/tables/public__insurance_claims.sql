-- =============================================================================
-- Table: public.insurance_claims
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.insurance_claims (
    claim_id uuid DEFAULT gen_random_uuid() NOT NULL,
    claim_number text,
    procedure_name text,
    estimated_cost numeric,
    approval_status text,
    submission_date timestamp with time zone DEFAULT now(),
    patient_id uuid,
    reason_code text,
    created_at timestamp without time zone DEFAULT now()
);