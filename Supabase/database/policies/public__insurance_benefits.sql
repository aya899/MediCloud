-- =============================================================================
-- RLS Policies for: public.insurance_benefits
-- =============================================================================

ALTER TABLE public.insurance_benefits ENABLE ROW LEVEL SECURITY;

CREATE POLICY authenticated users view active benefits
    ON public.insurance_benefits
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (is_active = true);