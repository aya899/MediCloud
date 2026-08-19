-- =============================================================================
-- RLS Policies for: public.hospitals
-- =============================================================================

ALTER TABLE public.hospitals ENABLE ROW LEVEL SECURITY;

CREATE POLICY anyone_can_read_hospitals
    ON public.hospitals
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (true);

CREATE POLICY hospitals_update_own
    ON public.hospitals
    AS PERMISSIVE
    FOR UPDATE
    TO authenticated
    USING (auth_id = auth.uid())
    WITH CHECK (auth_id = auth.uid());