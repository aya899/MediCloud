-- =============================================================================
-- RLS Policies for: public.clinical_guidelines
-- =============================================================================

ALTER TABLE public.clinical_guidelines ENABLE ROW LEVEL SECURITY;

CREATE POLICY anyone_can_read_guidelines
    ON public.clinical_guidelines
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (true);