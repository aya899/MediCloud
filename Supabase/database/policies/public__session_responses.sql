-- =============================================================================
-- RLS Policies for: public.session_responses
-- =============================================================================

ALTER TABLE public.session_responses ENABLE ROW LEVEL SECURITY;

CREATE POLICY Emergency Responses Access Policy
    ON public.session_responses
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM diagnostic_sessions ds
     LEFT JOIN doctor_patient_access dpa ON ds.patient_id = dpa.patient_id
  WHERE ds.session_id = session_responses.session_id AND (dpa.doctor_id = auth.uid() AND dpa.expires_at > now() OR ds.overall_severity = 'critical'::severity_level AND ds.completed_at >= (now() - '24:00:00'::interval) AND (EXISTS ( SELECT 1
           FROM patients p
          WHERE p.id = ds.patient_id AND p.assigned_doctor_id = auth.uid()))))));