-- =============================================================================
-- Constraints for: public.hospitals
-- =============================================================================

ALTER TABLE public.hospitals
    ADD CONSTRAINT hospitals_auth_id_fkey FOREIGN KEY (auth_id) REFERENCES auth.users(id);

ALTER TABLE public.hospitals
    ADD CONSTRAINT hospitals_org_id_fkey FOREIGN KEY (org_id) REFERENCES insurance_providers(id);

ALTER TABLE public.hospitals
    ADD CONSTRAINT hospitals_pkey PRIMARY KEY (hospital_id);