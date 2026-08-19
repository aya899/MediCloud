-- =============================================================================
-- RLS Policies for: public.hospital_visits
-- =============================================================================

ALTER TABLE public.hospital_visits ENABLE ROW LEVEL SECURITY;

CREATE POLICY Enable read access for patients
    ON public.hospital_visits
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (auth.uid() = patient_id);

CREATE POLICY doctors_select_patient_visits
    ON public.hospital_visits
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (doctor_id = auth.uid() OR (EXISTS ( SELECT 1
   FROM doctor_patient_access dpa
  WHERE dpa.doctor_id = auth.uid() AND dpa.patient_id = hospital_visits.patient_id AND dpa.expires_at > now())));

CREATE POLICY hospitals_select_own_visits
    ON public.hospital_visits
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (hospital_id = (( SELECT h.hospital_id
   FROM hospitals h
  WHERE h.auth_id = auth.uid())));

CREATE POLICY hospitals_update_own_visits
    ON public.hospital_visits
    AS PERMISSIVE
    FOR UPDATE
    TO PUBLIC
    USING (hospital_id = (( SELECT h.hospital_id
   FROM hospitals h
  WHERE h.auth_id = auth.uid())));

CREATE POLICY patient reads own visits
    ON public.hospital_visits
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (patient_id = auth.uid());

CREATE POLICY patient_reads_own_visits
    ON public.hospital_visits
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (patient_id = auth.uid());

CREATE POLICY patients_select_own_visits
    ON public.hospital_visits
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (patient_id = auth.uid());