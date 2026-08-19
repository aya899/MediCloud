-- =============================================================================
-- RLS Policies for: public.medical_report_requests
-- =============================================================================

ALTER TABLE public.medical_report_requests ENABLE ROW LEVEL SECURITY;

CREATE POLICY Doctors can insert requests
    ON public.medical_report_requests
    AS PERMISSIVE
    FOR INSERT
    TO PUBLIC
    WITH CHECK (auth.uid() = doctor_id AND requester_type = 'doctor'::text);

CREATE POLICY Doctors view own requests
    ON public.medical_report_requests
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (auth.uid() = doctor_id);

CREATE POLICY Hospital can update its requests
    ON public.medical_report_requests
    AS PERMISSIVE
    FOR UPDATE
    TO PUBLIC
    USING (auth.uid()::text = hospital_id);

CREATE POLICY Hospital views its requests
    ON public.medical_report_requests
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (auth.uid()::text = hospital_id);

CREATE POLICY Patients can insert requests
    ON public.medical_report_requests
    AS PERMISSIVE
    FOR INSERT
    TO PUBLIC
    WITH CHECK (auth.uid() = patient_id AND requester_type = 'patient'::text);