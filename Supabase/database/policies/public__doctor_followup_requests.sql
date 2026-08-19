-- =============================================================================
-- RLS Policies for: public.doctor_followup_requests
-- =============================================================================

ALTER TABLE public.doctor_followup_requests ENABLE ROW LEVEL SECURITY;

CREATE POLICY patients_see_own_doctor_requests
    ON public.doctor_followup_requests
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (patient_id = auth.uid());