-- =============================================================================
-- RLS Policies for: public.managers
-- =============================================================================

ALTER TABLE public.managers ENABLE ROW LEVEL SECURITY;

CREATE POLICY managers_select_own
    ON public.managers
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (manager_id = auth.uid());

CREATE POLICY managers_update_own
    ON public.managers
    AS PERMISSIVE
    FOR UPDATE
    TO authenticated
    USING (manager_id = auth.uid())
    WITH CHECK (manager_id = auth.uid());