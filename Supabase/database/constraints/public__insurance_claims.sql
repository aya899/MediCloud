-- =============================================================================
-- Constraints for: public.insurance_claims
-- =============================================================================

ALTER TABLE public.insurance_claims
    ADD CONSTRAINT fk_insurance_claims_patient_id FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE;

ALTER TABLE public.insurance_claims
    ADD CONSTRAINT insurance_claims_pkey PRIMARY KEY (claim_id);