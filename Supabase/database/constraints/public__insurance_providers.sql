-- =============================================================================
-- Constraints for: public.insurance_providers
-- =============================================================================

ALTER TABLE public.insurance_providers
    ADD CONSTRAINT insurance_providers_pkey PRIMARY KEY (id);

ALTER TABLE public.insurance_providers
    ADD CONSTRAINT insurance_providers_name_key UNIQUE (name);

ALTER TABLE public.insurance_providers
    ADD CONSTRAINT insurance_providers_provider_code_key UNIQUE (provider_code);