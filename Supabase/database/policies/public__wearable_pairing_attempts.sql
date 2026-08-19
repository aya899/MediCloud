-- =============================================================================
-- RLS Policies for: public.wearable_pairing_attempts
-- =============================================================================

ALTER TABLE public.wearable_pairing_attempts ENABLE ROW LEVEL SECURITY;

CREATE POLICY wearable_pairing_attempts_no_direct_write
    ON public.wearable_pairing_attempts
    AS PERMISSIVE
    FOR ALL
    TO authenticated
    USING (false)
    WITH CHECK (false);

CREATE POLICY wearable_pairing_attempts_select_own
    ON public.wearable_pairing_attempts
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (patient_id = auth.uid());