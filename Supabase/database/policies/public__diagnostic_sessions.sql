-- =============================================================================
-- RLS Policies for: public.diagnostic_sessions
-- =============================================================================

ALTER TABLE public.diagnostic_sessions ENABLE ROW LEVEL SECURITY;

CREATE POLICY Emergency Chatbot Access Policy
    ON public.diagnostic_sessions
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM doctor_patient_access
  WHERE doctor_patient_access.doctor_id = auth.uid() AND doctor_patient_access.patient_id = diagnostic_sessions.patient_id AND doctor_patient_access.expires_at > now())) OR (EXISTS ( SELECT 1
   FROM patients
  WHERE patients.id = diagnostic_sessions.patient_id AND patients.assigned_doctor_id = auth.uid())) AND overall_severity = 'critical'::severity_level AND completed_at >= (now() - '24:00:00'::interval));