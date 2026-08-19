-- =============================================================================
-- RLS Policies for: public.heart_rate_thresholds
-- =============================================================================

ALTER TABLE public.heart_rate_thresholds ENABLE ROW LEVEL SECURITY;

CREATE POLICY Anyone can read thresholds
    ON public.heart_rate_thresholds
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (true);