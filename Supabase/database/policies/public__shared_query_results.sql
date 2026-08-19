-- =============================================================================
-- RLS Policies for: public.shared_query_results
-- =============================================================================

ALTER TABLE public.shared_query_results ENABLE ROW LEVEL SECURITY;

CREATE POLICY sqr_manager_insert_own
    ON public.shared_query_results
    AS PERMISSIVE
    FOR INSERT
    TO authenticated
    WITH CHECK (manager_id = auth.uid() AND is_manager());

CREATE POLICY sqr_manager_select_own_sent
    ON public.shared_query_results
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (manager_id = auth.uid());

CREATE POLICY sqr_recipient_doctor
    ON public.shared_query_results
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (recipient_role = 'doctor'::text AND recipient_id = auth.uid()::text);

CREATE POLICY sqr_recipient_hospital
    ON public.shared_query_results
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (recipient_role = 'hospital'::text AND (recipient_id IN ( SELECT h.hospital_id
   FROM hospitals h
  WHERE h.auth_id = auth.uid())));

CREATE POLICY sqr_recipient_patient
    ON public.shared_query_results
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (recipient_role = 'patient'::text AND recipient_id = auth.uid()::text);

CREATE POLICY sqr_recipient_update_read
    ON public.shared_query_results
    AS PERMISSIVE
    FOR UPDATE
    TO authenticated
    USING (recipient_role = 'patient'::text AND recipient_id = auth.uid()::text OR recipient_role = 'doctor'::text AND recipient_id = auth.uid()::text OR recipient_role = 'hospital'::text AND (recipient_id IN ( SELECT h.hospital_id
   FROM hospitals h
  WHERE h.auth_id = auth.uid())))
    WITH CHECK (recipient_role = 'patient'::text AND recipient_id = auth.uid()::text OR recipient_role = 'doctor'::text AND recipient_id = auth.uid()::text OR recipient_role = 'hospital'::text AND (recipient_id IN ( SELECT h.hospital_id
   FROM hospitals h
  WHERE h.auth_id = auth.uid())));