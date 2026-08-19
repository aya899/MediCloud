-- =============================================================================
-- RLS Policies for: public.syndicate_doctors_list
-- =============================================================================

ALTER TABLE public.syndicate_doctors_list ENABLE ROW LEVEL SECURITY;

CREATE POLICY anyone_can_read_syndicate
    ON public.syndicate_doctors_list
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (true);