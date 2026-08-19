-- =============================================================================
-- RLS Policies for: public.ambulance_dispatches
-- =============================================================================

ALTER TABLE public.ambulance_dispatches ENABLE ROW LEVEL SECURITY;

CREATE POLICY anon_select_by_tracking_token
    ON public.ambulance_dispatches
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (tracking_token IS NOT NULL);

CREATE POLICY doctors_select_patient_dispatches
    ON public.ambulance_dispatches
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM hospital_visits hv
  WHERE hv.visit_id = ambulance_dispatches.visit_id AND (hv.doctor_id = auth.uid() OR (EXISTS ( SELECT 1
           FROM doctor_patient_access dpa
          WHERE dpa.doctor_id = auth.uid() AND dpa.patient_id = hv.patient_id AND dpa.expires_at > now()))))));

CREATE POLICY hospitals_select_own_dispatches
    ON public.ambulance_dispatches
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM hospital_visits hv
  WHERE hv.visit_id = ambulance_dispatches.visit_id AND hv.hospital_id = (( SELECT h.hospital_id
           FROM hospitals h
          WHERE h.auth_id = auth.uid())))));

CREATE POLICY patients_select_own_dispatches
    ON public.ambulance_dispatches
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM hospital_visits hv
  WHERE hv.visit_id = ambulance_dispatches.visit_id AND hv.patient_id = auth.uid())));