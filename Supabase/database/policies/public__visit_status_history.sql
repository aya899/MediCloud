-- =============================================================================
-- RLS Policies for: public.visit_status_history
-- =============================================================================

ALTER TABLE public.visit_status_history ENABLE ROW LEVEL SECURITY;

CREATE POLICY doctors_select_patient_visit_history
    ON public.visit_status_history
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM hospital_visits hv
  WHERE hv.visit_id = visit_status_history.visit_id AND (hv.doctor_id = auth.uid() OR (EXISTS ( SELECT 1
           FROM doctor_patient_access dpa
          WHERE dpa.doctor_id = auth.uid() AND dpa.patient_id = hv.patient_id AND dpa.expires_at > now()))))));

CREATE POLICY hospitals_select_own_visit_history
    ON public.visit_status_history
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM hospital_visits hv
  WHERE hv.visit_id = visit_status_history.visit_id AND hv.hospital_id = (( SELECT h.hospital_id
           FROM hospitals h
          WHERE h.auth_id = auth.uid())))));

CREATE POLICY patients_select_own_visit_history
    ON public.visit_status_history
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM hospital_visits hv
  WHERE hv.visit_id = visit_status_history.visit_id AND hv.patient_id = auth.uid())));