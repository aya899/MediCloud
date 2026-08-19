-- =============================================================================
-- Table: public.insurance_benefits
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.insurance_benefits (
    benefit_id integer NOT NULL,
    benefit_name text NOT NULL,
    benefit_category text NOT NULL,
    coverage_percentage numeric(5,2) DEFAULT 100.00,
    max_coverage_amount numeric(10,2),
    annual_limit numeric(10,2),
    waiting_period_days integer DEFAULT 0,
    requires_preauthorization boolean DEFAULT false,
    description text,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now(),
    external_id text,
    provider_id integer
);