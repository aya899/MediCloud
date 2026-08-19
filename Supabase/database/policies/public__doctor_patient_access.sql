-- =============================================================================
-- RLS Policies for: public.doctor_patient_access
-- =============================================================================

ALTER TABLE public.doctor_patient_access ENABLE ROW LEVEL SECURITY;

CREATE POLICY doctor_delete_own_access
    ON public.doctor_patient_access
    AS PERMISSIVE
    FOR DELETE
    TO PUBLIC
    USING (auth.uid() = doctor_id);

CREATE POLICY doctor_insert_own_access
    ON public.doctor_patient_access
    AS PERMISSIVE
    FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = doctor_id);

CREATE POLICY doctor_view_own_access
    ON public.doctor_patient_access
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (auth.uid() = doctor_id);