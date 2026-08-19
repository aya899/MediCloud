-- =============================================================================
-- RLS Policies for: public.health_articles
-- =============================================================================

ALTER TABLE public.health_articles ENABLE ROW LEVEL SECURITY;

CREATE POLICY users view articles based on role
    ON public.health_articles
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING ((EXISTS ( SELECT 1
   FROM patients
  WHERE patients.id = auth.uid())) AND (target_audience = ANY (ARRAY['patient'::text, 'both'::text])) OR (EXISTS ( SELECT 1
   FROM doctors
  WHERE doctors.doctor_id = auth.uid())) AND (target_audience = ANY (ARRAY['doctor'::text, 'both'::text])));