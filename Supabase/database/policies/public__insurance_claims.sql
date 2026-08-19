-- =============================================================================
-- RLS Policies for: public.insurance_claims
-- =============================================================================

ALTER TABLE public.insurance_claims ENABLE ROW LEVEL SECURITY;

CREATE POLICY doctor_select_patient_claims
    ON public.insurance_claims
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM patients p
  WHERE p.id = insurance_claims.patient_id AND p.assigned_doctor_id = auth.uid())));

CREATE POLICY hospital_select_patient_claims
    ON public.insurance_claims
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM patients p
     JOIN hospitals h ON h.hospital_id = p.assigned_hospital_id
  WHERE p.id = insurance_claims.patient_id AND h.auth_id = auth.uid())));

CREATE POLICY hospital_update_patient_claims
    ON public.insurance_claims
    AS PERMISSIVE
    FOR UPDATE
    TO PUBLIC
    USING ((EXISTS ( SELECT 1
   FROM patients p
     JOIN hospitals h ON h.hospital_id = p.assigned_hospital_id
  WHERE p.id = insurance_claims.patient_id AND h.auth_id = auth.uid())));

CREATE POLICY patients_insert_own_claims
    ON public.insurance_claims
    AS PERMISSIVE
    FOR INSERT
    TO PUBLIC
    WITH CHECK (patient_id = auth.uid());

CREATE POLICY patients_select_own_claims
    ON public.insurance_claims
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (patient_id = auth.uid());

CREATE POLICY patients_update_own_pending_claims
    ON public.insurance_claims
    AS PERMISSIVE
    FOR UPDATE
    TO PUBLIC
    USING (patient_id = auth.uid() AND approval_status = 'pending'::text);