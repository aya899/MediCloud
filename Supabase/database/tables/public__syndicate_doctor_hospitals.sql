-- =============================================================================
-- Table: public.syndicate_doctor_hospitals
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.syndicate_doctor_hospitals (
    syndicate_number text NOT NULL,
    hospital_id text NOT NULL,
    is_primary boolean DEFAULT false,
    joined_at date DEFAULT CURRENT_DATE
);