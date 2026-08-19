-- =============================================================================
-- RLS Policies for: public.emergency_alerts
-- =============================================================================

ALTER TABLE public.emergency_alerts ENABLE ROW LEVEL SECURITY;

CREATE POLICY doctors_select_patient_emergency_alerts
    ON public.emergency_alerts
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM patients p
  WHERE p.id = emergency_alerts.patient_id AND p.assigned_doctor_id = auth.uid())) OR (EXISTS ( SELECT 1
   FROM doctor_patient_access dpa
  WHERE dpa.patient_id = emergency_alerts.patient_id AND dpa.doctor_id = auth.uid() AND dpa.expires_at > now())));

CREATE POLICY hospitals_select_patient_emergency_alerts
    ON public.emergency_alerts
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM patients p
     JOIN hospitals h ON h.hospital_id = p.assigned_hospital_id
  WHERE p.id = emergency_alerts.patient_id AND h.auth_id = auth.uid())));

CREATE POLICY patients view own alerts
    ON public.emergency_alerts
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (patient_id = auth.uid());

CREATE POLICY patients_select_own_emergency_alerts
    ON public.emergency_alerts
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (patient_id = auth.uid());

CREATE POLICY patients_update_own_emergency_alerts
    ON public.emergency_alerts
    AS PERMISSIVE
    FOR UPDATE
    TO PUBLIC
    USING (patient_id = auth.uid());