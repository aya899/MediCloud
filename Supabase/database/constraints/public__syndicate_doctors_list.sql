-- =============================================================================
-- Constraints for: public.syndicate_doctors_list
-- =============================================================================

ALTER TABLE public.syndicate_doctors_list
    ADD CONSTRAINT syndicate_doctors_list_performance_score_check CHECK (performance_score >= 0::numeric AND performance_score <= 5::numeric);

ALTER TABLE public.syndicate_doctors_list
    ADD CONSTRAINT syndicate_doctors_list_org_id_fkey FOREIGN KEY (org_id) REFERENCES insurance_providers(id);

ALTER TABLE public.syndicate_doctors_list
    ADD CONSTRAINT syndicate_doctors_list_pkey PRIMARY KEY (syndicate_number);