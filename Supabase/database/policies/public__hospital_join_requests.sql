-- =============================================================================
-- RLS Policies for: public.hospital_join_requests
-- =============================================================================

ALTER TABLE public.hospital_join_requests ENABLE ROW LEVEL SECURITY;

CREATE POLICY patients_see_own_hospital_requests
    ON public.hospital_join_requests
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (patient_id = auth.uid());