-- =============================================================================
-- RLS Policies for: public.medical_diagnoses
-- =============================================================================

ALTER TABLE public.medical_diagnoses ENABLE ROW LEVEL SECURITY;

CREATE POLICY anyone_can_read_diagnoses
    ON public.medical_diagnoses
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (true);