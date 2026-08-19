-- =============================================================================
-- RLS Policies for: public.insurance_providers
-- =============================================================================

ALTER TABLE public.insurance_providers ENABLE ROW LEVEL SECURITY;

CREATE POLICY Enable read access for all users
    ON public.insurance_providers
    AS PERMISSIVE
    FOR SELECT
    TO PUBLIC
    USING (true);

CREATE POLICY service role all insurance providers
    ON public.insurance_providers
    AS PERMISSIVE
    FOR ALL
    TO PUBLIC
    USING (true)
    WITH CHECK (true);