-- =============================================================================
-- Table: public.care_plans
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.care_plans (
    id uuid DEFAULT uuid_generate_v4() NOT NULL,
    patient_id uuid NOT NULL,
    doctor_id uuid NOT NULL,
    pdf_url text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    is_acknowledged boolean DEFAULT false,
    acknowledged_at timestamp with time zone,
    status text DEFAULT 'active'::text
);