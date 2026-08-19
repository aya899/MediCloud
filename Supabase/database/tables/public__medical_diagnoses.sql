-- =============================================================================
-- Table: public.medical_diagnoses
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.medical_diagnoses (
    diagnosis_id integer NOT NULL,
    diagnosis_name text NOT NULL,
    severity severity_level NOT NULL,
    recommendation_text text NOT NULL
);