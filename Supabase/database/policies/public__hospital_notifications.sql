-- =============================================================================
-- RLS Policies for: public.hospital_notifications
-- =============================================================================

ALTER TABLE public.hospital_notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY hospitals_read_own_notifications
    ON public.hospital_notifications
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING ((hospital_id IN ( SELECT hospitals.hospital_id
   FROM hospitals
  WHERE hospitals.auth_id = auth.uid())));

CREATE POLICY hospitals_see_own_notifications
    ON public.hospital_notifications
    AS PERMISSIVE
    FOR SELECT
    TO authenticated
    USING (hospital_id = auth.uid()::text);

CREATE POLICY hospitals_update_own_notifications
    ON public.hospital_notifications
    AS PERMISSIVE
    FOR UPDATE
    TO authenticated
    USING ((hospital_id IN ( SELECT hospitals.hospital_id
   FROM hospitals
  WHERE hospitals.auth_id = auth.uid())));