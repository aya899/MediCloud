-- =============================================================================
-- Indexes for: public.insurance_benefits
-- =============================================================================

CREATE INDEX idx_benefits_category ON public.insurance_benefits USING btree (benefit_category);

CREATE INDEX idx_benefits_external_id ON public.insurance_benefits USING btree (external_id);

CREATE INDEX idx_benefits_provider ON public.insurance_benefits USING btree (provider_id);