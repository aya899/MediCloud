-- =============================================================================
-- RLS Policies for: public.patient_insurance_coverage
-- =============================================================================

ALTER TABLE public.patient_insurance_coverage ENABLE ROW LEVEL SECURITY;

CREATE POLICY patients view own coverage
    ON public.patient_insurance_coverage
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (patient_id = auth.uid() OR primary_subscriber_id = auth.uid());