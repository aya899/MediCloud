-- =============================================================================
-- RLS Policies for: public.patients
-- =============================================================================

ALTER TABLE public.patients ENABLE ROW LEVEL SECURITY;

CREATE POLICY doctors_read_patients
    ON public.patients
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (assigned_doctor_id = auth.uid() OR (EXISTS ( SELECT 1
   FROM doctor_patient_access
  WHERE doctor_patient_access.doctor_id = auth.uid() AND doctor_patient_access.patient_id = patients.id AND doctor_patient_access.expires_at > now())));

CREATE POLICY hospitals_read_patients
    ON public.patients
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING ((assigned_hospital_id IN ( SELECT hospitals.hospital_id
   FROM hospitals
  WHERE hospitals.auth_id = auth.uid())));

CREATE POLICY patients_read_own
    ON public.patients
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (id = auth.uid());

CREATE POLICY patients_update_own
    ON public.patients
    AS PERMISSIVE
    FOR UPDATE
    TO authenticated
    USING (id = auth.uid())
    WITH CHECK (id = auth.uid());