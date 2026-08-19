-- =============================================================================
-- RLS Policies for: public.doctor_notifications
-- =============================================================================

ALTER TABLE public.doctor_notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY Doctors can view their own notifications
    ON public.doctor_notifications
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (auth.uid() = doctor_id);

CREATE POLICY doctor can update own notifcations
    ON public.doctor_notifications
    AS PERMISSIVE
    FOR UPDATE
    TO authenticated
    USING (doctor_id = auth.uid());

CREATE POLICY doctor can view own notifications
    ON public.doctor_notifications
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (doctor_id = auth.uid());