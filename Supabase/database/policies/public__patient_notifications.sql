-- =============================================================================
-- RLS Policies for: public.patient_notifications
-- =============================================================================

ALTER TABLE public.patient_notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY patients_read_own_notifications
    ON public.patient_notifications
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (patient_id = auth.uid());

CREATE POLICY patients_update_own_notifications
    ON public.patient_notifications
    AS PERMISSIVE
    FOR UPDATE
    TO authenticated
    USING (patient_id = auth.uid());