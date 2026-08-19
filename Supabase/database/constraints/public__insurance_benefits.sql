-- =============================================================================
-- Constraints for: public.insurance_benefits
-- =============================================================================

ALTER TABLE public.insurance_benefits
    ADD CONSTRAINT insurance_benefits_benefit_category_check CHECK (benefit_category = ANY (ARRAY['consultation'::text, 'laboratory'::text, 'radiology'::text, 'surgery'::text, 'medication'::text, 'emergency'::text, 'preventive'::text, 'dental'::text, 'optical'::text, 'maternity'::text]));

ALTER TABLE public.insurance_benefits
    ADD CONSTRAINT insurance_benefits_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES insurance_providers(id);

ALTER TABLE public.insurance_benefits
    ADD CONSTRAINT insurance_benefits_pkey PRIMARY KEY (benefit_id);

ALTER TABLE public.insurance_benefits
    ADD CONSTRAINT insurance_benefits_external_id_key UNIQUE (external_id);