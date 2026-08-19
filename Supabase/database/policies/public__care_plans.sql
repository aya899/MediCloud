-- =============================================================================
-- RLS Policies for: public.care_plans
-- =============================================================================

ALTER TABLE public.care_plans ENABLE ROW LEVEL SECURITY;

CREATE POLICY Doctors can update their plans
    ON public.care_plans
    AS PERMISSIVE
    FOR UPDATE
    TO PUBLIC
    USING (auth.uid() = doctor_id);

CREATE POLICY Doctors can view their created plans
    ON public.care_plans
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (auth.uid() = doctor_id);

CREATE POLICY Patients can view own care plans
    ON public.care_plans
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (auth.uid() = patient_id);