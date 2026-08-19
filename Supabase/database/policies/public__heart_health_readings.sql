-- =============================================================================
-- RLS Policies for: public.heart_health_readings
-- =============================================================================

ALTER TABLE public.heart_health_readings ENABLE ROW LEVEL SECURITY;

CREATE POLICY Emergency Heart Access Policy
    ON public.heart_health_readings
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM doctor_patient_access
  WHERE doctor_patient_access.doctor_id = auth.uid() AND doctor_patient_access.patient_id = heart_health_readings.patient_id AND doctor_patient_access.expires_at > now())) OR (EXISTS ( SELECT 1
   FROM patients
  WHERE patients.id = heart_health_readings.patient_id AND patients.assigned_doctor_id = auth.uid())) AND (reading_status = 'critical'::health_status OR reading_status = 'warning'::health_status) AND created_at >= (now() - '24:00:00'::interval));

CREATE POLICY Users can see their own heart readings
    ON public.heart_health_readings
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (auth.uid() = patient_id);