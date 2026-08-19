-- =============================================================================
-- RLS Policies for: public.lab_results
-- =============================================================================

ALTER TABLE public.lab_results ENABLE ROW LEVEL SECURITY;

CREATE POLICY doctor_select
    ON public.lab_results
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (auth.uid() = doctor_id);

CREATE POLICY patient_select
    ON public.lab_results
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (auth.uid() = patient_id);