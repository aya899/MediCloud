-- =============================================================================
-- Indexes for: public.patient_insurance_coverage
-- =============================================================================

CREATE INDEX idx_coverage_active ON public.patient_insurance_coverage USING btree (is_active) WHERE (is_active = true);

CREATE INDEX idx_coverage_insurance_number ON public.patient_insurance_coverage USING btree (insurance_number);

CREATE INDEX idx_coverage_patient ON public.patient_insurance_coverage USING btree (patient_id);

CREATE INDEX idx_coverage_primary_subscriber ON public.patient_insurance_coverage USING btree (primary_subscriber_id);

CREATE INDEX idx_coverage_provider ON public.patient_insurance_coverage USING btree (provider_id);