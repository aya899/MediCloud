-- =============================================================================
-- Table: public.patient_insurance_coverage
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.patient_insurance_coverage (
    coverage_id integer NOT NULL,
    patient_id uuid,
    insurance_number text NOT NULL,
    subscriber_type text DEFAULT 'primary'::text,
    primary_subscriber_id uuid,
    coverage_start_date date DEFAULT CURRENT_DATE NOT NULL,
    coverage_end_date date,
    plan_type text DEFAULT 'standard'::text,
    employment_category text,
    is_active boolean DEFAULT true,
    is_verified boolean DEFAULT true,
    verified_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    provider_id integer
);