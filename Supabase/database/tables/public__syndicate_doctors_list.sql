-- =============================================================================
-- Table: public.syndicate_doctors_list
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.syndicate_doctors_list (
    syndicate_number text NOT NULL,
    full_name text NOT NULL,
    specialization text,
    status doctor_status DEFAULT 'active'::doctor_status,
    years_of_experience integer DEFAULT 0,
    performance_score numeric(3,2),
    org_id integer DEFAULT 3
);