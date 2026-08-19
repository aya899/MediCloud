-- =============================================================================
-- RLS Policies for: public.doctors
-- =============================================================================

ALTER TABLE public.doctors ENABLE ROW LEVEL SECURITY;

CREATE POLICY anyone_can_read_doctors
    ON public.doctors
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (true);

CREATE POLICY doctors_update_own_profile
    ON public.doctors
    AS PERMISSIVE
    FOR UPDATE
    TO authenticated
    USING (doctor_id = auth.uid())
    WITH CHECK (doctor_id = auth.uid());

CREATE POLICY hospitals_read_own_doctors
    ON public.doctors
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (hospital_id = auth.uid()::text);